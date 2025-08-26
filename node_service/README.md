# Node.js Counter App with AWS CloudWatch Integration

A Node.js application built with Express.js that provides a hello world endpoint and a counter endpoint with AWS CloudWatch metrics integration. Compatible with Next.js deployment patterns and follows Node.js best practices.

## Features

- 🚀 **Hello World Endpoint**: Simple greeting endpoint with optional name parameter
- 🔢 **Counter Endpoint**: Full CRUD operations for a counter with AWS metrics
- 📊 **AWS CloudWatch Integration**: Automatic metrics sending to CloudWatch
- 🛡️ **Security**: Helmet.js for security headers
- 📝 **Logging**: Custom request/response logging middleware
- ⚡ **Performance**: Compression and CORS enabled
- 🔧 **Environment Configuration**: Flexible environment-based configuration
- 📁 **Best Practices**: Clean folder structure and error handling

## Prerequisites

- Node.js 22.x or higher
- pnpm 8.x or higher (recommended package manager)
- AWS Account (for CloudWatch metrics)
- AWS CLI configured or AWS credentials

## Installation

1. Clone the repository:
```bash
git clone <repository-url>
cd node-kube
```

2. Install pnpm (if not already installed):
```bash
npm install -g pnpm
```

3. Install dependencies:
```bash
pnpm install
```

3. Set up environment variables:

For **local development**:
```bash
cp .env.local .env
```

For **production deployment**:
```bash
cp .env.prod .env
```

4. Configure your `.env` file with your AWS credentials:

**Local Development** (recommended to use AWS Profile):
```env
# Server Configuration
PORT=3000
NODE_ENV=development

# AWS Configuration
AWS_REGION=us-east-1
AWS_PROFILE=default  # Recommended for local dev

# CloudWatch Configuration
CLOUDWATCH_ENABLED=false  # Disable for local testing
CLOUDWATCH_NAMESPACE=NodeKube/Counter/Dev
```

**Production**:
```env
# Server Configuration
PORT=3000
NODE_ENV=production

# AWS Configuration
AWS_REGION=us-east-1
AWS_ACCESS_KEY_ID=your_production_access_key_here
AWS_SECRET_ACCESS_KEY=your_production_secret_key_here

# CloudWatch Configuration
CLOUDWATCH_ENABLED=true
CLOUDWATCH_NAMESPACE=NodeKube/Counter/Prod
```

## Usage

### Development Mode
```bash
pnpm run dev
```

### Production Mode
```bash
pnpm start
```

The server will start on `http://localhost:3000` (or your configured PORT).

## API Endpoints

### Health Check
- **GET** `/health` - Application health status

### Hello World
- **GET** `/api/hello` - Returns "Hello, World!"
- **GET** `/api/hello/:name` - Returns personalized greeting

### Counter Operations
- **GET** `/api/counter` - Get current counter value
- **POST** `/api/counter` - Increment counter (body: `{"increment": 1}`)
- **PUT** `/api/counter` - Set counter to specific value (body: `{"value": 10}`)
- **DELETE** `/api/counter` - Reset counter to 0

## API Examples

### Hello World
```bash
# Basic hello
curl http://localhost:3000/api/hello

# Personalized hello
curl http://localhost:3000/api/hello/John
```

### Counter Operations
```bash
# Get counter value
curl http://localhost:3000/api/counter

# Increment counter by 1
curl -X POST http://localhost:3000/api/counter \
  -H "Content-Type: application/json" \
  -d '{"increment": 1}'

# Set counter to specific value
curl -X PUT http://localhost:3000/api/counter \
  -H "Content-Type: application/json" \
  -d '{"value": 42}'

# Reset counter
curl -X DELETE http://localhost:3000/api/counter
```

## AWS CloudWatch Metrics

The application automatically sends the following metrics to CloudWatch:

- `CounterRead` - Number of counter read operations
- `CounterIncrement` - Counter increment values
- `CounterValue` - Current counter value
- `CounterSet` - Number of counter set operations
- `CounterReset` - Number of counter reset operations
- `CounterChange` - Counter value changes

### Metrics Dimensions
- `Environment` - Current environment (development/production)
- `Service` - Application name
- `Version` - Application version

## Project Structure

```
node-kube/
├── src/
│   ├── middleware/
│   │   ├── errorHandler.js    # Global error handling
│   │   └── logger.js          # Request/response logging
│   ├── routes/
│   │   ├── hello.js           # Hello world endpoints
│   │   └── counter.js         # Counter endpoints
│   ├── services/
│   │   └── cloudwatch.js      # AWS CloudWatch service
│   └── server.js              # Main application entry point
├── .env.example               # Environment variables template
├── package.json               # Dependencies and scripts
└── README.md                  # This file
```

## Environment Variables

| Variable | Description | Default |
|----------|-------------|---------|
| `PORT` | Server port | `3000` |
| `NODE_ENV` | Environment mode | `development` |
| `AWS_REGION` | AWS region | `us-east-1` |
| `AWS_ACCESS_KEY_ID` | AWS access key | - |
| `AWS_SECRET_ACCESS_KEY` | AWS secret key | - |
| `AWS_PROFILE` | AWS profile (alternative to keys) | - |
| `CLOUDWATCH_ENABLED` | Enable CloudWatch metrics | `true` |
| `CLOUDWATCH_NAMESPACE` | CloudWatch namespace | `NodeKube/Counter` |

## Next.js Compatibility

This application is designed to be compatible with Next.js deployment patterns:

- Uses ES modules (`"type": "module"`)
- Environment variable configuration
- Structured folder organization
- Express.js server that can be integrated with Next.js API routes
- CloudWatch metrics compatible with serverless deployments

## Scripts

- `pnpm start` - Start production server
- `pnpm run dev` - Start development server with auto-reload
- `pnpm test` - Run tests
- `pnpm run lint` - Run ESLint
- `pnpm run format` - Format code with Prettier
- `pnpm run clean` - Remove node_modules and pnpm-lock.yaml
- `pnpm run reinstall` - Clean and reinstall dependencies

## Error Handling

The application includes comprehensive error handling:

- Global error handler middleware
- Validation error responses
- AWS service error handling
- Request logging and monitoring

## Security Features

- Helmet.js for security headers
- CORS configuration
- Input validation
- Error message sanitization in production

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests if applicable
5. Submit a pull request

## License

MIT License - see LICENSE file for details
