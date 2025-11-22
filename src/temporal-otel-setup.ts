import { OpenTelemetryWorkflowClientInterceptor } from '@temporalio/interceptors-opentelemetry';
import { 
  OpenTelemetryActivityInboundInterceptor,
  OpenTelemetryActivityOutboundInterceptor 
} from '@temporalio/interceptors-opentelemetry';
import {
  OpenTelemetryInboundInterceptor,
  OpenTelemetryOutboundInterceptor,
  OpenTelemetryInternalsInterceptor
} from '@temporalio/interceptors-opentelemetry';

// Export interceptors for use in client and worker
export const otelClientInterceptor = new OpenTelemetryWorkflowClientInterceptor();

// Activity interceptors are created per-activity context, so we export the classes
export { 
  OpenTelemetryActivityInboundInterceptor,
  OpenTelemetryActivityOutboundInterceptor 
};

// Workflow interceptors
export {
  OpenTelemetryInboundInterceptor,
  OpenTelemetryOutboundInterceptor,
  OpenTelemetryInternalsInterceptor
};

