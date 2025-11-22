# Final Verification Steps

## ✅ Confirmed Working

1. **OTEL Collector**: Receiving 2747+ metric points, 103+ spans
2. **Prometheus**: Successfully scraping from OTEL Collector
3. **Metrics Available**: `http_server_duration_milliseconds_*` metrics exist
4. **Dashboard Queries**: Updated to correct metric names

## 🔍 Why You Might Not See Data

### Issue 1: Time Range
Grafana might be looking at the wrong time period.

**Fix:**
1. Open dashboard in Grafana
2. Click time picker (top right)
3. Select "Last 15 minutes" or "Last 1 hour"
4. Click "Apply"
5. Click refresh button

### Issue 2: Not Enough Data
Rate-based queries need multiple data points over time.

**Fix:**
```powershell
# Generate sustained traffic
for ($i = 1; $i -le 30; $i++) {
    $body = @{ postId = $i; albumId = $i } | ConvertTo-Json
    Invoke-WebRequest -Uri "http://localhost:3000/api/workflow" `
        -Method POST -ContentType "application/json" -Body $body -UseBasicParsing
    Start-Sleep -Seconds 1
}
```

### Issue 3: Dashboard Not Loading
Check if dashboard is properly provisioned.

**Fix:**
1. Go to Grafana → Dashboards → Browse
2. Look for "Temporal Observability Dashboard"
3. If not there, check Grafana logs: `docker-compose logs grafana`

## 🧪 Test Queries Directly

Before checking Grafana, verify queries work in Prometheus:

1. Go to http://localhost:9090
2. Try these queries:
   ```
   http_server_duration_milliseconds_count
   rate(http_server_duration_milliseconds_count[5m])
   sum(rate(http_server_duration_milliseconds_count[5m])) by (http_route, http_method)
   ```
3. If these show data, Grafana should too

## 📊 Expected Results

After generating traffic and waiting 30 seconds:

- **HTTP Request Rate panel**: Should show ~0.01-0.1 req/sec
- **HTTP Latency panel**: Should show P95/P99 in seconds
- **Total Requests panel**: Should show current request rate
- **Status Codes panel**: Should show distribution

## 🚀 Quick Fix Commands

```powershell
# 1. Generate traffic
.\test-metrics.ps1

# 2. Wait 30 seconds

# 3. Test queries
.\test-dashboard-queries.ps1

# 4. Check Grafana
# Go to http://localhost:3001
# Open dashboard
# Set time to "Last 15 minutes"
# Click refresh
```

## 🔧 If Still No Data

1. **Check Prometheus directly**: http://localhost:9090
   - Query: `http_server_duration_milliseconds_count`
   - If this shows data, the issue is in Grafana

2. **Check Grafana datasource**:
   - Configuration → Data Sources → Prometheus
   - Click "Test" - should say "Data source is working"

3. **Check dashboard queries**:
   - Edit a panel in Grafana
   - Click "Query inspector"
   - See if query returns data

4. **Restart services**:
   ```bash
   docker-compose restart grafana prometheus otel-collector
   ```

The data pipeline is confirmed working - the issue is likely time range or not enough data points for rate calculations.

