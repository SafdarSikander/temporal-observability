# Temporal Metrics Fix

## What Was Wrong?

**Issue:** You were seeing traces but no Temporal-specific metrics in OTel/Prometheus.

**Root Cause:** The `initializeRuntime()` function in `worker.ts` was defined but **never called**, so the Temporal Runtime with OpenTelemetry metrics configuration was not being initialized.

## What Was Fixed?

### 1. Worker Runtime Initialization (src/worker.ts)
**Before:**
```typescript
async function run() {
  const connection = await NativeConnection.connect({
    address: process.env.TEMPORAL_ADDRESS || 'localhost:7233',
  });
  // ... rest of the code
}
```

**After:**
```typescript
async function run() {
  // Initialize the Temporal Runtime with OpenTelemetry metrics
  initializeRuntime();

  const connection = await NativeConnection.connect({
    address: process.env.TEMPORAL_ADDRESS || 'localhost:7233',
  });
  // ... rest of the code
}
```

### 2. Enhanced OTel Collector Configuration (otel-collector-config.yaml)
- ✅ Enabled batch processor for better performance
- ✅ Enabled extensions (health_check, pprof, zpages)
- ✅ Added logging exporter for debugging
- ✅ Added processors to both metrics and traces pipelines

## Steps to Verify the Fix

### Step 1: Restart Everything

```bash
# Stop and remove old containers
docker-compose down

# Rebuild your TypeScript code
npm run build

# Start Docker services
docker-compose up -d

# Check all services are running
docker-compose ps
```

### Step 2: Start the Worker

```bash
# In a new terminal
npm run worker
```

You should see:
```
Worker started, listening for tasks...
```

### Step 3: Start the API Server

```bash
# In another terminal
npm start
```

### Step 4: Execute a Workflow

```bash
# PowerShell
Invoke-WebRequest -Uri "http://localhost:3000/api/workflow" -Method POST -ContentType "application/json" -Body '{"postId": 1, "albumId": 1}'

# Or using curl (Git Bash/WSL)
curl -X POST http://localhost:3000/api/workflow -H "Content-Type: application/json" -d '{"postId": 1, "albumId": 1}'
```

### Step 5: Run the Verification Script

```powershell
# PowerShell
.\test-metrics.ps1

# Or Git Bash
bash test-metrics.sh
```

### Step 6: Check Metrics Manually

#### A. Check OTel Collector Metrics Endpoint
```powershell
curl http://localhost:9090/metrics | Select-String "temporal"
```

You should now see metrics like:
```
temporal_workflow_completed_total
temporal_workflow_endtoend_latency_bucket
temporal_workflow_endtoend_latency_count
temporal_activity_execution_latency_bucket
temporal_worker_task_slots_available
temporal_worker_task_slots_used
temporal_long_request_total
```

#### B. Check Prometheus
Open http://localhost:9091 and try these queries:

```promql
# Total completed workflows
temporal_workflow_completed_total

# Workflow execution time
temporal_workflow_endtoend_latency_bucket

# Activity execution count
temporal_activity_execution_latency_count

# Worker slots
temporal_worker_task_slots_available
```

#### C. Check OTel Collector Logs
```bash
docker-compose logs otel-collector | Select-String "metric"
```

You should see logs showing metrics being received and exported.

## Expected Temporal Metrics

Once the fix is applied and workflows are executed, you should see these metrics:

### Workflow Metrics
- `temporal_workflow_completed_total` - Counter of completed workflows
- `temporal_workflow_failed_total` - Counter of failed workflows
- `temporal_workflow_canceled_total` - Counter of canceled workflows
- `temporal_workflow_endtoend_latency` - Histogram of workflow execution time

### Activity Metrics
- `temporal_activity_execution_latency` - Histogram of activity execution time
- `temporal_activity_execution_failed_total` - Counter of failed activities
- `temporal_activity_poll_no_task_total` - Counter of empty activity polls

