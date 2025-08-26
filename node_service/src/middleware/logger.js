export const logger = (req, res, next) => {
  const start = Date.now();
  
  // Log request details
  console.log(`📥 ${req.method} ${req.url} - ${req.ip} - ${new Date().toISOString()}`);
  
  // Override res.end to capture response details
  const originalEnd = res.end;
  res.end = function(chunk, encoding) {
    const duration = Date.now() - start;
    const statusCode = res.statusCode;
    
    // Determine log level based on status code
    const logLevel = statusCode >= 400 ? '❌' : statusCode >= 300 ? '⚠️' : '✅';
    
    console.log(
      `📤 ${logLevel} ${req.method} ${req.url} - ${statusCode} - ${duration}ms - ${req.ip}`
    );
    
    // Call original end method
    originalEnd.call(this, chunk, encoding);
  };
  
  next();
};
