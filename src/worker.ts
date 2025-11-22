// Initialize OpenTelemetry instrumentation first
import './instrumentation';
// Configure Temporal Runtime metrics - MUST be before any Temporal imports
import './runtime-metrics';

import { NativeConnection, Worker } from '@temporalio/worker';
import * as activities from './activities';
import {
  OpenTelemetryActivityInboundInterceptor,
  OpenTelemetryActivityOutboundInterceptor
} from './temporal-otel-setup';

async function run() {
  const connection = await NativeConnection.connect({
    address: process.env.TEMPORAL_ADDRESS || 'localhost:7233',
  });

  const worker = await Worker.create({
    connection,
    namespace: 'default',
    taskQueue: 'json-placeholder-queue',
    workflowsPath: require.resolve('./workflows'),
    activities,
    interceptors: {
      activity: [
        (ctx) => ({
          inbound: new OpenTelemetryActivityInboundInterceptor(ctx),
          outbound: new OpenTelemetryActivityOutboundInterceptor(ctx),
        }),
      ],
      workflowModules: [
        require.resolve('@temporalio/interceptors-opentelemetry/lib/workflow'),
      ],
    },
  });

  console.log('Worker started, listening for tasks...');
  await worker.run();
}

run().catch((err) => {
  console.error(err);
  process.exit(1);
});

