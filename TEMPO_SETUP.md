# Grafana Tempo Setup Guide

## Overview

Grafana Tempo is now configured as the primary distributed tracing backend for your Temporal observability stack. Tempo provides:

- ✅ Native Grafana integration with seamless correlation
- ✅ Cost-effective object storage backend (local filesystem for development)
- ✅ TraceQL query language for powerful trace searches
- ✅ Service graph generation from traces
- ✅ Metrics generation from spans (RED metrics)
- ✅ Exemplar support linking metrics to traces

## Architecture

```
Worker/API (Node.js)
    │
    └─ Traces (OTLP) ──> OTel Collector (4317)
                              │
                              └─ OTLP ──> Tempo (4317)
                                            │
                                            ├─ Store ──> Local Filesystem
                                            │
                                            └─ Metrics ──> Prometheus (9090)

Grafana (3001)
    │
    ├─ Query Traces ──> Tempo (3200)
    │
    └─ Query Metrics ──> Prometheus (9090)
         │
         └─ Exemplars link back to Tempo traces
```

## What's New

### 1. Tempo Service
- **Port 3200**: Tempo HTTP API for Grafana queries
- **Port 4317**: OTLP gRPC receiver (internal Docker network)
- **Port 4318**: OTLP HTTP receiver (internal Docker network)

### 2. OTel Collector Changes
- Now sends traces to Tempo via `otlp/tempo` exporter
- Jaeger and Zipkin are optional (use `--profile optional` to enable)

### 3. Grafana Integration
- Tempo datasource pre-configured
- TraceQL editor enabled
- Metrics-to-traces correlation via exemplars
- Service graph visualization
- Node graph visualization

### 4. Metrics Generator
Tempo generates RED metrics from traces:
- **R**ate: Request rate per service
- **E**rror: Error rate per service
- **D**uration: Latency percentiles per service

These are automatically sent to Prometheus!

## Quick Start

### 1. Start the Stack

```powershell
# Stop existing services
docker-compose down

# Start with Tempo (Jaeger/Zipkin disabled by default)
docker-compose up -d

# Check Tempo is running
docker-compose ps tempo
```

### 2. Verify Tempo

```powershell
# Check Tempo is ready
curl http://localhost:3200/ready

# Should return: "ready"
```

### 3. Start Your Application

```powershell
# Terminal 1: Worker
npm run worker

# Terminal 2: API
npm start

# Terminal 3: Trigger workflows
Invoke-WebRequest -Uri "http://localhost:3000/api/workflow" -Method POST -ContentType "application/json" -Body '{"postId": 1, "albumId": 1}'
```

### 4. View Traces in Grafana

1. Open Grafana: http://localhost:3001
2. Go to **Explore** (compass icon on left sidebar)
3. Select **Tempo** datasource from the dropdown
4. Click **Search** tab
5. Click **Run query** to see all traces

Or use the dashboard link: Click "Tempo Traces" in the dashboard header

## Using Tempo in Grafana

### Search for Traces

#### 1. Search Tab (Simple)
- **Service Name**: Select `interceptors-sample`
- **Span Name**: Filter by span name (e.g., `RunWorkflow`, `Activity`)
- **Duration**: Set min/max duration filters
- **Tags**: Filter by tags (e.g., `workflow_type=jsonPlaceholderWorkflow`)

#### 2. TraceQL (Advanced)

TraceQL is a powerful query language for traces. Examples:

```traceql
# Find all traces for a specific service
{ .service.name = "interceptors-sample" }

# Find slow workflow executions (>5 seconds)
{ .service.name = "interceptors-sample" && duration > 5s }

# Find traces with errors
{ .service.name = "interceptors-sample" && status = error }

# Find specific workflow type
{ .workflow_type = "jsonPlaceholderWorkflow" }

# Find traces that called a specific activity
{ span.activity_type = "fetchPost" }

# Complex query: slow workflows with errors
{ 
  .service.name = "interceptors-sample" 
  && duration > 2s 
  && status = error 
}

# Find traces by specific span attributes
{ span.http.method = "GET" && span.http.status_code >= 400 }
```

#### 3. Service Graph

View service dependencies and communication patterns:

1. In Explore, select **Tempo** datasource
2. Click **Service Graph** tab
3. See visual graph of service interactions
4. Metrics show request rate, error rate, and duration

#### 4. Node Graph

Visualize individual trace spans:

1. Click on any trace in search results
2. Click **Node Graph** tab at the top
3. See visual representation of spans and their relationships

### Correlation Features

#### Metrics → Traces (Exemplars)

When viewing a metric in Grafana:
1. Look for diamond icons (◆) on metric graphs
2. These are exemplars - actual trace samples for that metric point
3. Click a diamond to jump directly to the trace

Example in Prometheus query:
```promql
histogram_quantile(0.95, sum(rate(temporal_workflow_endtoend_latency_bucket[5m])) by (le))
```
Click exemplar diamonds to see which specific workflows contributed to that latency.

