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

## Temporal UI

Access the Temporal UI at: http://localhost:8080

You can view workflow executions, their status, and history in the UI.

## Project Structure

```
.
├── src/
│   ├── activities.ts    # Activity functions for API calls
│   ├── workflows.ts     # Temporal workflow definitions
│   ├── worker.ts         # Temporal worker
│   └── index.ts          # Express server
├── docker-compose.yml    # Docker Compose configuration
├── package.json
├── tsconfig.json
└── README.md
```

## Environment Variables

- `PORT` - Express server port (default: 3000)
- `TEMPORAL_ADDRESS` - Temporal server address (default: localhost:7233)

## Stopping the Services

```bash
docker-compose down
```

To remove volumes as well:
```bash
docker-compose down -v
```

