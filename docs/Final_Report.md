# Husky Ride Share - Final Report
## Phase III: Design and Web Interface

**Team:** Shanto  
**Course:** TCSS445 - Database Systems Design  
**Institution:** University of Washington Tacoma  
**Date:** 2025

---

## 1. Introduction

### 1.1 Project Overview and Motivation

Commuting to UW Tacoma presents significant challenges for students, faculty, and staff. Limited parking spaces, heavy traffic during peak hours from nearby cities (Federal Way, Kent, Seattle), and the associated costs make daily commuting expensive, time-consuming, and stressful. Currently, there is no organized, campus-specific system that allows UW community members to find others traveling along similar routes for carpooling.

Husky Ride Share addresses this problem by providing a database-driven application that connects UW community members who wish to share rides to and from campus. The system stores information about users, routes, vehicles, and schedules to facilitate ride matching between drivers and riders.

### 1.2 Objectives and Scope

The primary objectives of this project are to:

1. Design and implement a secure, normalized database system that efficiently stores user, route, and ride information
2. Match riders and drivers based on proximity and schedule compatibility
3. Provide a simple web interface that allows users to book or offer rides
4. Track overall participation to measure environmental benefits such as reduced emissions

The scope includes a complete database design (E-R model, normalization, relational schema), SQL implementation with constraints and sample data, and a functional web interface demonstrating database operations through six query interfaces.

### 1.3 Relationship to Course Concepts

This project demonstrates key database concepts including:
- Entity-Relationship modeling with Chen's notation
- Normalization to Boyce-Codd Normal Form (BCNF)
- Relational schema design with integrity constraints
- SQL DDL and DML operations
- Transaction processing with ACID properties
- Web application integration with database systems

---

## 2. Related Work

### 2.1 Existing Solutions

Several commercial ride-sharing platforms exist, including Lyft and Uber, which offer transportation services through mobile and web applications. These platforms are designed for the general public and are not tailored to specific environments such as university campuses.

### 2.2 Comparison with Existing Solutions

| Feature | Husky Ride Share | Uber/Lyft |
|---------|------------------|-----------|
| Target Audience | UW Tacoma community only | General public |
| Cost | Free (community-based) | Paid service |
| Focus | Short-distance, campus-related | Long-distance, general |
| Trust Building | Campus community ratings | General ratings |
| Sustainability Tracking | Built-in environmental metrics | Not emphasized |
| Social Connectivity | Campus community focus | Limited |

### 2.3 Differentiation

Husky Ride Share differentiates itself by:
- **Campus-specific focus:** Exclusively for UW Tacoma students, faculty, and staff
- **Free service:** No payment processing, promoting accessibility
- **Short-distance emphasis:** Optimized for nearby rides (transit stations, housing, campus events)
- **Trust and community:** Emphasizes connections within the university community
- **Sustainability tracking:** Built-in environmental impact measurement

---

## 3. Design and Implementation

### 3.1 System Architecture

The Husky Ride Share system follows a three-tier architecture:

1. **Presentation Layer:** HTML/CSS/JavaScript frontend with Bootstrap styling
2. **Application Layer:** Node.js/Express backend with RESTful API endpoints
3. **Data Layer:** MySQL database with normalized relational schema

### 3.2 Database Design Decisions

#### 3.2.1 Entity-Relationship Model

The E-R diagram includes 8 entities:
- **Users:** Students, faculty, and staff members
- **Locations:** Pickup and dropoff points
- **Vehicles:** Driver vehicle information
- **Routes:** Connections between locations
- **Rides:** Ride offers and requests
- **RideBookings:** Booking records
- **Ratings:** User ratings and reviews
- **EnvironmentalImpact:** Sustainability tracking

Key relationships include:
- Users OWNS Vehicles (1:N)
- Users CREATES Rides as drivers (1:N)
- Users BOOKS Rides via RideBookings (M:N)
- Routes CONNECTS Locations (N:2)
- EnvironmentalImpact TRACKS Rides (1:1)

The diagram includes one derived attribute: `estimated_emissions_saved` in EnvironmentalImpact, calculated from distance and rider count.

#### 3.2.2 Normalization

All relations satisfy Boyce-Codd Normal Form (BCNF). Each relation's functional dependencies have superkeys as determinants:
- Primary keys are the main determinants
- Unique constraints create additional candidate keys (email, uw_netid, license_plate)
- No partial or transitive dependencies exist
- All non-trivial FDs have superkey determinants

#### 3.2.3 Relational Schema

The relational schema includes:
- **8 relations** with appropriate primary and foreign keys
- **4+ CHECK constraints** for data validation
- **4+ default values** for data consistency
- **Foreign key constraints** with appropriate ON DELETE/UPDATE clauses:
  - CASCADE for dependent entities
  - RESTRICT for critical relationships
  - SET NULL for optional relationships

### 3.3 Technical Implementation

#### 3.3.1 Backend Implementation

The backend uses Node.js with Express framework:
- **Database connection:** mysql2 with connection pooling
- **Controllers:** Separate modules for each query (query1.js through query6.js)
- **Error handling:** Comprehensive try-catch blocks with appropriate error messages
- **Transaction processing:** Query 6 implements BEGIN, COMMIT, and ROLLBACK

#### 3.3.2 Frontend Implementation

The frontend implements two patterns as required:

1. **Direct HTML Pattern (Query 1, Query 4):**
   - Backend generates and returns formatted HTML
   - Results embedded directly in response
   - Suitable for straightforward operations

