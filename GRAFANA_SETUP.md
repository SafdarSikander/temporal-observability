# Grafana Setup Guide for Temporal Observability

## Overview

Grafana has been added to your observability stack with:
- ✅ Pre-configured Prometheus datasource (for metrics)
- ✅ Pre-configured Jaeger datasource (for traces)
- ✅ Pre-configured Node.js metrics datasource
- ✅ Comprehensive Temporal Observability Dashboard

## Quick Start

### 1. Start the Stack

```powershell
# Stop any existing containers
docker-compose down

# Start all services (including Grafana)
docker-compose up -d

# Verify Grafana is running
docker-compose ps grafana
```

### 2. Access Grafana

**URL:** http://localhost:3001

**Default Credentials:**
- Username: `admin`
- Password: `admin`

You'll be prompted to change the password on first login (you can skip this for local dev).

### 3. Navigate to the Dashboard

1. Click on the hamburger menu (☰) in the top-left
2. Go to **Dashboards**
3. Select **Temporal** folder
4. Click on **Temporal Observability Dashboard**

Or directly access: http://localhost:3001/d/temporal-observability

## Dashboard Panels

The dashboard includes 11 panels covering all aspects of your Temporal workflows:

### 📊 Workflow Metrics

#### 1. Workflow Execution Rate
- Shows the rate of completed, failed, and canceled workflows
- Time series graph with 5-minute rate
- **Use for:** Monitoring workflow throughput

#### 2. Workflow Success Rate
- Gauge showing the percentage of successful workflows
- **Thresholds:**
  - Green: >90%
  - Yellow: 90-95%
  - Red: <95% failure rate
- **Use for:** Quick health check

#### 3. Total Workflows (24h)
- Counter showing total workflows executed in the last 24 hours
- **Use for:** Volume tracking

#### 4. Workflow Execution Time (Percentiles)
- Shows p50, p95, and p99 execution times
- **Use for:** Performance analysis and SLA monitoring

### ⚡ Activity Metrics

#### 5. Activity Execution Time by Type
- Shows execution time percentiles (p50, p95) per activity type
- Automatically breaks down by activity name
- **Use for:** Identifying slow activities

### 👷 Worker Metrics

#### 6. Worker Task Slots
- Stacked area chart showing used vs available task slots
- **Use for:** Capacity planning

#### 7. Worker Capacity Utilization
- Gauge showing percentage of task slots in use
- **Thresholds:**
  - Green: <70%
  - Yellow: 70-90%
  - Red: >90%
- **Use for:** Scaling decisions

### 🔧 System Metrics

#### 8. Sticky Cache Hit/Miss Rate
- Shows cache efficiency for workflow task processing
- Higher hit rate = better performance
- **Use for:** Optimization opportunities

#### 9. Request Issues
- Shows long requests and failed requests
- **Use for:** Identifying system problems

### 💻 Node.js Metrics

#### 10. Node.js Memory Usage
- Shows heap used vs heap total
- **Use for:** Memory leak detection

#### 11. Node.js CPU Usage
- Shows CPU usage rate
- **Use for:** Resource utilization monitoring

## Datasources

### Prometheus (Default)
- **URL:** http://prometheus:9090 (internal Docker network)
- **Type:** Prometheus
- **Use:** Temporal metrics, Node.js metrics
- **Status:** Check at http://localhost:3001/connections/datasources/prometheus

### Jaeger
- **URL:** http://jaeger:16686 (internal Docker network)
- **Type:** Jaeger
- **Use:** Distributed tracing
- **Status:** Check at http://localhost:3001/connections/datasources/jaeger

### Node.js Metrics
- **URL:** http://host.docker.internal:9092
- **Type:** Prometheus
- **Use:** Application-level Node.js metrics
- **Note:** Uses `host.docker.internal` to access the host machine

## Using Traces with Metrics

### Correlating Metrics and Traces

1. **From Dashboard to Jaeger:**
   - Click the "Jaeger Traces" link in the dashboard header
   - Opens Jaeger UI in a new tab

2. **From Metrics to Traces:**
   - Click on any data point in a metric panel
   - Select "Explore" from the context menu
   - Switch to Jaeger datasource in Explore view

