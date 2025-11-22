import { OpenTelemetryWorkflowClientInterceptor } from '@temporalio/interceptors-opentelemetry/lib/client';
import { 
  OpenTelemetryActivityInboundInterceptor,
  OpenTelemetryActivityOutboundInterceptor 
} from '@temporalio/interceptors-opentelemetry/lib/worker';

// Export interceptors for use in client and worker
export { OpenTelemetryWorkflowClientInterceptor };
export { 
  OpenTelemetryActivityInboundInterceptor,
  OpenTelemetryActivityOutboundInterceptor 
};

