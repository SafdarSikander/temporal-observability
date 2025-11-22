# Temporal Observability Project

A Temporal workflow application that orchestrates multiple API calls to JSONPlaceholder using Express.js.

## Features

- Express.js REST API server
- Temporal workflow that orchestrates 4 JSONPlaceholder API calls:
  - Fetch a post
  - Fetch user information
  - Fetch comments for the post
  - Fetch an album
- Docker Compose setup for Temporal server
- **OpenTelemetry observability** with:
  - Distributed tracing for workflows, activities, and HTTP requests
  - Metrics collection and export
  - Grafana dashboards for visualization
  - Jaeger for trace visualization
  - Prometheus for metrics storage
- TypeScript support

## Prerequisites

- Node.js (v18 or higher)
- Docker and Docker Compose
- npm or yarn

## Setup

1. Install dependencies:
```bash
npm install
```

2. Start Temporal server using Docker Compose:
```bash
docker-compose up -d
```

This will start:
- Temporal server (port 7233)
- PostgreSQL database (port 5432)
- Temporal UI (port 8080)
- **OpenTelemetry Collector** (ports 4317, 4318, 8888, 8889)
- **Prometheus** (port 9090)
- **Grafana** (port 3001)
- **Jaeger** (port 16686)

3. Build the TypeScript project:
```bash
npm run build
```

## Running the Application

### Development Mode

You'll need two terminal windows:

**Terminal 1 - Start the Worker:**
```bash
npm run dev:worker
```

**Terminal 2 - Start the Express Server:**
```bash
npm run dev
```

**Note:** The build step is automatically run before starting in dev mode. Make sure to run `npm run build` first if you're running the compiled versions.

### Production Mode

**Terminal 1 - Start the Worker:**
```bash
npm run build
node dist/worker.js
```

**Terminal 2 - Start the Express Server:**
```bash
npm start
```

## API Endpoints

### Health Check
```
GET http://localhost:3000/health
```

### Start Workflow
```
POST http://localhost:3000/api/workflow
Content-Type: application/json

{
  "postId": 1,
  "albumId": 1
}
```

### Get Workflow Result
```
GET http://localhost:3000/api/workflow/:workflowId
```

## Example Usage

```bash
# Start a workflow
curl -X POST http://localhost:3000/api/workflow \
  -H "Content-Type: application/json" \
  -d '{"postId": 1, "albumId": 1}'

# Check workflow result (use workflowId from previous response)
curl http://localhost:3000/api/workflow/json-placeholder-1234567890
```

## Observability & Monitoring

### Temporal UI

Access the Temporal UI at: http://localhost:8080

You can view workflow executions, their status, and history in the UI.

### Grafana Dashboards

Access Grafana at: http://localhost:3001
- **Username:** `admin`
- **Password:** `admin`

The dashboard includes:
- Workflow execution rates and latency (P50, P95, P99)
- Activity execution rates and latency
- HTTP request rates and latency
- OpenTelemetry span and trace rates
- HTTP status code distribution
- Active workflow and activity counts

### Tempo Tracing

View distributed traces in Grafana:
1. Go to http://localhost:3001
2. Click on **Explore** (compass icon in left sidebar)
3. Select **Tempo** as the data source
4. Use queries like: `{ service.name="temporal-observability" }`

View distributed traces across:
- HTTP requests
- Temporal workflow executions
- Temporal activity executions
- External API calls (JSONPlaceholder)

**Note:** Jaeger v1 has reached end-of-life. This project uses Grafana Tempo, which is the recommended replacement. Traces can be viewed directly in Grafana's Explore feature.

### Prometheus Metrics

Access Prometheus at: http://localhost:9090

Query metrics using PromQL:
- `rate(temporal_client_workflow_start_total[5m])` - Workflow start rate
- `histogram_quantile(0.95, rate(temporal_workflow_duration_seconds_bucket[5m]))` - P95 workflow latency
- `rate(http_server_request_duration_seconds_count[5m])` - HTTP request rate

### OpenTelemetry Configuration

The application is instrumented with OpenTelemetry:
- **Traces** are exported to Tempo (via OTEL Collector) using OTLP
- **Metrics** are exported to Prometheus (via OTEL Collector) using OTLP
- **Auto-instrumentation** for HTTP, Express, and Axios
- **Custom instrumentation** for Temporal workflows and activities

Environment variables:
- `OTEL_EXPORTER_OTLP_ENDPOINT` - OTLP endpoint (default: http://localhost:4318)
- `SERVICE_NAME` - Service name for traces (default: temporal-observability)
- `OTEL_SDK_DISABLED` - Set to `true` to disable OpenTelemetry

## Project Structure

```
.
├── src/
│   ├── activities.ts              # Activity functions for API calls
│   ├── workflows.ts               # Temporal workflow definitions
│   ├── worker.ts                   # Temporal worker
│   ├── index.ts                    # Express server
│   ├── instrumentation.ts          # OpenTelemetry setup
│   └── temporal-instrumentation.ts # Temporal-specific instrumentation
├── grafana/
│   ├── provisioning/
│   │   ├── datasources/           # Prometheus datasource config
│   │   └── dashboards/            # Dashboard provisioning
│   └── dashboards/                # Grafana dashboard JSON files
├── docker-compose.yml              # Docker Compose configuration
├── otel-collector-config.yaml      # OpenTelemetry Collector config
├── prometheus-config.yaml          # Prometheus configuration
├── package.json
├── tsconfig.json
└── README.md
```

## Environment Variables

### Application
- `PORT` - Express server port (default: 3000)
- `TEMPORAL_ADDRESS` - Temporal server address (default: localhost:7233)

### OpenTelemetry
- `OTEL_EXPORTER_OTLP_ENDPOINT` - OTLP endpoint (default: http://localhost:4318)
- `SERVICE_NAME` - Service name for traces (default: temporal-observability)
- `OTEL_SDK_DISABLED` - Set to `true` to disable OpenTelemetry (default: false)

## Stopping the Services

```bash
docker-compose down
```

To remove volumes as well:
```bash
docker-compose down -v
```

