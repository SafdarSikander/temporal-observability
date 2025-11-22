# Temporal Observability Verification Guide

## Step 1: Start All Services

```bash
# Start the observability stack
docker-compose up -d

# Verify all containers are running
docker-compose ps
```

Expected output: All services should show "Up" status:
- postgresql
- temporal
- temporal-ui
- otel-collector
- jaeger
- zipkin
- prometheus

## Step 2: Start the Temporal Worker

```bash
# In a separate terminal
npm run build
npm run worker
```

Expected output:
```
Worker started, listening for tasks...
```

## Step 3: Start the API Server

```bash
# In another terminal
npm run build
npm start
```

Expected output:
```
Connected to Temporal server
Express server running on http://localhost:3000
```

## Step 4: Trigger a Workflow

```bash
# Send a POST request to trigger a workflow
curl -X POST http://localhost:3000/api/workflow \
  -H "Content-Type: application/json" \
  -d '{"postId": 1, "albumId": 1}'
```

## Step 5: Verify in Each Observability Tool

### 1. Jaeger (Distributed Tracing)
**URL:** http://localhost:16686

**What to check:**
1. Select service: `interceptors-sample` (from your instrumentation.ts)
2. Click "Find Traces"
3. You should see traces for:
   - Workflow execution (`jsonPlaceholderWorkflow`)
   - Activity calls (`fetchPost`, `fetchAlbum`, etc.)
   - HTTP requests made by your activities

**Expected spans:**
- Workflow spans showing the entire workflow execution
- Activity spans showing individual activity executions
- HTTP client spans showing external API calls

### 2. Zipkin (Alternative Tracing View)
**URL:** http://localhost:9411

**What to check:**
1. Click "Run Query" button
2. You should see the same traces as Jaeger, just in a different UI
3. Click on any trace to see the span details and timing

### 3. Prometheus (Metrics)
**URL:** http://localhost:9091

**What to check:**
1. Go to Status → Targets
2. Verify that `otel-collector` target is UP
3. Go to Graph tab
4. Try these queries:

**Temporal Worker Metrics:**
```promql
# Total workflow executions
temporal_workflow_completed_total

# Workflow execution duration
temporal_workflow_endtoend_latency_bucket

# Activity execution count
temporal_activity_execution_latency_count

# Worker polling metrics
temporal_worker_task_slots_available
```

**Node.js Process Metrics:**
```promql
# Node.js heap memory usage
nodejs_heap_size_used_bytes

# HTTP request duration
http_server_duration_bucket

# Active handles
nodejs_active_handles_total
```

### 4. OpenTelemetry Collector Health
**URL:** http://localhost:13133/

Check if the OTel Collector is healthy (if health_check extension is enabled)

### 5. Node.js Metrics Endpoint
**URL:** http://localhost:9092/metrics

This is the Prometheus exporter from your Node.js app. You should see raw Prometheus metrics format showing:
- Node.js runtime metrics
- HTTP server metrics
- Custom application metrics

## Step 6: Verify Logs

Check your worker and API server console output. You should see:
- Workflow execution logs
- Activity execution logs
- Any custom logs you've added

## Troubleshooting

### No traces appearing in Jaeger/Zipkin?

1. **Check OTel Collector logs:**
```bash
docker-compose logs otel-collector
```

2. **Verify OTel Collector is receiving data:**
```bash
# Should show received spans
docker-compose logs otel-collector | grep -i "spans"
```

3. **Check if your app is connecting to OTel:**
```bash
# Test the connection
nc -zv localhost 4317
```

### No metrics in Prometheus?

1. **Check Prometheus targets:**
   - Go to http://localhost:9091/targets
   - Ensure `otel-collector:9090` is UP

2. **Check OTel Collector Prometheus endpoint:**
```bash
curl http://localhost:9090/metrics
```
   - You should see Prometheus-formatted metrics

3. **Check Node.js metrics endpoint:**
```bash
curl http://localhost:9092/metrics
```

4. **Verify Prometheus configuration:**
```bash
docker-compose exec prometheus cat /etc/prometheus/prometheus.yml
```

### OTel Collector not starting?

1. **Check configuration syntax:**
```bash
docker-compose logs otel-collector
```

2. **Verify config file is mounted:**
```bash
docker-compose exec otel-collector cat /etc/otel-collector-config.yaml
```

### Connection refused errors?

If you see "connection refused" errors in your worker/app logs:

1. **Check if OTel Collector is running:**
```bash
docker-compose ps otel-collector
```

2. **Verify port 4317 is exposed:**
```bash
netstat -an | grep 4317
# or on Windows PowerShell:
# Get-NetTCPConnection -LocalPort 4317
```

3. **Check firewall settings** - ensure port 4317 is not blocked

## Sample Test Script

Create a test script to generate multiple workflow executions:

```bash
# test-observability.sh
for i in {1..10}
do
  echo "Triggering workflow $i"
  curl -X POST http://localhost:3000/api/workflow \
    -H "Content-Type: application/json" \
    -d "{\"postId\": $i, \"albumId\": $i}"
  echo ""
  sleep 2
done

echo "Check Jaeger: http://localhost:16686"
echo "Check Zipkin: http://localhost:9411"
echo "Check Prometheus: http://localhost:9091"
```

Run it:
```bash
chmod +x test-observability.sh
./test-observability.sh
```

## Key Metrics to Monitor

### Workflow Health
- `temporal_workflow_completed_total` - Total completed workflows
- `temporal_workflow_failed_total` - Failed workflows
- `temporal_workflow_endtoend_latency` - End-to-end execution time

### Activity Health
- `temporal_activity_execution_latency` - Activity execution time
- `temporal_activity_execution_failed_total` - Failed activities

### Worker Health
- `temporal_worker_task_slots_available` - Available task slots
- `temporal_worker_task_slots_used` - Used task slots
- `temporal_long_request_total` - Long-running requests

### System Health
- `nodejs_heap_size_used_bytes` - Memory usage
- `process_cpu_seconds_total` - CPU usage
- `http_server_duration` - API response times

## Dashboard Setup

Consider setting up Grafana for better visualization:

```yaml
# Add to docker-compose.yml
  grafana:
    image: grafana/grafana:latest
    container_name: grafana
    ports:
      - "3001:3000"
    environment:
      - GF_SECURITY_ADMIN_PASSWORD=admin
    volumes:
      - grafana-data:/var/lib/grafana
    networks:
      - temporal-network
    depends_on:
      - prometheus
```

Then access Grafana at http://localhost:3001 and add Prometheus as a data source.

## Quick Health Check Commands

```bash
# Check all services
docker-compose ps

# View OTel Collector metrics
curl http://localhost:9090/metrics | grep temporal

# View Node.js app metrics
curl http://localhost:9092/metrics | grep nodejs

# Test workflow execution
curl -X POST http://localhost:3000/api/workflow \
  -H "Content-Type: application/json" \
  -d '{"postId": 1, "albumId": 1}'
```

## Success Criteria

✅ All Docker containers are running
✅ Worker connects and starts polling
✅ Workflow executes successfully
✅ Traces appear in Jaeger UI
✅ Traces appear in Zipkin UI
✅ Metrics appear in Prometheus
✅ No error logs in OTel Collector
✅ Prometheus targets show as UP

