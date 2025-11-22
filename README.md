# Temporal Observability Project

A complete Temporal workflow application with full observability stack - metrics, traces, and visualization.

## Features

- 🚀 Express.js REST API server
- ⏱️ Temporal workflow that orchestrates 4 JSONPlaceholder API calls:
  - Fetch a post
  - Fetch user information
  - Fetch comments for the post
  - Fetch an album
- 📊 Complete Observability Stack:
  - **Grafana** - Pre-built dashboards with 11+ panels
  - **Prometheus** - Metrics collection and storage
  - **Jaeger** - Distributed tracing UI
  - **Zipkin** - Alternative trace viewer
  - **OpenTelemetry Collector** - Telemetry aggregation
- 🐳 Docker Compose setup with all services
- 📝 TypeScript support with full type safety

## Quick Start

Get everything running in 5 minutes! 🚀

```powershell
# 1. Start all services
docker-compose up -d

# 2. Build the project
npm install
npm run build

# 3. Start worker (in terminal 1)
npm run worker

# 4. Start API server (in terminal 2)
npm start

# 5. Trigger a workflow
Invoke-WebRequest -Uri "http://localhost:3000/api/workflow" -Method POST -ContentType "application/json" -Body '{"postId": 1, "albumId": 1}'

# 6. View in Grafana
# Open http://localhost:3001 (admin/admin)
```

📖 **Detailed Setup Guide:** See [QUICKSTART_GRAFANA.md](QUICKSTART_GRAFANA.md)

## Prerequisites

- Node.js (v18 or higher)
- Docker and Docker Compose
- npm or yarn
- PowerShell (Windows) or Bash (Linux/Mac)

## Setup

1. Install dependencies:
```bash
npm install
```

2. Start the complete stack using Docker Compose:
```bash
docker-compose up -d
```

This will start:
- **Temporal server** (port 7233)
- **PostgreSQL database** (port 5432)
- **Temporal UI** (port 8080)
- **Grafana** (port 3001) - Dashboards and visualization
- **Prometheus** (port 9091) - Metrics storage
- **Jaeger** (port 16686) - Distributed tracing
- **Zipkin** (port 9411) - Alternative trace UI
- **OpenTelemetry Collector** (port 4317) - Telemetry ingestion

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

### Grafana Dashboards
Access Grafana at: **http://localhost:3001** (admin/admin)

Pre-built dashboard includes:
- Workflow execution rates and success rates
- Execution time percentiles (p50, p95, p99)
- Activity performance by type
- Worker capacity and utilization
- System health and cache metrics
- Node.js memory and CPU usage

**Direct dashboard link:** http://localhost:3001/d/temporal-observability

### Jaeger - Distributed Tracing
Access Jaeger at: **http://localhost:16686**

View detailed traces showing:
- Complete workflow execution timeline
- Individual activity spans
- HTTP request traces
- Performance bottlenecks

### Prometheus - Metrics
Access Prometheus at: **http://localhost:9091**

Query metrics directly:
```promql
# Workflow completion rate
rate(temporal_workflow_completed_total[5m])

# Worker capacity
temporal_worker_task_slots_available
```

### Temporal UI
Access the Temporal UI at: **http://localhost:8080**

You can view workflow executions, their status, and history in the UI.

### Verification Script

Run the test script to verify all metrics are flowing:

```powershell
.\test-metrics.ps1
```

Or manually check:
```powershell
# Check if Temporal metrics are available
curl http://localhost:9090/metrics | Select-String "temporal"
```

## Project Structure

```
.
├── src/
│   ├── activities.ts         # Activity functions for API calls
│   ├── workflows.ts          # Temporal workflow definitions
│   ├── worker.ts             # Temporal worker with OTel
│   ├── instrumentation.ts    # OpenTelemetry setup
│   └── index.ts              # Express server
├── grafana/
│   ├── provisioning/
│   │   ├── datasources/      # Prometheus, Jaeger datasources
│   │   └── dashboards/       # Dashboard provisioning
│   └── dashboards/
│       └── temporal-metrics.json  # Pre-built dashboard
├── docker-compose.yml        # Complete observability stack
├── otel-collector-config.yaml    # OTel Collector config
├── prometheus.yaml           # Prometheus scrape config
├── test-metrics.ps1          # Verification script
├── QUICKSTART_GRAFANA.md     # Quick start guide
├── GRAFANA_SETUP.md          # Detailed Grafana guide
└── README.md
```

## Environment Variables

- `PORT` - Express server port (default: 3000)
- `TEMPORAL_ADDRESS` - Temporal server address (default: localhost:7233)

## Documentation

- **[QUICKSTART_GRAFANA.md](QUICKSTART_GRAFANA.md)** - 5-minute quick start guide
- **[GRAFANA_SETUP.md](GRAFANA_SETUP.md)** - Detailed Grafana configuration and usage
- **[TEMPORAL_METRICS_FIX.md](TEMPORAL_METRICS_FIX.md)** - How metrics work and troubleshooting
- **[OBSERVABILITY_VERIFICATION.md](OBSERVABILITY_VERIFICATION.md)** - Complete verification guide

## Service URLs

| Service | URL | Purpose | Credentials |
|---------|-----|---------|-------------|
| **Grafana** | http://localhost:3001 | Dashboards & visualization | admin / admin |
| **Jaeger** | http://localhost:16686 | Distributed tracing UI | - |
| **Prometheus** | http://localhost:9091 | Metrics query interface | - |
| **Temporal UI** | http://localhost:8080 | Workflow management | - |
| **Zipkin** | http://localhost:9411 | Alternative trace viewer | - |
| **API Server** | http://localhost:3000 | Workflow triggers | - |
| **OTel Collector** | http://localhost:9090/metrics | Raw metrics endpoint | - |
| **Node.js Metrics** | http://localhost:9092/metrics | App metrics endpoint | - |

## Architecture

```
Worker (Node.js)
    │
    ├─ Metrics ──────> OTel Collector (4317) ──┬─> Prometheus (9091) ──> Grafana (3001)
    │                                            │
    └─ Traces ───────> OTel Collector (4317) ──┼─> Jaeger (16686)
                                                 │
API Server (3000)                                └─> Zipkin (9411)
    │
    └─ Traces ───────> OTel Collector (4317)

Temporal Server (7233) + PostgreSQL (5432) + Temporal UI (8080)
```

## Troubleshooting

### No metrics in Grafana?
1. Ensure worker is running: `npm run worker`
2. Execute a workflow to generate metrics
3. Check metrics endpoint: `curl http://localhost:9090/metrics | Select-String "temporal"`
4. Run verification: `.\test-metrics.ps1`

### Services not starting?
```powershell
# Check status
docker-compose ps

# View logs
docker-compose logs [service-name]

# Restart a service
docker-compose restart [service-name]
```

### Worker connection errors?
- Ensure Temporal is running: `docker-compose ps temporal`
- Check OTel Collector: `docker-compose ps otel-collector`
- Verify ports are not in use: `netstat -an | findstr "4317"`

## Stopping the Services

```bash
docker-compose down
```

To remove volumes as well:
```bash
docker-compose down -v
```

## Contributing

Feel free to open issues or submit pull requests for improvements!

## License

MIT

