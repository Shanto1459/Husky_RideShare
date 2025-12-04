// Database configuration for Husky Ride Share - Oracle
const oracledb = require('oracledb');

// ============================================
// CONFIGURE YOUR ORACLE DATABASE HERE
// ============================================
// 
// Option 1: Use Environment Variables (Recommended)
//   Set these in your terminal:
//   export ORACLE_USER="your_username"
//   export ORACLE_PASSWORD="your_password"
//   export ORACLE_CONNECTION_STRING="your_connection_string"
//
// Option 2: Edit the values below directly
// ============================================

const dbConfig = {
  // For Oracle Cloud Free Tier or Local Oracle:
  user: process.env.ORACLE_USER || 'your_username',
  password: process.env.ORACLE_PASSWORD || 'your_password',
  connectString: process.env.ORACLE_CONNECTION_STRING || 'localhost:1521/XEPDB1',
  
  // For Oracle Cloud Autonomous Database, use format like:
  // connectString: '(description= (retry_count=20)(retry_delay=3)(address=(protocol=tcps)(port=1522)(host=your_host.adb.region.oraclecloud.com))(connect_data=(service_name=your_service_name.adb.oraclecloud.com))(security=(ssl_server_dn_match=yes)))'
  
  // For Local Oracle XE:
  // connectString: 'localhost:1521/XEPDB1'
};

// Set Oracle client options
oracledb.outFormat = oracledb.OUT_FORMAT_OBJECT;
oracledb.autoCommit = false; // We'll handle commits manually for transactions

// Get a connection
async function getConnection() {
  try {
    // Check if credentials are still default
    if (dbConfig.user === 'your_username' || dbConfig.password === 'your_password') {
      throw new Error(
        'Oracle database not configured!\n\n' +
        'Please edit backend/dbConfig.js and set:\n' +
        '  - user: your Oracle username\n' +
        '  - password: your Oracle password\n' +
        '  - connectString: your Oracle connection string\n\n' +
        'See SETUP_ORACLE_LIVESQL.md for help setting up Oracle LiveSQL or Oracle Cloud.'
      );
    }
    
    const connection = await oracledb.getConnection(dbConfig);
    return connection;
  } catch (err) {
    console.error('Database connection error:', err);
    throw err;
  }
}

// Execute a query and return results
async function executeQuery(query, binds = {}) {
  let connection;
  try {
    connection = await getConnection();
    
    // Convert object binds to array if needed, or use as-is
    let bindParams = binds;
    if (typeof binds === 'object' && !Array.isArray(binds) && Object.keys(binds).length > 0) {
      // Keep as object for named binds
      bindParams = binds;
    }
    
    const result = await connection.execute(query, bindParams, {
      outFormat: oracledb.OUT_FORMAT_OBJECT
    });
    return result.rows;
  } catch (err) {
    console.error('Query execution error:', err);
    console.error('Query:', query);
    console.error('Binds:', binds);
    // Return a more user-friendly error
    const errorMessage = err.message || 'Unknown database error';
    
    // Provide helpful error messages
    if (errorMessage.includes('your_username') || errorMessage.includes('not configured')) {
      throw new Error(
        'Oracle database not configured!\n\n' +
        'Please edit backend/dbConfig.js and configure your Oracle connection.\n' +
        'See SETUP_ORACLE_LIVESQL.md for setup instructions.'
      );
    } else if (errorMessage.includes('ECONNREFUSED') || errorMessage.includes('NJS-503')) {
      throw new Error(
        'Cannot connect to Oracle database!\n\n' +
        'Possible issues:\n' +
        '1. Oracle database is not running\n' +
        '2. Connection string is incorrect\n' +
        '3. Firewall blocking port 1521\n\n' +
        'Solutions:\n' +
        '- Use Oracle Cloud Free Tier (free, no local install needed)\n' +
        '- Or install Oracle Database locally\n' +
        '- See SETUP_ORACLE_LIVESQL.md for help'
      );
    }
    
    throw new Error(`Database Error: ${errorMessage}`);
  } finally {
    if (connection) {
      try {
        await connection.close();
      } catch (err) {
        console.error('Error closing connection:', err);
      }
    }
  }
}

// Get a connection for transactions (don't auto-close)
async function getTransactionConnection() {
  return await getConnection();
}

module.exports = {
  getConnection,
  executeQuery,
  getTransactionConnection,
  dbConfig
};
