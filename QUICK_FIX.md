# Quick Fix for Database Connection Errors

## The Problem
All queries are showing errors because the Oracle database connection is not configured.

## Solution Options

### Option 1: Configure Oracle Database (Recommended if you have Oracle)

1. **Edit `backend/dbConfig.js`** and update these lines:

```javascript
const dbConfig = {
  user: 'YOUR_ORACLE_USERNAME',           // e.g., 'system', 'hr', or your username
  password: 'YOUR_ORACLE_PASSWORD',        // Your Oracle password
  connectString: 'YOUR_CONNECTION_STRING'  // See below for format
};
```

2. **Connection String Formats:**

   **For Local Oracle XE:**
   ```
   localhost:1521/XEPDB1
   ```

   **For Oracle LiveSQL (Cloud):**
   ```
   (DESCRIPTION=(ADDRESS=(PROTOCOL=TCP)(HOST=your_host)(PORT=1521))(CONNECT_DATA=(SERVICE_NAME=your_service)))
   ```
   Get this from your LiveSQL account settings.

   **For Oracle Cloud:**
   ```
   (DESCRIPTION=(ADDRESS=(PROTOCOL=TCP)(HOST=your_host)(PORT=1521))(CONNECT_DATA=(SERVICE_NAME=your_service)))
   ```

3. **Make sure you've loaded your Phase II data:**
   - Run `Group8_PhaseII.sql` in your Oracle database
   - This creates all the tables and loads sample data

4. **Test the connection:**
   ```bash
   node backend/testConnection.js
   ```

5. **Restart the server:**
   ```bash
   npm start
   ```

### Option 2: Use Oracle LiveSQL (Free, No Installation)

1. Go to https://livesql.oracle.com
2. Sign in with your Oracle account (free)
3. Run your `Group8_PhaseII.sql` file in the LiveSQL interface
4. Get your connection details from LiveSQL
5. Update `backend/dbConfig.js` with LiveSQL connection string

### Option 3: Check What You're Using

**Are you using:**
- ✅ Oracle LiveSQL? → Get connection string from LiveSQL
- ✅ Local Oracle Database? → Use `localhost:1521/XEPDB1`
- ✅ Oracle Cloud? → Get connection string from cloud console
- ❌ No Oracle at all? → You need to set up Oracle first

## Test Your Connection

After configuring, test it:
```bash
node backend/testConnection.js
```

Or visit: http://localhost:3000/api/test-connection

## Common Errors

1. **"Connection refused"** → Oracle database not running or wrong host/port
2. **"Invalid username/password"** → Wrong credentials
3. **"Table does not exist"** → Need to run Group8_PhaseII.sql
4. **"NJS-503"** → Cannot connect to Oracle server

## Need Help?

Check the error message in the browser - it will now show more details about what's wrong!

