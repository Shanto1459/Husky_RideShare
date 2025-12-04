# Oracle Database Setup Instructions

## Overview
The application has been updated to work with Oracle database using your existing `Group8_PhaseII.sql` file.

## Prerequisites

1. **Oracle Database** - You need either:
   - Oracle Database installed locally
   - Oracle LiveSQL account (free cloud Oracle)
   - Oracle Cloud Free Tier account

2. **Oracle Instant Client** - Required for Node.js to connect to Oracle
   - Download from: https://www.oracle.com/database/technologies/instant-client/downloads.html
   - Extract to a directory (e.g., `/opt/oracle/instantclient_21_1`)

3. **Set Environment Variables** (for Oracle Instant Client):
   ```bash
   export OCI_LIB_DIR=/opt/oracle/instantclient_21_1
   export OCI_INC_DIR=/opt/oracle/instantclient_21_1/sdk/include
   ```

## Installation

1. **Install Node.js dependencies:**
   ```bash
   npm install
   ```
   This will install `oracledb` package.

2. **Configure Database Connection:**
   
   Edit `backend/dbConfig.js` and update:
   ```javascript
   const dbConfig = {
     user: 'your_username',
     password: 'your_password',
     connectString: 'your_connection_string'
   };
   ```

   **For Oracle LiveSQL:**
   - User: Your LiveSQL username
   - Password: Your LiveSQL password  
   - ConnectString: Usually something like `(DESCRIPTION=(ADDRESS=(PROTOCOL=TCP)(HOST=your_host)(PORT=1521))(CONNECT_DATA=(SERVICE_NAME=your_service)))`

   **For Local Oracle:**
   - User: Your Oracle username (e.g., `system`, `hr`, etc.)
   - Password: Your Oracle password
   - ConnectString: `localhost:1521/XEPDB1` (for XE) or your TNS name

   **For Oracle Cloud:**
   - Use the connection string provided in your Oracle Cloud console

3. **Load Your Phase II Schema:**
   
   Run your `Group8_PhaseII.sql` file in your Oracle database:
   - Using SQL*Plus: `sqlplus username/password@connect_string @Group8_PhaseII.sql`
   - Using SQL Developer: Open and run the file
   - Using Oracle LiveSQL: Copy and paste the SQL into the web interface

## Running the Application

1. **Start the server:**
   ```bash
   npm start
   ```

2. **Access the application:**
   - Open http://localhost:3000

## Important Notes

- The original `Group8_PhaseII.sql` file is kept unchanged
- All controllers have been updated to use Oracle SQL syntax:
  - Uses `:bindVariable` instead of `?`
  - Uses `TO_CHAR()` for date formatting
  - Uses `TRUNC()` for date comparisons
  - Uses `ROWNUM` instead of `LIMIT`
  - Uses `MERGE` for upsert operations
  - Column names are uppercase (Oracle default)

## Troubleshooting

1. **"Cannot find module 'oracledb'"**
   - Make sure you ran `npm install`
   - Check that Oracle Instant Client is properly installed

2. **Connection errors**
   - Verify your connection string format
   - Check that Oracle database is running
   - Verify username/password are correct
   - For LiveSQL, check that your session is active

3. **"ORA-00942: table or view does not exist"**
   - Make sure you've run `Group8_PhaseII.sql` to create the tables
   - Verify you're connected to the correct database/schema

4. **Column name issues**
   - Oracle returns column names in UPPERCASE by default
   - The code handles this, but if you see issues, check the column names match

## Testing

Once set up, test each query:
- Query 1: Find rides by zone and date
- Query 2: View top-rated drivers
- Query 3: View environmental impact stats
- Query 4: Find active users (should work now!)
- Query 5: View popular routes
- Query 6: Book a ride with transaction processing

