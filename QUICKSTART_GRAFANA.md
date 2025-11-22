# Quick Start: Grafana + Temporal Observability

Get your complete observability stack running in 5 minutes! 🚀

## What You're Getting

- 📊 **Grafana** - Beautiful dashboards with 11+ panels
- 📈 **Prometheus** - Metrics storage and querying
- 🔍 **Jaeger** - Distributed tracing with UI
- 📦 **Zipkin** - Alternative trace viewer
- 🔧 **OpenTelemetry Collector** - Telemetry aggregation
- ⏱️ **Temporal** - Workflow orchestration
- 🗄️ **PostgreSQL** - Temporal database

All pre-configured and ready to use!

## Step-by-Step Setup

### 1️⃣ Stop and Clean Up

```powershell
# Stop existing containers
docker-compose down

# Optional: Remove old volumes for a fresh start
docker volume prune -f
```

### 2️⃣ Start the Complete Stack

```powershell
# Start all services
docker-compose up -d

# Wait ~30 seconds for services to initialize

# Verify all services are running
docker-compose ps
```

Expected output - all services should be "Up":
```
✅ postgresql
✅ temporal
✅ temporal-ui
✅ otel-collector
✅ jaeger
✅ zipkin
✅ prometheus
✅ grafana
```

### 3️⃣ Rebuild Your Code

```powershell
# Build TypeScript code (IMPORTANT - includes the Runtime fix!)
npm run build
```

### 4️⃣ Start the Worker

```powershell
# In a new terminal/PowerShell window
npm run worker
```

You should see:
```
Worker started, listening for tasks...
```

### 5️⃣ Start the API Server

```powershell
# In another terminal/PowerShell window
npm start
```

You should see:
```
Connected to Temporal server
Express server running on http://localhost:3000
```

### 6️⃣ Execute Test Workflows

```powershell
# Run the verification script
.\test-metrics.ps1

# Or manually trigger workflows
Invoke-WebRequest -Uri "http://localhost:3000/api/workflow" -Method POST -ContentType "application/json" -Body '{"postId": 1, "albumId": 1}'
Invoke-WebRequest -Uri "http://localhost:3000/api/workflow" -Method POST -ContentType "application/json" -Body '{"postId": 2, "albumId": 2}'
Invoke-WebRequest -Uri "http://localhost:3000/api/workflow" -Method POST -ContentType "application/json" -Body '{"postId": 3, "albumId": 3}'
```

### 7️⃣ Access Grafana

1. **Open Grafana:** http://localhost:3001
2. **Login:**
   - Username: `admin`
   - Password: `admin`
   - (Skip password change for local dev)
3. **View Dashboard:**
   - Click hamburger menu (☰) → Dashboards
   - Select "Temporal" folder
   - Click "Temporal Observability Dashboard"
   
   Or go directly to: http://localhost:3001/d/temporal-observability

### 8️⃣ Explore Your Data

#### In Grafana Dashboard:
- **Workflow Execution Rate** - See your workflows executing in real-time
- **Success Rate Gauge** - Should show 100% if all workflows succeeded
- **Execution Time** - View p50, p95, p99 latencies
- **Worker Capacity** - Monitor task slot usage
- **Activity Performance** - See individual activity timings

#### In Jaeger:
1. Open http://localhost:16686
2. Select service: `interceptors-sample`
3. Click "Find Traces"
4. Click on any trace to see the full span timeline
5. See workflow → activity → HTTP request hierarchy

#### In Prometheus:
1. Open http://localhost:9091
2. Go to Graph tab
3. Try these queries:
   ```promql
   temporal_workflow_completed_total
   temporal_workflow_endtoend_latency_bucket
   temporal_worker_task_slots_available
   ```

## Verification Checklist

Run through this checklist to ensure everything is working:

