# Quick Start Guide - Fix Database Connection Errors

## The Problem
You're seeing: `NJS-503: connection to host 127.0.0.1 port 1521 could not be established`

This means: **Oracle database is not set up or not running**

## Easiest Solution: Oracle Cloud Free Tier (Recommended)

### Why Oracle Cloud?
- ✅ **100% FREE** (forever free tier)
- ✅ **No installation needed** - runs in the cloud
- ✅ **Easy setup** - takes 10 minutes
- ✅ **Works with your Phase II SQL file**

### Step 1: Sign Up for Oracle Cloud (Free)
1. Go to: https://www.oracle.com/cloud/free/
2. Click "Start for Free"
3. Create an account (credit card required but won't be charged for free tier)
4. Verify your email

### Step 2: Create Autonomous Database
1. Log into Oracle Cloud Console
2. Go to "Autonomous Database" → "Create Autonomous Database"
3. Choose "Always Free" tier
4. Fill in:
   - Display Name: `husky-rideshare`
   - Database Name: `HUSKYRIDESHARE`
   - Password: (remember this!)
5. Click "Create Autonomous Database"
6. Wait 5-10 minutes for it to be created

### Step 3: Get Connection String
1. Click on your database
2. Click "DB Connection" button
3. Choose "TLS" connection type
4. Copy the connection string (looks like a long string with host, port, service name)
5. Also note your username (usually ADMIN) and password

### Step 4: Load Your Data
1. Click "Database Actions" → "SQL"
2. Open your `Group8_PhaseII.sql` file
3. Copy and paste ALL content
4. Click "Run Script"
5. Wait for completion

### Step 5: Configure Application
Edit `backend/dbConfig.js`:

```javascript
const dbConfig = {
  user: 'ADMIN',  // or your username
  password: 'your_password_here',
  connectString: 'your_long_connection_string_from_step_3'
};
```

### Step 6: Restart Server
```bash
npm start
```

### Step 7: Test
Visit: http://localhost:3000/test-connection.html

---

## Alternative: Use MySQL Instead

If you prefer MySQL (and have it installed), I can convert your Phase II SQL to MySQL format. Just let me know!

---

## Need Help?

1. Check `SETUP_ORACLE_LIVESQL.md` for more details
2. Test connection at: http://localhost:3000/test-connection.html
3. Check server logs for detailed error messages

