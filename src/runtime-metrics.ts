// Configure Temporal Runtime metrics to export via OpenTelemetry
// This must be called BEFORE creating any Temporal clients or workers
import { Runtime } from '@temporalio/worker';

const otlpEndpoint = process.env.OTEL_EXPORTER_OTLP_ENDPOINT || 'http://localhost:4318';

// Configure Temporal Runtime to export metrics via OpenTelemetry Collector
// This configures the native Core SDK to send metrics to the OTEL collector
Runtime.install({
  telemetryOptions: {
    metrics: {
      otel: {
        url: otlpEndpoint,
        http: true, // Use OTLP/HTTP instead of OTLP/gRPC
        metricsExportInterval: '10s', // Export every 10 seconds
      },
      metricPrefix: 'temporal_', // Prefix for all metrics
      attachServiceName: true, // Add service_name to all metrics
    },
  },
});

console.log(`Temporal runtime metrics configured to export to: ${otlpEndpoint}`);

