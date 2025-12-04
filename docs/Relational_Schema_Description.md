# Relational Schema Description (Part C)

## Overview
The relational schema for Husky Ride Share maps directly from the E-R diagram and satisfies BCNF normalization. Primary keys are underlined, and foreign keys are indicated with arrows.

## Schema Diagram Structure

```
Users (user_id, email, password_hash, first_name, last_name, phone, 
       user_type, uw_netid, registration_date, is_active)

Locations (location_id, location_name, address, city, state, zip_code, 
           latitude, longitude, location_type)

Vehicles (vehicle_id, owner_id→Users, make, model, year, color, 
          license_plate, capacity, is_verified, registration_date)

Routes (route_id, route_name, pickup_location_id→Locations, 
        dropoff_location_id→Locations, estimated_duration, 
        distance_miles, is_active)

Rides (ride_id, driver_id→Users, route_id→Routes, vehicle_id→Vehicles, 
       ride_date, departure_time, available_seats, max_seats, 
       ride_type, status, created_at)

RideBookings (booking_id, ride_id→Rides, rider_id→Users, 
              seats_requested, booking_status, booking_date)

Ratings (rating_id, rater_id→Users, rated_user_id→Users, 
         ride_id→Rides, rating_value, comment, rating_date)

EnvironmentalImpact (impact_id, ride_id→Rides, riders_count, 
                     estimated_emissions_saved, miles_saved, calculation_date)
```

## Key Design Decisions

### Primary Keys
All relations use single-attribute primary keys (user_id, location_id, etc.) for simplicity and performance.

### Foreign Keys
All foreign keys include appropriate referential integrity constraints:
- **ON DELETE CASCADE:** For dependent entities (e.g., Vehicles when User is deleted)
- **ON DELETE RESTRICT:** For critical relationships (e.g., Routes when Location is deleted)
- **ON DELETE SET NULL:** For optional relationships (e.g., Ratings when Ride is deleted)
- **ON UPDATE CASCADE:** For all foreign keys to maintain referential integrity

### Constraints
- **CHECK constraints:** 4+ constraints including:
  - Email format validation
  - Phone number length
  - Year range for vehicles
  - Capacity limits
  - Rating value range (1-5)
  - Seat availability validation
  - Distance and duration positive values

### Default Values
- **4+ default values** including:
  - registration_date: CURRENT_DATE
  - is_active: TRUE
  - city: 'Tacoma'
  - state: 'WA'
  - capacity: 4
  - available_seats: 1
  - booking_status: 'pending'
  - created_at: CURRENT_TIMESTAMP

## Changes from Phase II to Phase III

1. **Added EnvironmentalImpact table** to track sustainability metrics
2. **Enhanced constraints** with CHECK clauses for data validation
3. **Added default values** for better data consistency
4. **Refined foreign key constraints** with appropriate ON DELETE/UPDATE actions
5. **Added derived attribute support** through EnvironmentalImpact table

## Mapping from E-R to Relational

- **Entities** → **Relations:** Each entity becomes a relation
- **Attributes** → **Columns:** Entity attributes become relation attributes
- **Relationships:**
  - 1:N relationships: Foreign key in the "many" side
  - M:N relationships: Junction table (RideBookings for BOOKS relationship)
  - Self-referential: Foreign keys to same table (Ratings for RATES relationship)

## Integrity Constraints Summary

1. **Entity Integrity:** All primary keys are NOT NULL and UNIQUE
2. **Referential Integrity:** All foreign keys reference valid primary keys
3. **Domain Integrity:** CHECK constraints enforce valid data ranges
4. **User-defined Integrity:** Business rules enforced through constraints

