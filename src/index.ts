// Initialize OpenTelemetry instrumentation first
import './instrumentation';

import express, { Request, Response } from 'express';
import { Connection, Client } from '@temporalio/client';
import { nanoid } from 'nanoid';
import { jsonPlaceholderWorkflow } from './workflows';
import { instrumentTemporalClient } from './temporal-instrumentation';

const app = express();
const PORT = process.env.PORT || 3000;

app.use(express.json());

let temporalClient: Client | null = null;

async function initializeTemporalClient() {
  const connection = await Connection.connect({
    address: process.env.TEMPORAL_ADDRESS || 'localhost:7233',
  });

  temporalClient = new Client({
    connection,
    namespace: 'default',
  });

  console.log('Connected to Temporal server');
}

app.get('/health', (req: Request, res: Response) => {
  res.json({ status: 'ok', service: 'temporal-observability' });
});

app.post('/api/workflow', async (req: Request, res: Response) => {
  const { span, end } = instrumentTemporalClient('startWorkflow');
  try {
    if (!temporalClient) {
      end('error', new Error('Temporal client not initialized'));
      return res.status(503).json({ error: 'Temporal client not initialized' });
    }

    const { postId = 1, albumId = 1 } = req.body;

    const workflowId = `json-placeholder-${nanoid()}`;
    span.setAttribute('temporal.workflow.id', workflowId);
    span.setAttribute('temporal.workflow.name', 'jsonPlaceholderWorkflow');

    const handle = await temporalClient.workflow.start(jsonPlaceholderWorkflow, {
      taskQueue: 'json-placeholder-queue',
      workflowId,
      args: [postId, albumId],
    });

    console.log(`Started workflow with ID: ${handle.workflowId}`);

    const result = await handle.result();

    end('success');
    res.json({
      workflowId: handle.workflowId,
      result,
    });
  } catch (error: any) {
    console.error('Error starting workflow:', error);
    end('error', error);
    res.status(500).json({
      error: 'Failed to start workflow',
      message: error.message,
    });
  }
});

app.get('/api/workflow/:workflowId', async (req: Request, res: Response) => {
  const { workflowId } = req.params;
  const { span, end } = instrumentTemporalClient('getWorkflowResult', workflowId);
  try {
    if (!temporalClient) {
      end('error', new Error('Temporal client not initialized'));
      return res.status(503).json({ error: 'Temporal client not initialized' });
    }

    const handle = temporalClient.workflow.getHandle(workflowId);

    const result = await handle.result();

    end('success');
    res.json({
      workflowId,
      result,
    });
  } catch (error: any) {
    console.error('Error fetching workflow result:', error);
    end('error', error);
    res.status(500).json({
      error: 'Failed to fetch workflow result',
      message: error.message,
    });
  }
});

async function startServer() {
  await initializeTemporalClient();

  app.listen(PORT, () => {
    console.log(`Express server running on http://localhost:${PORT}`);
    console.log(`Health check: http://localhost:${PORT}/health`);
    console.log(`Workflow endpoint: POST http://localhost:${PORT}/api/workflow`);
  });
}

startServer().catch((error) => {
  console.error('Failed to start server:', error);
  process.exit(1);
});

