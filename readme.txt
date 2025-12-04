================================================================================
HUSKY RIDE SHARE - Setup Instructions
================================================================================

PROJECT INFORMATION
-------------------
Project Name: Husky Ride Share
Team Member: Shanto
Course: TCSS445 - Database Systems Design
Phase: Phase III - Design and Web Interface
Institution: University of Washington Tacoma

================================================================================
PREREQUISITES
================================================================================

1. Node.js (v14 or higher)
   - Download from: https://nodejs.org/
   - Verify installation: node --version

2. MySQL Database Server (v8.0 or higher)
   - Download from: https://dev.mysql.com/downloads/mysql/
   - Verify installation: mysql --version

3. npm (Node Package Manager)
   - Usually comes with Node.js
   - Verify installation: npm --version

================================================================================
DATABASE SETUP
================================================================================

1. Start MySQL Server
   - On Windows: Start MySQL service from Services
   - On Mac/Linux: sudo systemctl start mysql (or mysql.server start)

2. Create Database and Load Schema
   - Open MySQL command line or MySQL Workbench
   - Run the SQL script: Group_5_Queries.sql
   - This will:
     * Create the database 'husky_rideshare'
     * Create all tables with constraints
     * Insert sample data (10+ tuples per table)
     * Include all required queries

   Command line example:
   mysql -u root -p < Group_5_Queries.sql

3. Verify Database
   - Connect to MySQL and verify:
   USE husky_rideshare;
   SHOW TABLES;
   SELECT COUNT(*) FROM Users;

================================================================================
DATABASE CONFIGURATION
================================================================================

1. Update Database Credentials
   - Open: backend/dbConfig.js
   - Modify the following values:
     * host: 'localhost' (or your MySQL host)
     * user: 'root' (or your MySQL username)
     * password: 'password' (change to your MySQL password)
     * database: 'husky_rideshare'

================================================================================
INSTALL DEPENDENCIES
================================================================================

1. Navigate to project directory:
   cd /path/to/Husky_RideShare

2. Install Node.js packages:
   npm install

   This will install:
   - express: Web framework
   - mysql2: MySQL driver
   - body-parser: Request parsing middleware
   - cors: Cross-origin resource sharing

================================================================================
START THE APPLICATION
================================================================================

1. Start the server:
   npm start

   OR for development with auto-reload:
   npm run dev

2. The server will start on:
   http://localhost:3000

3. Open your web browser and navigate to:
   http://localhost:3000

================================================================================
APPLICATION STRUCTURE
================================================================================

project/
├── backend/
│   ├── server.js              # Main Express server
│   ├── dbConfig.js            # Database configuration
│   └── controllers/
│       ├── query1.js          # Find rides (Direct HTML)
│       ├── query2.js          # Top drivers (JSON)
│       ├── query3.js          # Impact stats (JSON)
│       ├── query4.js          # Active users (Direct HTML)
│       ├── query5.js          # Popular routes (JSON)
│       └── query6.js          # Book ride (Transaction - JSON)
│
├── frontend/
│   └── public/
│       ├── index.html         # Main entry page
│       ├── query1.html        # Find rides interface
│       ├── query2.html        # Top drivers interface
│       ├── query3.html        # Impact stats interface
│       ├── query4.html        # Active users interface
│       ├── query5.html        # Popular routes interface
│       └── query6.html        # Book ride interface (Transaction)
│
├── Group_5_Queries.sql        # Database schema and queries
├── package.json               # Node.js dependencies
└── readme.txt                 # This file

================================================================================
QUERY INTERFACES
================================================================================

Query 1: Find Rides (Direct HTML Pattern)
- Search for available rides by location and date
- URL: http://localhost:3000/query1.html

Query 2: Top Drivers (JSON Pattern)
- View drivers with highest ratings
- URL: http://localhost:3000/query2.html

Query 3: Impact Stats (JSON Pattern)
- View environmental impact statistics
- URL: http://localhost:3000/query3.html

Query 4: Active Users (Direct HTML Pattern)
- Find users who both drive and ride
- URL: http://localhost:3000/query4.html

Query 5: Popular Routes (JSON Pattern)
- View most frequently used routes
- URL: http://localhost:3000/query5.html

Query 6: Book Ride (Transaction Processing - JSON Pattern)
- Book a ride with transaction control
- Demonstrates BEGIN, COMMIT, and ROLLBACK
- URL: http://localhost:3000/query6.html

================================================================================
TRANSACTION PROCESSING (Query 6)
================================================================================

The booking system (Query 6) implements transaction processing to ensure
data consistency:

1. BEGIN TRANSACTION - Starts atomic operation
2. INSERT - Creates booking record in RideBookings table
3. UPDATE - Decrements available_seats in Rides table
4. COMMIT - If successful, commits all changes
5. ROLLBACK - If any error, rolls back all changes

Transaction Scenarios:
- Success: Booking created and seats updated atomically
- Failure Cases:
  * Insufficient seats available
  * Ride not found
  * Driver booking own ride
  * Simulated error (checkbox option)

All failures trigger ROLLBACK to maintain data integrity.

================================================================================
TESTING THE APPLICATION
================================================================================

1. Test Query 1 (Find Rides):
   - Select pickup: "Federal Way Transit Center"
   - Select dropoff: "UW Tacoma Campus"
   - Select tomorrow's date
   - Click "Search Rides"

2. Test Query 2 (Top Drivers):
   - Click "Load Top Drivers"
   - View ratings and statistics

3. Test Query 3 (Impact Stats):
   - Click "Load Impact Statistics"
   - View environmental metrics

4. Test Query 4 (Active Users):
   - Click "Load Active Users"
   - View community members

5. Test Query 5 (Popular Routes):
   - Click "Load Popular Routes"
   - View route statistics

6. Test Query 6 (Book Ride - Transaction):
   - Enter Ride ID: 1
   - Enter Rider ID: 5 (different from driver)
   - Enter Seats: 1
   - Click "Book Ride"
   - Observe success message
   
   Test Rollback:
   - Check "Simulate Transaction Failure"
   - Submit booking
   - Observe rollback message

================================================================================
TROUBLESHOOTING
================================================================================

1. "Cannot connect to database"
   - Verify MySQL server is running
   - Check credentials in dbConfig.js
   - Ensure database 'husky_rideshare' exists

2. "Module not found" errors
   - Run: npm install
   - Verify node_modules directory exists

3. "Port 3000 already in use"
   - Change PORT in backend/server.js
   - Or stop other applications using port 3000

4. "Table doesn't exist"
   - Run Group_5_Queries.sql script
   - Verify database was created correctly

5. Transaction not working
   - Ensure MySQL supports transactions (InnoDB engine)
   - Check that tables use InnoDB storage engine

================================================================================
DEVELOPMENT ENVIRONMENT
================================================================================

Programming Language: JavaScript (Node.js)
Web Framework: Express.js
Database System: MySQL 8.0+
Frontend: HTML, CSS, Bootstrap 5, JavaScript
Backend: Node.js with Express
Database Driver: mysql2 (promise-based)

================================================================================
ADDITIONAL NOTES
================================================================================

- All queries are documented in Group_5_Queries.sql
- Sample data includes 10+ tuples per table
- Database includes 4+ CHECK constraints
- Database includes 4+ default values
- All foreign keys have ON DELETE and ON UPDATE clauses
- Transaction processing demonstrates atomicity

================================================================================
CONTACT
================================================================================

For questions or issues, refer to the project documentation or contact
the development team.

================================================================================