### Worker Metrics
- `temporal_worker_task_slots_available` - Current available task slots
- `temporal_worker_task_slots_used` - Current used task slots
- `temporal_sticky_cache_hit` - Sticky cache hit counter
- `temporal_sticky_cache_miss` - Sticky cache miss counter

### System Metrics
- `temporal_long_request_total` - Counter of long requests
- `temporal_long_request_latency` - Histogram of long request latency
- `temporal_request_failure_total` - Counter of failed requests

## Additional Debugging Tools

### 1. OTel Collector zPages (for traces)
http://localhost:55679/debug/tracez

This shows live tracing information from the OTel Collector.

### 2. OTel Collector pprof (for profiling)
http://localhost:1888/debug/pprof/

Useful for debugging OTel Collector performance.

### 3. Check OTel Collector Health
```bash
docker-compose logs otel-collector | Select-String "error|warning" -CaseSensitive:$false
```

## Common Issues After Fix

### Issue: Still no metrics after restarting

**Solution:**
1. Make sure you rebuilt the code: `npm run build`
2. Ensure the worker is actually running (not just the API server)
3. Execute at least one workflow
4. Wait a few seconds for metrics to be exported (1s interval)
5. Check OTel Collector logs for errors

### Issue: OTel Collector connection refused

**Solution:**
```bash
# Check if OTel Collector is running
docker-compose ps otel-collector

# Check OTel Collector logs
docker-compose logs otel-collector

# Restart OTel Collector
docker-compose restart otel-collector
```

### Issue: Metrics in OTel but not in Prometheus

**Solution:**
1. Check Prometheus targets: http://localhost:9091/targets
2. Verify the otel-collector target is UP
3. Check Prometheus logs: `docker-compose logs prometheus`

## Quick Validation Checklist

- [ ] Worker starts without errors
- [ ] Workflow executes successfully
- [ ] `curl http://localhost:9090/metrics | Select-String "temporal"` shows Temporal metrics
- [ ] Prometheus UI shows otel-collector target as UP
- [ ] Prometheus queries return Temporal metrics
- [ ] Jaeger shows workflow traces
- [ ] OTel Collector logs show no errors

## Configuration Summary

### Temporal Worker → OTel Collector
- Protocol: OTLP over gRPC
- Endpoint: `http://127.0.0.1:4317`
- Export Interval: 1 second
- Data: Metrics + Traces

### OTel Collector → Prometheus
- Protocol: Prometheus scrape (pull)
- Endpoint: `otel-collector:9090/metrics` (internal Docker network)
- Scrape Interval: 3 seconds (configured in prometheus.yaml)
- Data: Metrics only

### OTel Collector → Jaeger
- Protocol: OTLP over gRPC
- Endpoint: `jaeger:4317` (internal Docker network)
- Data: Traces only

### OTel Collector → Zipkin
- Protocol: Zipkin HTTP
- Endpoint: `http://zipkin:9411/api/v2/spans`
- Data: Traces only

## Next Steps

1. ✅ Execute the fix verification steps above
2. Consider setting up Grafana dashboards for better visualization
3. Set up alerting rules in Prometheus for critical metrics
4. Create custom metrics for your business logic
5. Configure log aggregation (e.g., with Loki or Elasticsearch)

## Sample Prometheus Queries

```promql
# Workflow success rate
rate(temporal_workflow_completed_total[5m]) / (rate(temporal_workflow_completed_total[5m]) + rate(temporal_workflow_failed_total[5m]))

# Average workflow execution time
rate(temporal_workflow_endtoend_latency_sum[5m]) / rate(temporal_workflow_endtoend_latency_count[5m])

# Worker capacity utilization
temporal_worker_task_slots_used / (temporal_worker_task_slots_used + temporal_worker_task_slots_available)

# Activity failure rate
rate(temporal_activity_execution_failed_total[5m])
```

