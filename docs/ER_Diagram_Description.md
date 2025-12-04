# E-R Diagram Description (Part A)

## Overview
The Entity-Relationship Diagram for Husky Ride Share uses Chen's notation with cardinality ratio notation to represent the conceptual database design.

## Entities

### 1. Users
**Attributes:**
- user_id (Primary Key)
- email (Unique)
- password_hash
- first_name
- last_name
- phone
- user_type (ENUM: student, faculty, staff)
- uw_netid (Unique)
- registration_date (Default: CURRENT_DATE)
- is_active (Default: TRUE)

**Key:** user_id

**Type:** Regular entity

### 2. Locations
**Attributes:**
- location_id (Primary Key)
- location_name
- address
- city (Default: 'Tacoma')
- state (Default: 'WA')
- zip_code
- latitude
- longitude
- location_type (ENUM: campus, transit, housing, other)

**Key:** location_id

**Type:** Regular entity

### 3. Vehicles
**Attributes:**
- vehicle_id (Primary Key)
- owner_id (Foreign Key → Users)
- make
- model
- year
- color
- license_plate (Unique)
- capacity (Default: 4)
- is_verified (Default: FALSE)
- registration_date (Default: CURRENT_DATE)

**Key:** vehicle_id

**Type:** Regular entity

### 4. Routes
**Attributes:**
- route_id (Primary Key)
- route_name
- pickup_location_id (Foreign Key → Locations)
- dropoff_location_id (Foreign Key → Locations)
- estimated_duration
- distance_miles
- is_active (Default: TRUE)

**Key:** route_id

**Type:** Regular entity

### 5. Rides
**Attributes:**
- ride_id (Primary Key)
- driver_id (Foreign Key → Users)
- route_id (Foreign Key → Routes)
- vehicle_id (Foreign Key → Vehicles)
- ride_date
- departure_time
- available_seats (Default: 1)
- max_seats (Default: 1)
- ride_type (ENUM: offer, request)
- status (ENUM: scheduled, in_progress, completed, cancelled)
- created_at (Default: CURRENT_TIMESTAMP)

**Key:** ride_id

**Type:** Regular entity

### 6. RideBookings
**Attributes:**
- booking_id (Primary Key)
- ride_id (Foreign Key → Rides)
- rider_id (Foreign Key → Users)
- seats_requested (Default: 1)
- booking_status (ENUM: pending, confirmed, cancelled, completed)
- booking_date (Default: CURRENT_TIMESTAMP)

**Key:** booking_id

**Type:** Regular entity

### 7. Ratings
**Attributes:**
- rating_id (Primary Key)
- rater_id (Foreign Key → Users)
- rated_user_id (Foreign Key → Users)
- ride_id (Foreign Key → Rides, nullable)
- rating_value (1-5)
- comment
- rating_date (Default: CURRENT_TIMESTAMP)

**Key:** rating_id

**Type:** Regular entity

### 8. EnvironmentalImpact
**Attributes:**
- impact_id (Primary Key)
- ride_id (Foreign Key → Rides)
- riders_count (Default: 1)
- estimated_emissions_saved (Derived attribute source)
- miles_saved
- calculation_date (Default: CURRENT_TIMESTAMP)

**Key:** impact_id

**Type:** Regular entity

**Note:** estimated_emissions_saved is a derived attribute calculated from distance and number of riders.

## Relationships

### 1. OWNS (Users : Vehicles)
- **Cardinality:** 1:N (One user can own many vehicles)
- **Participation:** Partial (Users) - Total (Vehicles)
- **Type:** Regular relationship

### 2. CREATES (Users : Rides)
- **Cardinality:** 1:N (One user can create many rides as driver)
- **Participation:** Partial (Users) - Total (Rides)
- **Type:** Regular relationship

### 3. USES (Rides : Vehicles)
- **Cardinality:** N:1 (Many rides can use one vehicle)
- **Participation:** Total (Rides) - Partial (Vehicles)
- **Type:** Regular relationship

### 4. FOLLOWS (Rides : Routes)
- **Cardinality:** N:1 (Many rides can follow one route)
- **Participation:** Total (Rides) - Partial (Routes)
- **Type:** Regular relationship

### 5. CONNECTS (Routes : Locations)
- **Cardinality:** N:2 (One route connects two locations: pickup and dropoff)
- **Participation:** Total (Routes) - Partial (Locations)
- **Type:** Regular relationship (two separate relationships: pickup and dropoff)

### 6. BOOKS (Users : Rides via RideBookings)
- **Cardinality:** M:N (Many users can book many rides)
- **Participation:** Partial (Users) - Partial (Rides)
- **Type:** Regular relationship (implemented via RideBookings entity)

### 7. RATES (Users : Users via Ratings)
- **Cardinality:** M:N (Users can rate other users)
- **Participation:** Partial (Users as rater) - Partial (Users as rated)
- **Type:** Regular relationship (self-referential via Ratings entity)

### 8. TRACKS (EnvironmentalImpact : Rides)
- **Cardinality:** 1:1 (One impact record per ride)
- **Participation:** Partial (Rides) - Total (EnvironmentalImpact)
- **Type:** Regular relationship

## Derived Attribute

**estimated_emissions_saved** in EnvironmentalImpact entity
- Calculated as: (distance_miles × riders_count × emission_factor)
- Emission factor: approximately 0.411 kg CO2 per mile per vehicle
- This is a derived attribute as it can be calculated from other attributes

## Diagram Notation

The E-R diagram uses:
- **Chen's notation** with rectangles for entities
- **Diamonds** for relationships
- **Cardinality ratio notation** (1:1, 1:N, N:1, M:N)
- **Underlined attributes** for primary keys
- **Double rectangles** for weak entities (none in this design)
- **Double diamonds** for identifying relationships (none in this design)

