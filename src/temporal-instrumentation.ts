import { context, trace, SpanStatusCode } from '@opentelemetry/api';
import { SemanticAttributes } from '@opentelemetry/semantic-conventions';

const tracer = trace.getTracer('temporal-instrumentation');

export function instrumentTemporalWorkflow(workflowName: string, workflowId: string) {
  return tracer.startSpan(`temporal.workflow.${workflowName}`, {
    attributes: {
      'temporal.workflow.name': workflowName,
      'temporal.workflow.id': workflowId,
      'temporal.workflow.type': 'workflow',
    },
  });
}

export function instrumentTemporalActivity(activityName: string, workflowId?: string) {
  const span = tracer.startSpan(`temporal.activity.${activityName}`, {
    attributes: {
      'temporal.activity.name': activityName,
      'temporal.activity.type': 'activity',
      ...(workflowId && { 'temporal.workflow.id': workflowId }),
    },
  });

  return {
    span,
    end: (status: 'success' | 'error' = 'success', error?: Error) => {
      if (status === 'error' && error) {
        span.recordException(error);
        span.setStatus({
          code: SpanStatusCode.ERROR,
          message: error.message,
        });
      } else {
        span.setStatus({ code: SpanStatusCode.OK });
      }
      span.end();
    },
  };
}

export function instrumentTemporalClient(operation: string, workflowId?: string) {
  const span = tracer.startSpan(`temporal.client.${operation}`, {
    attributes: {
      'temporal.client.operation': operation,
      'temporal.client.type': 'client',
      ...(workflowId && { 'temporal.workflow.id': workflowId }),
    },
  });

  return {
    span,
    end: (status: 'success' | 'error' = 'success', error?: Error) => {
      if (status === 'error' && error) {
        span.recordException(error);
        span.setStatus({
          code: SpanStatusCode.ERROR,
          message: error.message,
        });
      } else {
        span.setStatus({ code: SpanStatusCode.OK });
      }
      span.end();
    },
  };
}

