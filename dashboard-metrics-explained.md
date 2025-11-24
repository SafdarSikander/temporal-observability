# Temporal Observability Dashboard - Metrics Explained

## Dashboard Panels Overview

### 1. **Workflow Execution Rate**
**Query:** `rate(temporal_workflow_completed_total[5m])`

**What it shows:** The rate of completed workflows per second, averaged over a 5-minute window.

**How to interpret:**
- Higher values = more workflows completing per second
- This is a **rate** metric, so it shows throughput
- Example: 0.5 = half a workflow per second = 30 workflows per minute

**Use cases:**
- Monitor system throughput
- Detect performance degradation
- Capacity planning

---

### 2. **Workflow Success Rate**
**Query:** `rate(temporal_workflow_completed_total[5m])`

**What it shows:** Percentage of successful workflow completions.

**Issue you found:** Shows 182% - This is incorrect!

**Problem:** The query needs to compare completed vs failed workflows. Current implementation only shows completion rate.

**Correct formula should be:**
```
(rate(temporal_workflow_completed_total[5m]) / 
 (rate(temporal_workflow_completed_total[5m]) + rate(temporal_workflow_failed_total[5m]))) * 100
```

---

### 3. **Total Workflows (24h)**
**Query:** `sum(increase(temporal_workflow_completed_total[24h]))`

**What it shows:** Total number of workflows completed in the last 24 hours.

**Discrepancy (545 vs 536):** This can happen because:
- **Dashboard:** Counts completions based on Prometheus scrape intervals
- **Temporal UI:** Shows actual workflow executions from the database
- **Reason:** Small timing differences, scraping intervals, or counter resets
- **Normal:** ±2% variance is acceptable

**How to interpret:**
- This is a cumulative counter
- Shows volume of work processed
- Good for daily reporting and capacity planning

---

### 4. **Workflow Execution Time (Percentiles)**
**Queries:**
- P50: `histogram_quantile(0.50, sum(rate(temporal_workflow_endtoend_latency_milliseconds_bucket[5m])) by (le))`
- P95: `histogram_quantile(0.95, ...)`
- P99: `histogram_quantile(0.99, ...)`

**What it shows:** End-to-end workflow execution time from start to completion.

**How to interpret:**
- **P50 (median):** 50% of workflows complete faster than this
- **P95:** 95% of workflows complete faster than this (slow outliers excluded)
- **P99:** 99% of workflows complete faster than this

**Example:**
- P50 = 2000ms → Half of workflows finish in under 2 seconds
- P95 = 5000ms → 95% finish in under 5 seconds
- P99 = 8000ms → Only 1% take longer than 8 seconds

**Use cases:**
- SLA monitoring (e.g., "95% of workflows must complete in <5s")
- Performance troubleshooting
- Identifying slow workflows

---

### 5. **Activity Execution Time by Type**
**Query:** `histogram_quantile(0.95, sum(rate(temporal_activity_execution_latency_milliseconds_bucket[5m])) by (le, activity_type))`

**What it shows:** Execution time for individual activities within workflows, broken down by activity type.

**How to interpret:**
- Shows which specific activities are slow
- Each line represents a different activity (fetchPost, fetchUser, etc.)
- Helps identify performance bottlenecks within workflows

**Use cases:**
- Find which activities need optimization
- Compare performance across different activity types
- Debug slow workflows

---

### 6. **Worker Task Slots**
**Query:** `temporal_worker_task_slots_used`

**What it shows:** Current number of task slots being used by workers.

**How to interpret:**
- Workers have a limited number of concurrent task slots
- Default: 100 slots for workflow tasks, 100 for activity tasks
- Shows current utilization in real-time

**Example:**
- 15/100 slots used = Worker has capacity for 85 more concurrent tasks
- 95/100 slots used = Worker is near capacity

**Use cases:**
- Capacity monitoring
- Decide when to scale workers
- Detect worker saturation

---

### 7. **Worker Capacity Utilization**
**Query:** `(temporal_worker_task_slots_used / temporal_worker_task_slots_available) * 100`

**What it shows:** Percentage of worker capacity being used.

**How to interpret:**
- 0-50%: Low utilization
- 50-80%: Normal utilization
- 80-95%: High utilization, consider scaling
- >95%: Worker is saturated, tasks may queue

**Use cases:**
- Auto-scaling triggers
- Capacity planning
- Performance optimization

---

### 8. **Sticky Cache Hit/Miss Rate**
**Query:** `rate(temporal_sticky_cache_hit_total[5m])`

**What it shows:** Rate of workflow task cache hits (sticky execution).

**Background:**
- Temporal caches workflow state on workers
- Cache hits = workflow continues on same worker (fast)
- Cache misses = workflow state must be replayed (slower)

**How to interpret:**
- Higher hit rate = better performance
- Goal: >90% cache hit rate
- Low hit rate indicates:
  - Workers restarting frequently
  - High workflow count relative to worker capacity
  - Need more workers

---

### 9. **Request Issues**
**Query:** `rate(temporal_request_failure_total[5m])`

**What it shows:** Rate of failed requests to Temporal server.

**How to interpret:**
- Should normally be near zero
- Spikes indicate:
  - Network issues
  - Temporal server problems
  - Configuration issues
  - Rate limiting

**Alert on:** Any sustained non-zero value

---

### 10. **Node.js Memory Usage**
**Query:** `process_resident_memory_bytes`

**Issue: No Data**

**Why:** This metric comes from Node.js process instrumentation, not Temporal SDK.

**Requirements:**
- Need to instrument your Node.js application
- Add OpenTelemetry Node.js auto-instrumentation
- Export process metrics to Prometheus

---

### 11. **Node.js CPU Usage**
**Query:** `rate(process_cpu_seconds_total[5m])`

**Issue: No Data**

**Why:** Same as memory - needs Node.js process instrumentation.

**Requirements:**
- Add process metrics collection
- Export to Prometheus via OpenTelemetry

---

## How to Use the Dashboard

### Real-Time Monitoring
1. **Set refresh:** 5s or 10s for live monitoring
2. **Time range:** Last 15-30 minutes for recent activity
3. **Watch for:**
   - Sudden drops in execution rate
   - Spikes in latency (P95/P99)
   - Worker capacity > 80%
   - Any request failures

### Performance Analysis
1. **Compare P50 vs P95/P99:** Large gaps indicate inconsistent performance
2. **Activity times:** Identify slow activities for optimization
3. **Cache hit rate:** Low rate = consider more workers
4. **Success rate:** Should be >99% for healthy system

### Capacity Planning
1. **Worker utilization:** >70% sustained = add more workers
2. **Execution rate trends:** Growing rate = plan for scaling
3. **Total workflows:** Track daily/weekly growth

### Troubleshooting
1. **High latency + High worker utilization:** Need more workers
2. **High latency + Low worker utilization:** Slow activities/external APIs
3. **Request failures:** Check Temporal server health
4. **Low cache hit rate:** Workers restarting or insufficient capacity

---

## Metrics Sources

All metrics come from the **Temporal TypeScript SDK** via OpenTelemetry:

- **Workflow metrics:** Captured by Worker SDK
- **Activity metrics:** Captured during activity execution  
- **Worker metrics:** Captured by Worker runtime
- **Request metrics:** Client SDK to Temporal server communication

Data flow:
```
Temporal SDK → OpenTelemetry → OTLP Collector → Prometheus → Grafana
```


