import express from 'express';

const router = express.Router();

// Hello World endpoint
router.get('/hello', (req, res) => {
  try {
    const response = {
      message: 'Hello, World!',
    };

    res.status(200).json(response);
  } catch (error) {
    res.status(500).json({
      error: 'Internal Server Error',
      message: 'Failed to process hello request',
    });
  }
});

export { router as helloRoutes };
