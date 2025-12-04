# Normalization Proof - BCNF (Part B)

## Overview
This document proves that all relation schemas in the Husky Ride Share database satisfy Boyce-Codd Normal Form (BCNF).

A relation schema R is in BCNF if and only if for every non-trivial functional dependency X → Y, X is a superkey of R.

## Relation 1: Users

### Attributes
- user_id, email, password_hash, first_name, last_name, phone, user_type, uw_netid, registration_date, is_active

### Primary Key
- user_id

### Functional Dependencies
1. user_id → email, password_hash, first_name, last_name, phone, user_type, uw_netid, registration_date, is_active
2. email → user_id (since email is UNIQUE)
3. uw_netid → user_id (since uw_netid is UNIQUE)

### Candidate Keys
- user_id
- email
- uw_netid

### BCNF Verification
- **FD 1:** user_id → (all attributes)
  - Determinant: user_id (primary key, therefore superkey) ✓
  
- **FD 2:** email → user_id
  - Determinant: email (candidate key, therefore superkey) ✓
  
- **FD 3:** uw_netid → user_id
  - Determinant: uw_netid (candidate key, therefore superkey) ✓

**Conclusion:** Users is in BCNF. All determinants are superkeys.

---

## Relation 2: Locations

### Attributes
- location_id, location_name, address, city, state, zip_code, latitude, longitude, location_type

### Primary Key
- location_id

### Functional Dependencies
1. location_id → location_name, address, city, state, zip_code, latitude, longitude, location_type

### Candidate Keys
- location_id

### BCNF Verification
- **FD 1:** location_id → (all attributes)
  - Determinant: location_id (primary key, therefore superkey) ✓

**Conclusion:** Locations is in BCNF. The only determinant is the primary key.

---

## Relation 3: Vehicles

### Attributes
- vehicle_id, owner_id, make, model, year, color, license_plate, capacity, is_verified, registration_date

### Primary Key
- vehicle_id

### Functional Dependencies
1. vehicle_id → owner_id, make, model, year, color, license_plate, capacity, is_verified, registration_date
2. license_plate → vehicle_id (since license_plate is UNIQUE)

### Candidate Keys
- vehicle_id
- license_plate

### BCNF Verification
- **FD 1:** vehicle_id → (all attributes)
  - Determinant: vehicle_id (primary key, therefore superkey) ✓
  
- **FD 2:** license_plate → vehicle_id
  - Determinant: license_plate (candidate key, therefore superkey) ✓

**Conclusion:** Vehicles is in BCNF. All determinants are superkeys.

---

## Relation 4: Routes

### Attributes
- route_id, route_name, pickup_location_id, dropoff_location_id, estimated_duration, distance_miles, is_active

### Primary Key
- route_id

### Functional Dependencies
1. route_id → route_name, pickup_location_id, dropoff_location_id, estimated_duration, distance_miles, is_active

### Candidate Keys
- route_id

### BCNF Verification
- **FD 1:** route_id → (all attributes)
  - Determinant: route_id (primary key, therefore superkey) ✓

**Conclusion:** Routes is in BCNF. The only determinant is the primary key.

---

## Relation 5: Rides

### Attributes
- ride_id, driver_id, route_id, vehicle_id, ride_date, departure_time, available_seats, max_seats, ride_type, status, created_at

### Primary Key
- ride_id

### Functional Dependencies
1. ride_id → driver_id, route_id, vehicle_id, ride_date, departure_time, available_seats, max_seats, ride_type, status, created_at

### Candidate Keys
- ride_id

### BCNF Verification
- **FD 1:** ride_id → (all attributes)
  - Determinant: ride_id (primary key, therefore superkey) ✓

**Conclusion:** Rides is in BCNF. The only determinant is the primary key.

---

## Relation 6: RideBookings

### Attributes
- booking_id, ride_id, rider_id, seats_requested, booking_status, booking_date

### Primary Key
- booking_id

### Functional Dependencies
1. booking_id → ride_id, rider_id, seats_requested, booking_status, booking_date

### Candidate Keys
- booking_id

### BCNF Verification
- **FD 1:** booking_id → (all attributes)
  - Determinant: booking_id (primary key, therefore superkey) ✓

**Conclusion:** RideBookings is in BCNF. The only determinant is the primary key.

---

## Relation 7: Ratings

### Attributes
- rating_id, rater_id, rated_user_id, ride_id, rating_value, comment, rating_date

### Primary Key
- rating_id

### Functional Dependencies
1. rating_id → rater_id, rated_user_id, ride_id, rating_value, comment, rating_date

### Candidate Keys
- rating_id

### BCNF Verification
- **FD 1:** rating_id → (all attributes)
  - Determinant: rating_id (primary key, therefore superkey) ✓

**Conclusion:** Ratings is in BCNF. The only determinant is the primary key.

---

## Relation 8: EnvironmentalImpact

### Attributes
- impact_id, ride_id, riders_count, estimated_emissions_saved, miles_saved, calculation_date

### Primary Key
- impact_id

### Functional Dependencies
1. impact_id → ride_id, riders_count, estimated_emissions_saved, miles_saved, calculation_date

### Candidate Keys
- impact_id

### BCNF Verification
- **FD 1:** impact_id → (all attributes)
  - Determinant: impact_id (primary key, therefore superkey) ✓

**Conclusion:** EnvironmentalImpact is in BCNF. The only determinant is the primary key.

---

## Overall Database BCNF Status

### Summary
All 8 relation schemas in the Husky Ride Share database satisfy BCNF:
1. ✓ Users
2. ✓ Locations
3. ✓ Vehicles
4. ✓ Routes
5. ✓ Rides
6. ✓ RideBookings
7. ✓ Ratings
8. ✓ EnvironmentalImpact

### Justification
For each relation:
- The primary key is the only determinant (or one of multiple candidate keys)
- All functional dependencies have superkeys as determinants
- No partial dependencies exist (all relations are at least in 2NF)
- No transitive dependencies exist (all relations are at least in 3NF)
- All non-trivial FDs have superkey determinants (BCNF satisfied)

### Conclusion
**The entire Husky Ride Share database schema is in Boyce-Codd Normal Form (BCNF).**

No decomposition is necessary, and the database design is optimized for data integrity and minimal redundancy.