#### Traces → Metrics

From any trace view:
1. Click on a span
2. Look for **Related** section in span details
3. See links to related metrics in Prometheus

#### Traces → Logs (Future)

When you add Loki for logs:
- Traces will automatically link to logs by trace ID
- Logs will link back to traces
- See the full context: metrics → traces → logs

## Tempo Features

### 1. TraceQL Search

```traceql
# Find all Temporal workflows
{ .service.name = "interceptors-sample" && name =~ ".*Workflow.*" }

# Find activities that took longer than 100ms
{ 
  .service.name = "interceptors-sample" 
  && span.activity_type != nil
  && duration > 100ms 
}

# Find traces with specific workflow IDs
{ .workflow.id =~ "json-placeholder-.*" }

# Find traces in a specific time range with errors
{ 
  .service.name = "interceptors-sample" 
  && status = error 
  && duration > 1s 
}

# Count spans by type
{ .service.name = "interceptors-sample" } | count() by (span.kind)
```

### 2. Span Metrics

Tempo automatically generates these metrics and sends them to Prometheus:

```promql
# Request rate per operation
rate(traces_spanmetrics_calls_total[5m])

# Error rate per operation
rate(traces_spanmetrics_calls_total{status_code="STATUS_CODE_ERROR"}[5m])

# Duration percentiles per operation
histogram_quantile(0.95, sum(rate(traces_spanmetrics_duration_bucket[5m])) by (le, operation))

# Service graph metrics (service-to-service)
traces_service_graph_request_total
traces_service_graph_request_failed_total
traces_service_graph_request_server_seconds_bucket
```

### 3. Service Graph

Tempo generates a service dependency graph:
- Shows all services and how they communicate
- Request rates between services
- Error rates
- Latency percentiles

Access via: Explore → Tempo → Service Graph tab

### 4. Data Retention

Current configuration:
- **Block retention**: 1 hour
- **WAL**: Local filesystem
- **Blocks**: Local filesystem

For production, configure S3/GCS/Azure blob storage.

## Configuration

### Tempo Config (`tempo-config.yaml`)

Key settings:

```yaml
# OTLP receivers (where traces come from)
distributor:
  receivers:
    otlp:
      protocols:
        grpc:
          endpoint: 0.0.0.0:4317

# Storage (currently local, use S3/GCS in prod)
storage:
  trace:
    backend: local
    local:
      path: /tmp/tempo/blocks

# Metrics generator (sends RED metrics to Prometheus)
metrics_generator:
  storage:
    remote_write:
      - url: http://prometheus:9090/api/v1/write
        send_exemplars: true
  processors: 
    - service-graphs    # Service dependency graph
    - span-metrics      # RED metrics per span
    - local-blocks      # Store metrics with traces
```

### OTel Collector Config

Traces pipeline:
```yaml
exporters:
  otlp/tempo:
    endpoint: tempo:4317
    tls:
      insecure: true

service:
  pipelines:
    traces:
      receivers: [otlp]
      processors: [batch]
      exporters: [otlp/tempo, debug]
```

## Optional: Keep Jaeger/Zipkin

If you want to use Jaeger or Zipkin alongside Tempo:

```powershell
# Start with optional services
docker-compose --profile optional up -d
```

This will also start:
- Jaeger UI: http://localhost:16686
- Zipkin UI: http://localhost:9411

Uncomment the exporters in `otel-collector-config.yaml`:
```yaml
exporters:
  otlp/jaeger:
    endpoint: jaeger:4317
    tls:
      insecure: true
  
  zipkin:
    endpoint: http://zipkin:9411/api/v2/spans

service:
  pipelines:
    traces:
      exporters: [otlp/tempo, otlp/jaeger, zipkin, debug]
```

Then restart OTel Collector:
```powershell
docker-compose restart otel-collector
```

## Troubleshooting

### No traces in Tempo?

1. **Check Tempo is running:**
```powershell
docker-compose ps tempo
curl http://localhost:3200/ready
```

2. **Check OTel Collector is sending to Tempo:**
```powershell
docker-compose logs otel-collector | Select-String "tempo"
```

3. **Verify traces are being generated:**
```powershell
# Execute a workflow
Invoke-WebRequest -Uri "http://localhost:3000/api/workflow" -Method POST -ContentType "application/json" -Body '{"postId": 1}'

# Check Tempo logs
docker-compose logs tempo --tail=50
```

4. **Check Tempo metrics:**
```powershell
curl http://localhost:3200/metrics | Select-String "tempo"
```

### Tempo datasource not working in Grafana?

1. **Test datasource:**
   - Go to http://localhost:3001/connections/datasources
   - Click "Tempo"
   - Click "Test" button
   - Should show "Data source is working"

2. **Check URL:**
   - Should be: `http://tempo:3200`
   - Access: `Server (default)`

3. **Restart Grafana:**
```powershell
docker-compose restart grafana
```

### Traces not correlating with metrics?

