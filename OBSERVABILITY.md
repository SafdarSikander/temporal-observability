# Observability Setup Guide

This project includes comprehensive OpenTelemetry observability for Temporal workflows, activities, and HTTP requests.

## Architecture

```
Application (Express + Temporal Worker)
    ↓ (OTLP HTTP)
OpenTelemetry Collector
    ↓ (Traces)          ↓ (Metrics)
Jaeger              Prometheus
    ↓                      ↓
Jaeger UI          Grafana Dashboards
```

## Quick Start

1. **Start all services:**
   ```bash
   docker-compose up -d
   ```

2. **Install dependencies and build:**
   ```bash
   npm install
   npm run build
   ```

3. **Start the worker (Terminal 1):**
   ```bash
   npm run dev:worker
   ```

4. **Start the Express server (Terminal 2):**
   ```bash
   npm run dev
   ```

5. **Generate some traffic:**
   ```bash
   curl -X POST http://localhost:3000/api/workflow \
     -H "Content-Type: application/json" \
     -d '{"postId": 1, "albumId": 1}'
   ```

## Accessing Observability Tools

### Grafana
- **URL:** http://localhost:3001
- **Username:** `admin`
- **Password:** `admin`
- **Dashboard:** "Temporal Observability Dashboard" (auto-provisioned)

### Jaeger
- **URL:** http://localhost:16686
- View distributed traces across workflows, activities, and HTTP requests

### Prometheus
- **URL:** http://localhost:9090
- Query metrics using PromQL

### Temporal UI
- **URL:** http://localhost:8080
- View workflow executions and history

## Metrics Available

### Temporal Metrics
- `temporal_client_workflow_start_total` - Total workflow starts
- `temporal_workflow_duration_seconds` - Workflow execution duration (histogram)
- `temporal_activity_executions_total` - Total activity executions
- `temporal_activity_duration_seconds` - Activity execution duration (histogram)

### HTTP Metrics
- `http_server_request_duration_seconds` - HTTP request duration (histogram)
- `http_server_request_duration_seconds_count` - Total HTTP requests
- `http_server_request_duration_seconds_sum` - Sum of HTTP request durations

### OpenTelemetry Metrics
- `otel_traces` - Total traces
- `otel_spans` - Total spans
- Various span and trace metrics by operation and service

## Traces

Traces are automatically generated for:
- HTTP requests (Express routes)
- Temporal workflow executions
- Temporal activity executions
- External HTTP calls (Axios)

Each trace includes:
- Span duration
- Status (success/error)
- Attributes (workflow ID, activity name, HTTP method, etc.)
- Parent-child relationships

## Custom Instrumentation

The project includes custom instrumentation in `src/temporal-instrumentation.ts`:
- `instrumentTemporalWorkflow()` - Instrument workflow executions
- `instrumentTemporalActivity()` - Instrument activity executions
- `instrumentTemporalClient()` - Instrument client operations

## Configuration

### OpenTelemetry Collector
Configuration: `otel-collector-config.yaml`
- Receives OTLP on ports 4317 (gRPC) and 4318 (HTTP)
- Exports traces to Jaeger
- Exports metrics to Prometheus (port 8889)

### Prometheus
Configuration: `prometheus-config.yaml`
- Scrapes metrics from OTEL Collector (port 8889)
- Stores metrics in time-series database

### Grafana
- Auto-provisions Prometheus datasource
- Auto-loads dashboard from `grafana/dashboards/`

## Troubleshooting

### No metrics in Grafana
1. Check if Prometheus is scraping: http://localhost:9090/targets
2. Verify OTEL Collector is running: `docker-compose logs otel-collector`
3. Check if metrics are being exported: http://localhost:8889/metrics

### No traces in Jaeger
1. Verify OTEL Collector is receiving traces: `docker-compose logs otel-collector`
2. Check Jaeger is running: `docker-compose ps jaeger`
3. Ensure application is sending traces to `http://localhost:4318`

### Disable OpenTelemetry
Set environment variable:
```bash
export OTEL_SDK_DISABLED=true
```

## Environment Variables

- `OTEL_EXPORTER_OTLP_ENDPOINT` - OTLP endpoint (default: http://localhost:4318)
- `SERVICE_NAME` - Service name for traces (default: temporal-observability)
- `OTEL_SDK_DISABLED` - Disable OpenTelemetry (default: false)