- [ ] All Docker containers are running (`docker-compose ps`)
- [ ] Worker is running and shows "Worker started, listening for tasks..."
- [ ] API server is running on http://localhost:3000
- [ ] At least 3 workflows have been executed successfully
- [ ] Grafana loads at http://localhost:3001
- [ ] Dashboard shows data (not "No data")
- [ ] Jaeger shows traces at http://localhost:16686
- [ ] Prometheus shows targets as UP at http://localhost:9091/targets
- [ ] OTel Collector has Temporal metrics: `curl http://localhost:9090/metrics | Select-String "temporal"`

## What Each Panel Shows

### Row 1: Overview
- **Workflow Execution Rate** - Workflows per second (completed/failed/canceled)
- **Workflow Success Rate** - Percentage of successful workflows (gauge)
- **Total Workflows (24h)** - Count of workflows in last 24 hours

### Row 2: Performance
- **Workflow Execution Time** - p50, p95, p99 latency percentiles
- **Activity Execution Time by Type** - Per-activity performance breakdown

### Row 3: Worker Health
- **Worker Task Slots** - Used vs Available capacity
- **Worker Capacity Utilization** - Percentage gauge with thresholds

### Row 4: Optimization
- **Sticky Cache Hit/Miss Rate** - Cache efficiency metrics
- **Request Issues** - Long requests and failures

### Row 5: System Resources
- **Node.js Memory Usage** - Heap used vs total
- **Node.js CPU Usage** - CPU consumption rate

## Troubleshooting

### ❌ Dashboard shows "No data"

**Check if metrics are reaching OTel Collector:**
```powershell
curl http://localhost:9090/metrics | Select-String "temporal"
```

If empty:
1. Verify worker is running: `npm run worker` (not just the API)
2. Check worker logs for errors
3. Ensure `initializeRuntime()` is being called in worker.ts (line 64-65)

**Check if Prometheus is scraping:**
```powershell
# Check Prometheus targets
curl http://localhost:9091/api/v1/targets | ConvertFrom-Json
```

Should show `otel-collector` as UP.

### ❌ Grafana datasources failing

**Test Prometheus datasource:**
1. Go to http://localhost:3001/connections/datasources
2. Click "Prometheus"
3. Click "Test" at the bottom
4. Should show "Data source is working"

**Fix if failing:**
- URL should be: `http://prometheus:9090`
- Access: `Server (default)`

**Test Jaeger datasource:**
1. Go to http://localhost:3001/connections/datasources
2. Click "Jaeger"
3. Click "Test"

**Fix if failing:**
- URL should be: `http://jaeger:16686`

### ❌ Grafana not starting

```powershell
# Check logs
docker-compose logs grafana

# Restart Grafana
docker-compose restart grafana

# If still failing, recreate
docker-compose stop grafana
docker-compose rm -f grafana
docker volume rm temporal-observability_grafana-data
docker-compose up -d grafana
```

### ❌ Metrics delayed

Normal delay: Up to 4 seconds (1s worker export + 3s Prometheus scrape)

If longer:
1. Check OTel Collector logs: `docker-compose logs otel-collector`
2. Verify export interval in worker.ts: `metricsExportInterval: '1s'`
3. Check Prometheus scrape interval in prometheus.yaml: `scrape_interval: 3s`

## Common Tasks

### Generate Load for Testing

Create a simple load script:

```powershell
# generate-load.ps1
for ($i = 1; $i -le 20; $i++) {
    Write-Host "Triggering workflow $i"
    Invoke-WebRequest -Uri "http://localhost:3000/api/workflow" `
        -Method POST `
        -ContentType "application/json" `
        -Body "{`"postId`": $i, `"albumId`": $i}"
    Start-Sleep -Seconds 2
}
Write-Host "Load generation complete! Check Grafana for results."
```

Run it:
```powershell
.\generate-load.ps1
```

### View All Available Metrics

```powershell
# From OTel Collector
curl http://localhost:9090/metrics | Select-String "^temporal_" | ForEach-Object { $_.ToString().Split('{')[0] } | Sort-Object -Unique

