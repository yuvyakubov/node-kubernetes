import { CloudWatchClient, PutMetricDataCommand } from '@aws-sdk/client-cloudwatch';

export class CloudWatchService {
  constructor() {
    // Configure AWS SDK v3 CloudWatch client
    this.cloudWatch = new CloudWatchClient({
      region: process.env.AWS_REGION || 'us-east-1',
      ...(process.env.AWS_ACCESS_KEY_ID && process.env.AWS_SECRET_ACCESS_KEY && {
        credentials: {
          accessKeyId: process.env.AWS_ACCESS_KEY_ID,
          secretAccessKey: process.env.AWS_SECRET_ACCESS_KEY
        }
      }),
      // For local development, AWS SDK v3 will automatically use AWS profile if no credentials provided
    });

    this.namespace = process.env.CLOUDWATCH_NAMESPACE || 'NodeKube/Counter';
    this.enabled = process.env.CLOUDWATCH_ENABLED !== 'false';
  }

  /**
   * Send a metric to CloudWatch
   * @param {string} metricName - Name of the metric
   * @param {number} value - Value of the metric
   * @param {string} unit - Unit of the metric (Count, Seconds, Bytes, etc.)
   * @param {Object} dimensions - Additional dimensions for the metric
   */
  async sendMetric(metricName, value, unit = 'Count', dimensions = {}) {
    if (!this.enabled) {
      console.log(`CloudWatch disabled - would send metric: ${metricName}=${value} ${unit}`);
      return;
    }

    try {
      // Default dimensions
      const defaultDimensions = {
        Environment: process.env.NODE_ENV || 'development',
        Service: 'node-kube-app',
        Version: process.env.npm_package_version || '1.0.0'
      };

      // Merge dimensions
      const allDimensions = { ...defaultDimensions, ...dimensions };

      // Convert dimensions to CloudWatch format
      const dimensionsArray = Object.entries(allDimensions).map(([name, value]) => ({
        Name: name,
        Value: String(value)
      }));

      const command = new PutMetricDataCommand({
        Namespace: this.namespace,
        MetricData: [
          {
            MetricName: metricName,
            Value: value,
            Unit: unit,
            Timestamp: new Date(),
            Dimensions: dimensionsArray
          }
        ]
      });

      const result = await this.cloudWatch.send(command);
      console.log(`✅ Metric sent to CloudWatch: ${metricName}=${value} ${unit}`);
      return result;
    } catch (error) {
      console.error(`❌ Failed to send metric to CloudWatch: ${metricName}`, error.message);
      // Don't throw error to avoid breaking the main application flow
      return null;
    }
  }

  /**
   * Send multiple metrics in a batch
   * @param {Array} metrics - Array of metric objects
   */
  async sendMetrics(metrics) {
    if (!this.enabled) {
      console.log(`CloudWatch disabled - would send ${metrics.length} metrics`);
      return;
    }

    try {
      const defaultDimensions = {
        Environment: process.env.NODE_ENV || 'development',
        Service: 'node-kube-app',
        Version: process.env.npm_package_version || '1.0.0'
      };

      const metricData = metrics.map(metric => {
        const allDimensions = { ...defaultDimensions, ...metric.dimensions };
        const dimensionsArray = Object.entries(allDimensions).map(([name, value]) => ({
          Name: name,
          Value: String(value)
        }));

        return {
          MetricName: metric.name,
          Value: metric.value,
          Unit: metric.unit || 'Count',
          Timestamp: new Date(),
          Dimensions: dimensionsArray
        };
      });

      const command = new PutMetricDataCommand({
        Namespace: this.namespace,
        MetricData: metricData
      });

      const result = await this.cloudWatch.send(command);
      console.log(`✅ Batch metrics sent to CloudWatch: ${metrics.length} metrics`);
      return result;
    } catch (error) {
      console.error(`❌ Failed to send batch metrics to CloudWatch`, error.message);
      return null;
    }
  }

  /**
   * Send custom metric with additional context
   * @param {string} metricName - Name of the metric
   * @param {number} value - Value of the metric
   * @param {Object} options - Additional options
   */
  async sendCustomMetric(metricName, value, options = {}) {
    const {
      unit = 'Count',
      dimensions = {},
      timestamp = new Date()
    } = options;

    return this.sendMetric(metricName, value, unit, dimensions);
  }

  /**
   * Check if CloudWatch is properly configured
   */
  isConfigured() {
    return !!(
      process.env.AWS_ACCESS_KEY_ID && 
      process.env.AWS_SECRET_ACCESS_KEY
    ) || !!process.env.AWS_PROFILE;
  }

  /**
   * Get configuration status
   */
  getStatus() {
    return {
      enabled: this.enabled,
      configured: this.isConfigured(),
      namespace: this.namespace,
      region: this.cloudWatch.config.region
    };
  }
}
