# Troubleshooting: No Data in Grafana Dashboard

If you see the dashboard but no data in the panels, follow these steps:

## Step 1: Verify Application is Running

```powershell
# Check if Express server is running
Invoke-WebRequest -Uri "http://localhost:3000/health"

# Should return: {"status":"ok","service":"temporal-observability"}
```

If not running:
```bash
# Terminal 1 - Start Worker
npm run dev:worker

# Terminal 2 - Start Express Server  
npm run dev
```

## Step 2: Generate Traffic

The dashboard needs traffic to show data. Run the test script:

```powershell
.\test-metrics.ps1
```

Or manually generate traffic:

```powershell
# Make several API calls
for ($i = 1; $i -le 10; $i++) {
    $body = @{ postId = $i; albumId = $i } | ConvertTo-Json
    Invoke-WebRequest -Uri "http://localhost:3000/api/workflow" `
        -Method POST `
        -ContentType "application/json" `
        -Body $body `
        -UseBasicParsing
    Start-Sleep -Seconds 1
}
```

## Step 3: Check What Metrics Are Available

### Check OTEL Collector Metrics Endpoint

```powershell
# View all available metrics
Invoke-WebRequest -Uri "http://localhost:8889/metrics" -UseBasicParsing | 
    Select-Object -ExpandProperty Content | 
    Select-String -Pattern "^http|^otel" | 
    Select-Object -First 20
```

### Check Prometheus

1. Go to http://localhost:9090
2. Click "Status" → "Targets"
3. Verify `otel-collector` target is UP
4. Go to "Graph" and try querying:
   - `up` - Should show all targets
   - `{__name__=~"http.*"}` - Should show HTTP metrics
   - `{__name__=~"otel.*"}` - Should show OTEL metrics

## Step 4: Verify OpenTelemetry is Initialized

Check your application logs. You should see:
```
OpenTelemetry instrumentation initialized for service: temporal-observability
OTLP endpoint: http://localhost:4318
```

If you don't see this, OpenTelemetry might not be initializing. Check:
- `src/instrumentation.ts` is being imported
- No errors in application startup

## Step 5: Check OTEL Collector Logs

```bash
docker-compose logs otel-collector --tail 50
```

Look for:
- Errors receiving metrics
- Debug output showing metrics being processed

## Step 6: Update Dashboard Queries

If metrics exist but dashboard shows no data, the metric names might be different. 

1. In Grafana, go to the dashboard
2. Click on a panel → Edit
3. Check the query - it might need to match actual metric names
4. Use Prometheus to find the exact metric names:
   - Go to http://localhost:9090
   - Query: `{__name__=~".*http.*"}` to find HTTP metrics
   - Query: `{__name__=~".*duration.*"}` to find duration metrics

## Common Metric Names

OpenTelemetry HTTP instrumentation might export metrics as:
- `http_server_duration` (not `http_server_request_duration_seconds`)
- `http_server_request_duration` 
- `http_server_duration_ms`

Check what's actually available and update dashboard queries accordingly.

## Step 7: Wait for Metrics to Appear

- Metrics are exported every 10 seconds (configured in `src/instrumentation.ts`)
- Prometheus scrapes every 15 seconds (configured in `prometheus-config.yaml`)
- Wait at least 30 seconds after generating traffic before checking dashboard

## Step 8: Check Time Range

In Grafana dashboard:
- Make sure time range includes "Last 15 minutes" or "Last 1 hour"
- Click refresh button
- Check if data appears with different time ranges

## Still No Data?

1. **Check if traces are working** (easier to verify):
   - Go to Grafana → Explore
   - Select Tempo datasource
   - Query: `{ service.name="temporal-observability" }`
   - If traces appear, instrumentation is working

2. **Check OTEL Collector configuration**:
   - Verify `otel-collector-config.yaml` has metrics pipeline configured
   - Check that Prometheus exporter is enabled

3. **Restart services**:
   ```bash
   docker-compose restart otel-collector prometheus grafana
   ```

4. **Check application environment variables**:
   - `OTEL_EXPORTER_OTLP_ENDPOINT` should be `http://localhost:4318`
   - `OTEL_SDK_DISABLED` should NOT be set to `true`

## Quick Diagnostic Commands

```powershell
# 1. Check application health
Invoke-WebRequest -Uri "http://localhost:3000/health"

# 2. Check metrics endpoint
Invoke-WebRequest -Uri "http://localhost:8889/metrics" | Select-Object -ExpandProperty Content | Select-String "http" | Select-Object -First 5

# 3. Check Prometheus targets
Invoke-WebRequest -Uri "http://localhost:9090/api/v1/targets" | ConvertFrom-Json | Select-Object -ExpandProperty data | Select-Object -ExpandProperty activeTargets

# 4. Generate test traffic
.\test-metrics.ps1
```

