# Temporal Metrics Integration Guide

## What Was Fixed

Based on the [official Temporal documentation](https://docs.temporal.io/references/sdk-metrics), I've integrated Temporal's built-in OpenTelemetry support:

1. **Added `@temporalio/interceptors-opentelemetry`** - Official Temporal OpenTelemetry interceptors
2. **Configured Client Interceptors** - Added `OpenTelemetryWorkflowClientInterceptor` to the Temporal client
3. **Configured Worker Interceptors** - Added workflow and activity interceptors to the worker
4. **Removed Custom Instrumentation** - Using Temporal's official interceptors instead

## Temporal Metrics Available

According to the [SDK Metrics Reference](https://docs.temporal.io/references/sdk-metrics), Temporal exports metrics with the `temporal_` prefix:

### Workflow Metrics
- `temporal_workflow_completed` - Counter
- `temporal_workflow_failed` - Counter  
- `temporal_workflow_endtoend_latency` - Histogram (milliseconds for Core SDKs)
- `temporal_workflow_task_execution_latency` - Histogram
- `temporal_workflow_task_schedule_to_start_latency` - Histogram

### Activity Metrics
- `temporal_activity_execution_failed` - Counter
- `temporal_activity_execution_latency` - Histogram (milliseconds for Core SDKs)
- `temporal_activity_schedule_to_start_latency` - Histogram

### Client Metrics
- `temporal_request` - Counter
- `temporal_request_latency` - Histogram
- `temporal_request_failure` - Counter

## How to View Metrics

### In Prometheus
1. Go to http://localhost:9090
2. Query: `{__name__=~"temporal_.*"}` to see all Temporal metrics
3. Query: `rate(temporal_workflow_completed[5m])` to see workflow completion rate

### In Grafana
The dashboard has been updated to show:
- HTTP request metrics (from Express/OpenTelemetry)
- Temporal workflow metrics (when available)
- Temporal activity metrics (when available)

## Next Steps

1. **Restart your application** to apply the new interceptors:
   ```bash
   # Stop current processes, then:
   npm run dev:worker  # Terminal 1
   npm run dev         # Terminal 2
   ```

2. **Generate traffic**:
   ```powershell
   .\test-metrics.ps1
   ```

3. **Check metrics in Prometheus**:
   - Go to http://localhost:9090
   - Query: `{__name__=~"temporal_.*"}`

4. **Update Grafana dashboard queries** if needed:
   - The dashboard currently shows HTTP metrics
   - Add Temporal-specific panels using the metric names above

## Important Notes

- Temporal metrics are exported via the OpenTelemetry SDK
- Metrics are prefixed with `temporal_`
- Histogram metrics use milliseconds (for TypeScript SDK)
- Metrics include tags like `namespace`, `task_queue`, `workflow_type`, `activity_type`

## References

- [Temporal Observability Documentation](https://docs.temporal.io/evaluate/development-production-features/observability)
- [SDK Metrics Reference](https://docs.temporal.io/references/sdk-metrics)
- [TypeScript Interceptors Sample](https://github.com/temporalio/samples-typescript/tree/main/interceptors-opentelemetry)