2. **JSON Pattern (Query 2, Query 3, Query 5, Query 6):**
   - Backend returns JSON data
   - Client-side JavaScript handles display
   - Dynamic table generation
   - Suitable for complex data presentations

#### 3.3.3 Query Interfaces

**Query 1 - Find Rides (Direct HTML):**
- Search for available rides by location and date
- Displays driver information, vehicle details, and available seats

**Query 2 - Top Drivers (JSON):**
- Lists drivers with highest average ratings
- Shows total ratings, average rating, and total rides

**Query 3 - Impact Stats (JSON):**
- Displays environmental impact statistics
- Shows total emissions saved, miles saved, and rider counts

**Query 4 - Active Users (Direct HTML):**
- Finds users who both drive and take rides
- Shows community engagement metrics

**Query 5 - Popular Routes (JSON):**
- Lists most frequently used routes
- Shows total rides, seats used, and average distance

**Query 6 - Book Ride (JSON with Transaction):**
- Implements transaction processing
- Creates booking and updates available seats atomically
- Demonstrates rollback on failure

### 3.4 Transaction Processing Logic

Query 6 implements a booking transaction that demonstrates ACID properties:

**Scenario:** A rider books a seat in a ride

**SQL Operations:**
1. BEGIN TRANSACTION
2. INSERT INTO RideBookings (create booking record)
3. UPDATE Rides SET available_seats = available_seats - seats_requested
4. COMMIT (if successful) or ROLLBACK (if error)

**Failure Handling:**
- Insufficient seats: Rollback prevents partial booking
- Ride not found: Rollback prevents invalid booking
- Driver booking own ride: Rollback prevents invalid state
- Simulated errors: Demonstrates rollback functionality

**Why Transaction Control is Necessary:**
Without transactions, a failure between INSERT and UPDATE could leave the database in an inconsistent state (booking created but seats not decremented). Transaction control ensures atomicity: either both operations succeed or both fail.

---

## 4. Results and Testing

### 4.1 SQL Query Execution

All 10 SQL queries execute successfully:

1. **Find available rides:** Returns rides matching location and date criteria
2. **Top drivers:** Lists drivers sorted by average rating
3. **Environmental impact:** Calculates total emissions and miles saved
4. **Active users:** Identifies users with both driver and rider activity
5. **Popular routes:** Shows routes sorted by usage frequency
6. **Pending bookings:** Lists rides with pending booking requests
7. **Incomplete profiles:** Finds users missing phone numbers
8. **Usage by user type:** Statistics grouped by student/faculty/staff
9. **Upcoming rides:** Shows scheduled rides for a specific user
10. **Unverified vehicles:** Lists vehicles pending verification

### 4.2 Frontend Interface Screenshots

**Main Entry Page:**
- Clean, professional design with Bootstrap Cerulean theme
- Navigation to all query interfaces
- Project overview and team information
- Feature cards with descriptions

**Query Interfaces:**
- Query 1: Form-based search with results table
- Query 2: Dynamic loading with rating display
- Query 3: Statistical cards with environmental metrics
- Query 4: Table of active community members
- Query 5: Popular routes with usage statistics
- Query 6: Transaction form with success/failure messaging

### 4.3 Transaction Testing

**Successful Transaction:**
- Booking created with booking_id returned
- Available seats decremented correctly
- Success message displayed
- All changes committed to database

**Failed Transaction (Rollback):**
- Error message displayed (e.g., insufficient seats)
- No booking record created
- Available seats unchanged
- Clear indication that rollback occurred

---

## 5. Conclusions

### 5.1 Summary of Achievements

The Husky Ride Share project successfully demonstrates:
- Complete database design from conceptual (E-R) to physical (SQL) implementation
- Normalized schema satisfying BCNF
- Functional web interface with six query implementations
- Transaction processing with proper error handling
- Integration of frontend and backend components

### 5.2 Project Contributions

This project contributes:
- A practical solution to real-world transportation challenges
- Demonstration of database design principles in action
- Example of transaction processing in web applications
- Template for campus-specific ride-sharing systems

### 5.3 Future Work Possibilities

Potential enhancements include:
- User authentication and authorization
- Real-time notifications for ride matches
- Mobile application development
- Integration with campus transit systems
- Advanced matching algorithms using machine learning
- Payment processing (if needed in future)
- Ride history and analytics dashboard
- Integration with UW NetID authentication

### 5.4 Lessons Learned

Key lessons from this project:
- **Database design is iterative:** Initial design refined through normalization analysis
- **Transaction control is critical:** Ensures data consistency in multi-step operations
- **Pattern selection matters:** Choosing appropriate patterns (Direct HTML vs JSON) improves user experience
- **Documentation is essential:** Clear documentation facilitates maintenance and understanding
- **Testing is crucial:** Both successful and failure scenarios must be tested

---

## 6. References

1. Elmasri, R., & Navathe, S. B. (2016). *Fundamentals of Database Systems* (7th ed.). Pearson.

2. MySQL Documentation. (2024). MySQL 8.0 Reference Manual. https://dev.mysql.com/doc/

3. Express.js Documentation. (2024). Express - Node.js web application framework. https://expressjs.com/

4. Bootstrap Documentation. (2024). Bootstrap - The most popular CSS Framework. https://getbootstrap.com/

5. Node.js Documentation. (2024). Node.js. https://nodejs.org/

---

**Appendix A:** E-R Diagram (see separate file)  
**Appendix B:** Normalization Proof (see separate file)  
**Appendix C:** Relational Schema Diagram (see separate file)  
**Appendix D:** SQL Query Screenshots (see submission package)  
**Appendix E:** Interface Screenshots (see submission package)