# From Node.js app
curl http://localhost:9092/metrics | Select-String "^nodejs_" | ForEach-Object { $_.ToString().Split('{')[0] } | Sort-Object -Unique
```

### Export Grafana Dashboard

1. Open dashboard in Grafana
2. Click the share icon (top-right)
3. Go to "Export" tab
4. Click "Save to file"
5. Commit to version control

### Create a Custom Alert

1. Edit any panel in the dashboard
2. Click "Alert" tab
3. Click "Create alert rule from this panel"
4. Set conditions (e.g., workflow failure rate > 5%)
5. Configure notification channel (email, Slack, etc.)

## Next Steps

### 1. Customize the Dashboard
- Add panels for your specific workflows
- Create variables for filtering by workflow type
- Add business metrics alongside technical metrics

### 2. Set Up Alerting
Create alerts for:
- Workflow failure rate > 5%
- Worker capacity > 90%
- Workflow execution time > 30s
- No workflows executed in 5 minutes

### 3. Add More Datasources
- **Loki** - for log aggregation
- **Tempo** - for native distributed tracing
- **Elasticsearch** - for full-text log search

### 4. Create Additional Dashboards
- API Server Dashboard (HTTP metrics)
- Business Metrics Dashboard
- Error Investigation Dashboard
- Capacity Planning Dashboard

### 5. Production Considerations
- Change Grafana admin password
- Set up authentication (OAuth, LDAP)
- Configure persistent storage
- Enable HTTPS
- Set up backup strategy
- Configure data retention policies

## Access Summary

| Service | URL | Credentials |
|---------|-----|-------------|
| **Grafana Dashboard** | http://localhost:3001/d/temporal-observability | admin / admin |
| Grafana Home | http://localhost:3001 | admin / admin |
| Jaeger UI | http://localhost:16686 | - |
| Zipkin UI | http://localhost:9411 | - |
| Prometheus UI | http://localhost:9091 | - |
| Temporal UI | http://localhost:8080 | - |
| API Server | http://localhost:3000 | - |

## Architecture Diagram

```
┌─────────────┐
│   Worker    │ ──metrics(1s)──> ┌────────────────┐
│ (port 9092) │ ──traces──────>  │ OTel Collector │
└─────────────┘                   │   (port 4317)  │
                                  └────────┬───────┘
┌─────────────┐                           │
│  API Server │ ──traces──────────────────┘
│ (port 3000) │                            │
└─────────────┘                            ├──metrics──> ┌────────────┐
                                           │              │ Prometheus │
                                           │              │ (port 9091)│
                                           │              └──────┬─────┘
                                           │                     │
                                           ├──traces──>  ┌───────▼──────┐
                                           │             │    Grafana    │
                                           │             │  (port 3001)  │
                                           │             └───────────────┘
                                           ├──traces──>  ┌───────────────┐
                                           │             │    Jaeger     │
                                           │             │  (port 16686) │
                                           │             └───────────────┘
                                           │
                                           └──traces──>  ┌───────────────┐
                                                         │    Zipkin     │
                                                         │  (port 9411)  │
                                                         └───────────────┘
```

## Support

- 📖 Full guide: See `GRAFANA_SETUP.md`
- 🔧 Metrics fix: See `TEMPORAL_METRICS_FIX.md`
- ✅ Verification: See `OBSERVABILITY_VERIFICATION.md`
- 🧪 Test script: Run `.\test-metrics.ps1`

## Success! 🎉

If you can see data in your Grafana dashboard, you've successfully set up:
- ✅ Complete observability stack
- ✅ Temporal metrics collection
- ✅ Distributed tracing
- ✅ Real-time visualization
- ✅ Pre-built dashboard with 11 panels
- ✅ Multiple backend integrations

You're now ready to monitor your Temporal workflows in production! 🚀

