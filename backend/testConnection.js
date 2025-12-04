// Test Oracle database connection
const { getConnection, dbConfig } = require('./dbConfig');

async function testConnection() {
  console.log('Testing Oracle database connection...');
  console.log('Configuration:', {
    user: dbConfig.user,
    connectString: dbConfig.connectString,
    password: dbConfig.password ? '***' : 'NOT SET'
  });
  
  try {
    const connection = await getConnection();
    console.log('✅ Connection successful!');
    
    // Test a simple query
    const result = await connection.execute('SELECT 1 FROM DUAL');
    console.log('✅ Query test successful:', result.rows);
    
    // Check if tables exist
    const tablesResult = await connection.execute(`
      SELECT table_name 
      FROM user_tables 
      WHERE table_name IN ('USERS', 'RIDEOFFERS', 'RIDEREQUESTS', 'MATCHES', 'RATINGS', 'VEHICLES')
      ORDER BY table_name
    `);
    
    console.log('\n📊 Found tables:');
    if (tablesResult.rows.length === 0) {
      console.log('⚠️  No tables found! Make sure you\'ve run Group8_PhaseII.sql');
    } else {
      tablesResult.rows.forEach(row => {
        console.log(`   - ${row.TABLE_NAME}`);
      });
    }
    
    await connection.close();
    console.log('\n✅ Connection test completed successfully!');
    process.exit(0);
  } catch (error) {
    console.error('\n❌ Connection failed!');
    console.error('Error:', error.message);
    console.error('\nTroubleshooting:');
    console.error('1. Check that Oracle credentials are set in backend/dbConfig.js');
    console.error('2. Verify Oracle database is running');
    console.error('3. Check connection string format');
    console.error('4. For Oracle Instant Client issues, see ORACLE_SETUP.md');
    process.exit(1);
  }
}

testConnection();

