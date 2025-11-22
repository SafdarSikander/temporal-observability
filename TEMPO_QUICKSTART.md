# Tempo Quick Start Guide

## ✅ Current Status

All services are running:
- ✅ Temporal (7233)
- ✅ Temporal UI (8080)
- ✅ OTel Collector (4317)
- ✅ **Tempo** (3200) - Distributed tracing backend
- ✅ Prometheus (9091)
- ✅ **Grafana** (3001)

## Setup Grafana Datasources (Manual)

Since we had issues with automatic provisioning, follow these simple steps to add datasources manually:

### 1. Access Grafana

Open http://localhost:3001

**Login:**
- Username: `admin`
- Password: `admin`
- Skip the password change prompt for local development

### 2. Add Prometheus Datasource

1. Click the hamburger menu (☰) → **Connections** → **Data sources**
2. Click **Add data source**
3. Select **Prometheus**
4. Configure:
   - **Name**: `Prometheus`
   - **URL**: `http://prometheus:9090`
   - **Default**: Toggle ON
5. Scroll down and click **Save & test**
6. You should see: ✅ "Successfully queried the Prometheus API"

### 3. Add Tempo Datasource

1. Click **Add data source** again
2. Select **Tempo**
3. Configure:
   - **Name**: `Tempo`
   - **URL**: `http://tempo:3200`
4. Scroll down and click **Save & test**
5. You should see: ✅ "Data source successfully connected"

### 4. Link Them Together (Optional but Recommended)

Go back to **Prometheus** datasource:
1. Click on "Prometheus" in the data sources list
2. Scroll to **Traces to metrics** section
3. Click **Add query**
4. Select **Tempo** from the dropdown
5. Click **Save & test**

This allows you to jump from metrics to traces!

## Quick Test

### View Traces in Tempo

1. Click the **Explore** icon (compass) in the left sidebar
2. Select **Tempo** from the datasource dropdown at the top
3. Click **Search** tab
4. Click **Run query**

You should see traces from your Temporal workflows!

### View Metrics in Prometheus

1. In Explore, switch to **Prometheus** datasource
2. Try this query:
```promql
temporal_workflow_completed_total
```
3. Click **Run query**

You should see your workflow metrics!

## How to Use Tempo

### Search for Traces

In Grafana Explore with Tempo selected:

**Simple Search:**
- Service Name: `interceptors-sample`
- Min/Max Duration: Set time ranges
- Click **Run query**

**TraceQL (Advanced):**
```traceql
# Find all traces
{ .service.name = "interceptors-sample" }

# Find slow workflows (>2 seconds)
{ .service.name = "interceptors-sample" && duration > 2s }

# Find traces with errors
{ .service.name = "interceptors-sample" && status = error }

# Find specific workflow type
{ .workflow_type = "jsonPlaceholderWorkflow" }
```

### Service Graph

1. In Explore → Tempo
2. Click **Service Graph** tab
3. See visual map of service dependencies

### View Individual Traces

1. Click on any trace in the search results
2. See the complete span timeline
3. Click **Node Graph** to see visual representation

## Import the Dashboard (Manual)

1. Download the dashboard JSON: `grafana/dashboards/temporal-metrics.json`
2. In Grafana, click **Dashboards** (four squares icon)
3. Click **New** → **Import**
4. Click **Upload JSON file**
5. Select `temporal-metrics.json`
6. Select **Prometheus** as the datasource
7. Click **Import**

The dashboard will now show all your Temporal metrics!

## Test the Setup

### 1. Start Your Worker

```powershell
npm run worker
```

### 2. Start Your API

```powershell
npm start
```

### 3. Trigger Workflows

```powershell
# Trigger a few workflows
for ($i=1; $i -le 5; $i++) {
    Invoke-WebRequest -Uri "http://localhost:3000/api/workflow" `
        -Method POST `
        -ContentType "application/json" `
        -Body "{`"postId`": $i, `"albumId`": $i}"
    Start-Sleep -Seconds 2
}
```

### 4. View Results

**In Grafana → Tempo Explore:**
- You'll see traces for each workflow execution
- Click on a trace to see the full execution timeline
- See activities, HTTP calls, and timings

**In Grafana → Prometheus Explore:**
```promql
# Workflow rate
rate(temporal_workflow_completed_total[5m])

# Workflow duration p95
histogram_quantile(0.95, rate(temporal_workflow_endtoend_latency_bucket[5m]))
```

**In Dashboard:**
- http://localhost:3001 → Dashboards → Your imported dashboard
- See real-time metrics and graphs

## Architecture

```
Your App (Worker + API)
    │
    ├─ Traces (OTLP/gRPC) ──> OTel Collector:4317
    └─ Metrics (OTLP/gRPC) ──> OTel Collector:4317
                                   │
                                   ├─ Traces ──> Tempo:4317
                                   └─ Metrics ──> Prometheus:9090
                                                        │
                                                        │
Grafana:3001 ─────queries────> Tempo:3200 (traces)
             └────queries────> Prometheus:9090 (metrics)
```

## Benefits of Tempo

✅ **Native Grafana Integration** - No separate UI to learn
✅ **TraceQL** - Powerful query language for traces
✅ **Cost Effective** - Uses object storage (S3/GCS in prod)
✅ **Service Graphs** - Automatic dependency mapping
✅ **Metrics from Traces** - Tempo generates RED metrics
✅ **Exemplars** - Click from metrics to traces seamlessly

## Common TraceQL Queries

```traceql
# Find all Temporal workflow executions
{ .service.name = "interceptors-sample" && name =~ ".*Workflow.*" }

# Find slow activities
{ .service.name = "interceptors-sample" && span.activity_type != nil && duration > 100ms }

# Find failed workflows
{ .service.name = "interceptors-sample" && status = error }

# Count spans by type
{ .service.name = "interceptors-sample" } | count() by (span.kind)

# Get 95th percentile duration
{ .service.name = "interceptors-sample" } | quantile(duration, 0.95)
```

## Access URLs

| Service | URL | Purpose |
|---------|-----|---------|
| **Grafana** | http://localhost:3001 | Main UI for metrics & traces |
| **Tempo** | http://localhost:3200 | Tempo API (used by Grafana) |
| **Prometheus** | http://localhost:9091 | Metrics query interface |
| **Temporal UI** | http://localhost:8080 | Workflow management |

## Troubleshooting

### No traces showing in Tempo?

1. Execute some workflows first
2. Wait a few seconds for traces to be ingested
3. Check Tempo is receiving traces:
   ```powershell
   curl http://localhost:3200/metrics | Select-String "tempo"
   ```

### Tempo datasource test fails?

- Make sure URL is: `http://tempo:3200` (not `localhost`)
- Tempo container must be running: `docker-compose ps tempo`

### Want to see OTel Collector logs?

```powershell
docker-compose logs otel-collector -f
```

## Next Steps

1. ✅ Configure datasources in Grafana (done above)
2. ✅ Execute workflows to generate traces
3. ✅ Explore traces in Tempo
4. ⏭️ Create custom dashboards
5. ⏭️ Set up alerts based on metrics
6. ⏭️ Add Loki for log aggregation
7. ⏭️ Configure object storage for production

---

**🎉 You're all set!** You now have a complete observability stack with Tempo for distributed tracing integrated with Grafana.

For more details, see `TEMPO_SETUP.md`.

