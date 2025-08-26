import express from 'express';
import { CloudWatchService } from '../services/cloudwatch.js';

const router = express.Router();

// In-memory counter (in production, use Redis or database)
let counter = 0;

// Initialize CloudWatch service
const cloudWatch = new CloudWatchService();

// GET counter - retrieve current counter value
router.get('/counter', async (req, res) => {
  try {
    // Send metric to CloudWatch
    await cloudWatch.sendMetric('CounterRead', 1, 'Count');

    const response = {
      counter: counter,
      operation: 'read'
    };

    res.status(200).json(response);
  } catch (error) {
    console.error('Error reading counter:', error);
    res.status(500).json({
      error: 'Internal Server Error',
      message: 'Failed to read counter',
    });
  }
});

// POST counter - increment counter
router.post('/counter', async (req, res) => {
  try {
    const { increment = 1 } = req.body;
    
    // Validate increment value
    if (typeof increment !== 'number' || increment < 0) {
      return res.status(400).json({
        error: 'Bad Request',
        message: 'Increment must be a positive number',
      });
    }

    // Increment counter
    counter += increment;

    // Send metrics to CloudWatch
    await Promise.all([
      cloudWatch.sendMetric('CounterIncrement', increment, 'Count'),
      cloudWatch.sendMetric('CounterValue', counter, 'Count')
    ]);

    const response = {
      counter: counter,
      increment: increment,
      operation: 'increment'
    };

    res.status(200).json(response);
  } catch (error) {
    console.error('Error incrementing counter:', error);
    res.status(500).json({
      error: 'Internal Server Error',
      message: 'Failed to increment counter',
    });
  }
});


export { router as counterRoutes };
