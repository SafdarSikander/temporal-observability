// Initialize OpenTelemetry instrumentation first
import './instrumentation';

import { NativeConnection, Worker } from '@temporalio/worker';
import * as activities from './activities';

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
  });

  console.log('Worker started, listening for tasks...');
  await worker.run();
}

run().catch((err) => {
  console.error(err);
  process.exit(1);
});

