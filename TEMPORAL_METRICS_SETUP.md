# Temporal Metrics Dashboard Setup

## ✅ What Was Added

I've added panels to the dashboard for all the Temporal metrics you mentioned:

### New Panels Added:

1. **Temporal Schedule to Start Latency (P95)**
   - `temporal_activity_schedule_to_start_latency` (P95)
   - `temporal_workflow_task_schedule_to_start_latency` (P95)

2. **Temporal Worker Poll Metrics**
   - `temporal_worker_poll_success` (rate)
   - `temporal_worker_poll_no_task` (rate)

3. **Active Tasks** (Stat Panel)
   - `temporal_worker_tasks_active` (current value)

4. **Tasks in Queue** (Stat Panel)
   - `temporal_worker_tasks_queue` (current value)

5. **Tasks Completed/sec** (Stat Panel)
   - `temporal_worker_tasks_completed` (rate)

6. **Temporal Worker Task Metrics** (Time Series)
   - Active Tasks
   - Tasks in Queue
   - Completed/sec

## 🔧 Configuration Updated

1. **Fixed `src/runtime-metrics.ts`**:
   - Now properly configures Temporal Runtime metrics to export via OpenTelemetry
   - Uses `Runtime.instance().metrics.exporter = metrics.getGlobalMeterProvider()`

## 📊 How to See Temporal Metrics

### Step 1: Restart Worker
The worker needs to be restarted to apply the runtime metrics configuration:

```powershell
# Stop current worker (Ctrl+C if running)
# Then restart:
npm run dev:worker
```

### Step 2: Generate Workflow Traffic
Generate some workflow executions:

```powershell
.\test-metrics.ps1
# Or manually:
for ($i = 1; $i -le 10; $i++) {
    $body = @{ postId = $i; albumId = $i } | ConvertTo-Json
    Invoke-WebRequest -Uri "http://localhost:3000/api/workflow" `
        -Method POST -ContentType "application/json" -Body $body -UseBasicParsing
    Start-Sleep -Seconds 2
}
```

### Step 3: Wait and Refresh Dashboard
1. Wait 30-60 seconds for metrics to be exported
2. Go to Grafana dashboard
3. Set time range to "Last 15 minutes"
4. Click refresh

## 🔍 Verify Metrics Are Being Exported

Check if Temporal metrics exist in Prometheus:

```powershell
# Check all Temporal metrics
Invoke-WebRequest -Uri "http://localhost:9090/api/v1/label/__name__/values" -UseBasicParsing | 
    ConvertFrom-Json | 
    Select-Object -ExpandProperty data | 
    Where-Object { $_ -match "^temporal_" } | 
    Sort-Object

# Check specific metric
Invoke-WebRequest -Uri "http://localhost:9090/api/v1/query?query=temporal_worker_tasks_active" -UseBasicParsing | 
    ConvertFrom-Json | 
    Select-Object -ExpandProperty data | 
    Select-Object -ExpandProperty result
```

## ⚠️ If Metrics Don't Appear

1. **Check worker logs**:
   - Should see: "Temporal runtime metrics configured to export via OpenTelemetry"
   - Should see: "Worker started, listening for tasks..."

2. **Verify worker is processing tasks**:
   - Check Temporal UI: http://localhost:8088
   - Should see workflow executions

3. **Check OTEL Collector logs**:
   ```powershell
   docker-compose logs otel-collector --tail 20 | Select-String -Pattern "temporal|metric"
   ```

4. **Verify metrics endpoint**:
   ```powershell
   # Check OTEL Collector metrics endpoint
   Invoke-WebRequest -Uri "http://localhost:8889/metrics" -UseBasicParsing | 
       Select-String -Pattern "temporal_" | 
       Select-Object -First 10
   ```

## 📝 Expected Behavior

Once working, you should see:
- **Schedule to Start Latency**: Shows how long tasks wait before starting
- **Worker Poll Metrics**: Shows poll success rate and no-task polls
- **Active Tasks**: Current number of tasks being processed
- **Tasks in Queue**: Current number of tasks waiting
- **Tasks Completed**: Rate of task completion

All panels will show "No data" until:
1. Worker is running with metrics configured
2. Workflows/activities are executing
3. Metrics have been exported (30-60 seconds after activity)

The dashboard is now ready - just need to ensure the worker is running with the updated configuration!