3. **From Jaeger UI:**
   - Find a trace in Jaeger (http://localhost:16686)
   - Use the trace ID to correlate with metrics
   - Use the timestamp to find related metrics in Grafana

## Dashboard Features

### Auto-Refresh
- Dashboard refreshes every 5 seconds by default
- Change in the top-right: click the dropdown next to the refresh button
- Options: Off, 5s, 10s, 30s, 1m, 5m, 15m, 30m, 1h

### Time Range
- Default: Last 30 minutes
- Click the time range selector in the top-right
- Options:
  - Last 5m, 15m, 30m, 1h, 3h, 6h, 12h, 24h
  - Custom range
  - Absolute time range

### Dashboard Links
- **Jaeger Traces:** Direct link to Jaeger UI
- **Temporal UI:** Direct link to Temporal UI

### Panel Actions
Each panel supports:
- **View:** Click the title to expand
- **Edit:** Click the title → Edit to modify
- **Explore:** Click the title → Explore to dig deeper
- **Share:** Click the title → Share to get a link
- **Inspect:** Click the title → Inspect to see raw data

## Customizing the Dashboard

### Adding New Panels

1. Click **Add panel** in the dashboard
2. Select **Add a new panel**
3. Choose your datasource (Prometheus or Jaeger)
4. Enter a PromQL query, examples:

```promql
# Custom workflow metric by workflow type
rate(temporal_workflow_completed_total{workflow_type="myWorkflow"}[5m])

# Activity execution count
sum(rate(temporal_activity_execution_latency_count[5m])) by (activity_type)

# Memory usage percentage
nodejs_heap_size_used_bytes / nodejs_heap_size_total_bytes * 100
```

5. Configure visualization options
6. Click **Apply** to save

### Creating Alerts

1. Edit a panel
2. Go to the **Alert** tab
3. Click **Create alert rule from this panel**
4. Configure:
   - Alert name
   - Evaluation interval
   - Condition (threshold)
   - Notification channel (email, Slack, etc.)

Example alert rules:
```yaml
# High workflow failure rate
Alert when: temporal_workflow_failed_total > 10

# Worker capacity critical
Alert when: (temporal_worker_task_slots_used / (temporal_worker_task_slots_used + temporal_worker_task_slots_available)) > 0.9

# High memory usage
Alert when: nodejs_heap_size_used_bytes > 1000000000  # 1GB
```

## Useful PromQL Queries

### Workflow Metrics

```promql
# Workflow execution rate (per second)
rate(temporal_workflow_completed_total[5m])

# Average workflow duration
rate(temporal_workflow_endtoend_latency_sum[5m]) / rate(temporal_workflow_endtoend_latency_count[5m])

# Workflow failure rate percentage
rate(temporal_workflow_failed_total[5m]) / rate(temporal_workflow_completed_total[5m]) * 100

# Total workflows by type
sum(increase(temporal_workflow_completed_total[1h])) by (workflow_type)
```

### Activity Metrics

```promql
# Activity execution rate
rate(temporal_activity_execution_latency_count[5m])

# Average activity duration by type
rate(temporal_activity_execution_latency_sum[5m]) / rate(temporal_activity_execution_latency_count[5m])

# Activity p99 latency
histogram_quantile(0.99, sum(rate(temporal_activity_execution_latency_bucket[5m])) by (le, activity_type))
```

### Worker Metrics

```promql
# Worker task slot usage percentage
temporal_worker_task_slots_used / (temporal_worker_task_slots_used + temporal_worker_task_slots_available) * 100

# Total task slots
temporal_worker_task_slots_used + temporal_worker_task_slots_available

# Cache hit ratio
rate(temporal_sticky_cache_hit[5m]) / (rate(temporal_sticky_cache_hit[5m]) + rate(temporal_sticky_cache_miss[5m]))
```

### System Metrics

```promql
# Request latency p95
histogram_quantile(0.95, sum(rate(temporal_long_request_latency_bucket[5m])) by (le))

# Error rate
rate(temporal_request_failure_total[5m])
```

### Node.js Metrics

```promql
# Memory usage percentage
nodejs_heap_size_used_bytes / nodejs_heap_size_total_bytes * 100

# CPU usage percentage
rate(process_cpu_seconds_total[5m]) * 100

# Event loop lag
nodejs_eventloop_lag_seconds

# Active handles
nodejs_active_handles_total
```

## Troubleshooting

### Dashboard shows "No data"

1. **Check datasources:**
   ```powershell
   # Test Prometheus
   curl http://localhost:9091/api/v1/query?query=up
   
   # Test OTel Collector metrics
   curl http://localhost:9090/metrics | Select-String "temporal"
   ```

2. **Verify worker is running and sending metrics:**
   ```powershell
   # Check worker logs
   docker-compose logs -f otel-collector | Select-String "metric"
   ```

3. **Execute a workflow:**
   ```powershell
   Invoke-WebRequest -Uri "http://localhost:3000/api/workflow" -Method POST -ContentType "application/json" -Body '{"postId": 1}'
   ```

4. **Check Grafana datasource status:**
   - Go to http://localhost:3001/connections/datasources
   - Click on "Prometheus"
   - Click "Test" button at the bottom

### Jaeger datasource not working

1. **Check Jaeger is running:**
   ```powershell
   docker-compose ps jaeger
   ```

2. **Test Jaeger API:**
   ```powershell
   curl http://localhost:16686/api/services
   ```

3. **Check datasource configuration:**
   - Go to http://localhost:3001/connections/datasources/jaeger
   - URL should be: `http://jaeger:16686`
   - Click "Test" button

### "host.docker.internal" not resolving

On Windows, Docker Desktop should handle this automatically. If it doesn't work:

1. **Option 1:** Use the host's IP address directly:
   - Find your IP: `ipconfig`
   - Update datasource URL to `http://YOUR_IP:9092`

2. **Option 2:** Run worker inside Docker:
   - Add worker to docker-compose.yml
   - Update datasource URL to `http://worker:9092`

### Grafana won't start

```powershell
# Check logs
docker-compose logs grafana

# Common issues:
# - Port 3001 already in use: Change the port in docker-compose.yml
# - Permission issues: Ensure grafana folder has proper permissions
# - Volume issues: Remove volume and restart
docker volume rm temporal-observability_grafana-data
docker-compose up -d grafana
```

### Metrics are delayed

- Metrics have a 1-second export interval from the worker
- Prometheus scrapes every 3 seconds
- Total delay: up to 4 seconds is normal
- Dashboard auto-refresh: 5 seconds

Reduce delay by:
1. Increasing scrape frequency in `prometheus.yaml`
2. Decreasing export interval in `worker.ts`
3. Using "now" time range (not "last 5m")

## Best Practices

### 1. Use Folders
Organize dashboards by:
- Service (API, Worker, Temporal)
- Environment (Dev, Staging, Prod)
- Purpose (Overview, Detailed, Debugging)

### 2. Create Dashboard Variables
Add variables for filtering:
- Workflow type
- Activity type
- Worker ID
- Environment

### 3. Set Up Alerts
Critical alerts to configure:
- Workflow failure rate > 5%
- Worker capacity > 90%
- Memory usage > 80%
- No workflows executed in 5 minutes (in prod)

### 4. Use Annotations
Mark deployments and incidents:
```json
{
  "tags": ["deployment"],
  "text": "Deployed v1.2.3",
  "time": "2024-01-01T12:00:00Z"
}
```

### 5. Export Dashboards
Back up your dashboards:
- Dashboard settings → JSON Model → Copy
- Save to version control
- Share with team

### 6. Create Playlists
For monitoring displays:
1. Go to Dashboards → Playlists
2. Add dashboards
3. Set rotation interval (e.g., 30 seconds)
4. Start playlist for full-screen monitoring

## Additional Resources

### Grafana Documentation
- Official: https://grafana.com/docs/grafana/latest/
- Prometheus: https://grafana.com/docs/grafana/latest/datasources/prometheus/
- Jaeger: https://grafana.com/docs/grafana/latest/datasources/jaeger/

### Temporal Metrics
- Docs: https://docs.temporal.io/dev-guide/worker-performance
- SDK Metrics: https://github.com/temporalio/sdk-typescript

### PromQL Learning
- Cheat Sheet: https://promlabs.com/promql-cheat-sheet/
- Query Examples: https://prometheus.io/docs/prometheus/latest/querying/examples/

## Next Steps

1. ✅ Access Grafana: http://localhost:3001
2. ✅ View the Temporal dashboard
3. ✅ Execute workflows to populate metrics
4. ⏭️ Customize dashboard to your needs
5. ⏭️ Set up alerting
6. ⏭️ Create additional dashboards for your specific workflows
7. ⏭️ Share dashboards with your team

## Access Summary

| Service | URL | Purpose |
|---------|-----|---------|
| Grafana | http://localhost:3001 | Visualization & dashboards |
| Prometheus | http://localhost:9091 | Metrics storage & query |
| Jaeger | http://localhost:16686 | Trace visualization |
| Zipkin | http://localhost:9411 | Alternative trace UI |
| Temporal UI | http://localhost:8080 | Workflow management |
| OTel Collector | http://localhost:9090/metrics | Raw metrics endpoint |
| Node.js Metrics | http://localhost:9092/metrics | App metrics endpoint |
| API Server | http://localhost:3000 | Workflow triggers |

Login to Grafana and explore your Temporal metrics! 🚀