1. **Check exemplars are enabled in Prometheus:**
```powershell
curl http://localhost:9091/api/v1/query?query=up
```

2. **Verify Tempo is sending metrics to Prometheus:**
```promql
# Check for Tempo-generated metrics
traces_spanmetrics_calls_total
traces_service_graph_request_total
```

3. **Check Prometheus remote write:**
```powershell
docker-compose logs tempo | Select-String "remote_write"
```

### Service Graph not showing?

1. Wait a few minutes after starting - it takes time to build
2. Execute multiple workflows to generate service interactions
3. Check if service graph metrics exist:
```promql
traces_service_graph_request_total
```

## Advanced Features

### 1. Search by Trace ID

If you have a trace ID from logs or Temporal UI:

```traceql
# Direct trace ID lookup (replace with actual ID)
{ .trace_id = "abc123def456" }
```

Or use the Trace ID search box in Grafana.

### 2. Aggregate Queries

```traceql
# Count traces per service
{ } | count() by (.service.name)

# Average duration by operation
{ .service.name = "interceptors-sample" } | avg(duration) by (.operation)

# Max duration by workflow type
{ .workflow_type != nil } | max(duration) by (.workflow_type)
```

### 3. Filtering and Grouping

```traceql
# Find 95th percentile of workflow durations
{
  .service.name = "interceptors-sample" 
  && name =~ ".*Workflow.*"
} | quantile(duration, 0.95)

# Count errors by activity type
{
  .service.name = "interceptors-sample"
  && status = error
} | count() by (span.activity_type)
```

### 4. Comparing Time Ranges

Use Grafana's time range picker to compare:
1. Select a time range (e.g., last 15 minutes)
2. Run a TraceQL query
3. Change time range to compare (e.g., previous 15 minutes)
4. See how trace patterns changed

## Production Considerations

### 1. Storage Backend

Replace local storage with object storage:

```yaml
storage:
  trace:
    backend: s3  # or gcs, azure
    s3:
      bucket: my-tempo-traces
      endpoint: s3.amazonaws.com
      access_key: ${S3_ACCESS_KEY}
      secret_key: ${S3_SECRET_KEY}
```

### 2. Retention

Configure appropriate retention:

```yaml
compactor:
  compaction:
    block_retention: 720h  # 30 days
```

### 3. Rate Limiting

Protect Tempo from overload:

```yaml
distributor:
  rate_limiting:
    enabled: true
    strategy: local
    rate_limit_burst_size: 50000
```

### 4. Caching

Add caching for better query performance:

```yaml
cache:
  background:
    writeback_goroutines: 10
  memcached:
    addresses:
      - memcached:11211
```

### 5. Monitoring Tempo

Monitor Tempo itself:
- Check `/metrics` endpoint: http://localhost:3200/metrics
- Create Grafana dashboard for Tempo metrics
- Alert on ingestion rate, query latency, storage usage

## Benefits of Tempo vs Jaeger/Zipkin

| Feature | Tempo | Jaeger | Zipkin |
|---------|-------|--------|--------|
| **Native Grafana Integration** | ✅ Excellent | ⚠️ Via plugin | ⚠️ Via plugin |
| **Cost at Scale** | ✅ Very low (object storage) | ❌ High (database) | ❌ High (database) |
| **Query Language** | ✅ TraceQL | ❌ Basic | ❌ Basic |
| **Metrics from Traces** | ✅ Built-in | ❌ Separate tool | ❌ No |
| **Service Graph** | ✅ Built-in | ⚠️ Limited | ❌ No |
| **Exemplars** | ✅ Native | ❌ No | ❌ No |
| **Setup Complexity** | ✅ Simple | ⚠️ Medium | ✅ Simple |

## Access Points

| Service | URL | Purpose |
|---------|-----|---------|
| **Tempo (via Grafana)** | http://localhost:3001/explore | Query traces with TraceQL |
| **Tempo API** | http://localhost:3200 | Direct API access |
| **Tempo Metrics** | http://localhost:3200/metrics | Tempo's own metrics |
| **Grafana Dashboard** | http://localhost:3001/d/temporal-observability | Main dashboard |
| **Service Graph** | Grafana Explore → Tempo → Service Graph | Dependency visualization |

## Next Steps

1. ✅ Execute workflows to generate traces
2. ✅ Explore traces in Grafana
3. ✅ Try TraceQL queries
4. ✅ Check service graph
5. ⏭️ Add Loki for log correlation
6. ⏭️ Create alerts based on trace metrics
7. ⏭️ Build custom dashboards with trace data
8. ⏭️ Configure object storage for production

## Resources

- **Tempo Documentation**: https://grafana.com/docs/tempo/latest/
- **TraceQL Guide**: https://grafana.com/docs/tempo/latest/traceql/
- **Best Practices**: https://grafana.com/docs/tempo/latest/operations/
- **Grafana Integration**: https://grafana.com/docs/grafana/latest/datasources/tempo/

Enjoy your new distributed tracing with Tempo! 🚀

