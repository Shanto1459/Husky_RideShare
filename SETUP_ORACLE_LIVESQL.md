# Quick Setup: Oracle LiveSQL (Easiest Option - No Installation!)

## What is Oracle LiveSQL?
Oracle LiveSQL is a **free cloud-based Oracle database** that requires NO installation. Perfect for your project!

## Step-by-Step Setup (5 minutes)

### Step 1: Create Oracle LiveSQL Account
1. Go to: https://livesql.oracle.com
2. Click "Sign In" (top right)
3. Sign in with your Oracle account (or create a free one)
4. You'll see the LiveSQL interface

### Step 2: Load Your Phase II Data
1. In LiveSQL, click "New Script" or use the SQL worksheet
2. Open your `Group8_PhaseII.sql` file
3. Copy ALL the content (Ctrl+A, Ctrl+C)
4. Paste it into the LiveSQL SQL worksheet
5. Click "Run Script" (or press F5)
6. Wait for it to complete - you should see "Script executed successfully"

### Step 3: Get Your Connection String
Oracle LiveSQL uses a special connection method. You have two options:

**Option A: Use LiveSQL Session (Easiest)**
- LiveSQL sessions are temporary but work great for testing
- Each session has its own connection
- You'll need to use the REST API or web interface

**Option B: Use Oracle Cloud Free Tier (More Permanent)**
- Sign up for Oracle Cloud Free Tier: https://www.oracle.com/cloud/free/
- Create an Autonomous Database
- Get connection string from cloud console

### Step 4: Configure the Application

For **Oracle LiveSQL**, you'll need to use a different approach since LiveSQL doesn't support direct JDBC connections from Node.js easily.

**BEST OPTION: Use Oracle Cloud Free Tier instead** (still free!)

OR

**ALTERNATIVE: Use MySQL with converted data** (I can help convert your Phase II SQL to MySQL)

## Which Option Do You Want?

1. **Oracle Cloud Free Tier** (Recommended - Free, Permanent)
2. **Convert to MySQL** (Easier if you have MySQL installed)
3. **Keep trying Oracle LiveSQL** (More complex setup)

Let me know which you prefer and I'll help you set it up!

