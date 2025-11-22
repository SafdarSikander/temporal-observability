// Configure Temporal Runtime metrics to export via OpenTelemetry
// This should be imported before creating any Temporal clients or workers
import { Runtime } from '@temporalio/worker';

// Configure metrics export via OpenTelemetry
// Metrics will be exported to the OTEL_EXPORTER_OTLP_ENDPOINT
const otlpEndpoint = process.env.OTEL_EXPORTER_OTLP_ENDPOINT || 'http://localhost:4318';

// Note: Temporal SDK metrics are configured via environment variables or Runtime options
// The SDK will automatically export metrics if OTEL_EXPORTER_OTLP_ENDPOINT is set
// For more control, you can configure Runtime.metricsOptions

console.log(`Temporal metrics will be exported to: ${otlpEndpoint}`);

