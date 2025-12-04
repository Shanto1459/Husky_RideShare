# Database Setup Instructions

## Quick Setup for Phase II Data

The application has been updated to work with your Phase II schema. Follow these steps:

### Step 1: Load the Phase II MySQL Schema

Run this command (you'll be prompted for your MySQL password):

```bash
mysql -u root -p < Group8_PhaseII_MySQL.sql
```

Or if your MySQL user is different:

```bash
mysql -u YOUR_USERNAME -p < Group8_PhaseII_MySQL.sql
```

### Step 2: Update Database Credentials

Edit `backend/dbConfig.js` and update:
- `user: 'root'` → your MySQL username
- `password: 'password'` → your MySQL password

### Step 3: Restart the Server

The server should automatically reload, but if needed:

```bash
# Stop the current server (Ctrl+C if running in foreground)
# Then restart:
npm start
```

### Step 4: Test the Application

1. Open http://localhost:3000
2. Try Query 4 (Active Users) - this should now work!
3. Try other queries to see the Phase II data

## What Changed

- All controllers updated to use Phase II schema:
  - `Users` table (with `full_name`, `uw_email`, `role`, `status`)
  - `RideOffers` instead of `Rides`
  - `RideRequests` table
  - `Matches` table instead of `RideBookings`
  - `Ratings` table (with `score` instead of `rating_value`)

## Zone Names in Phase II

The Phase II schema uses zone names like:
- Federal Way TC
- Kent P&R
- Puyallup Station
- Tacoma Dome
- UW Tacoma
- etc.

Query 1 has been updated to use these zone names.

