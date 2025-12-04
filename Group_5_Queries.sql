-- =====================================================
-- Husky Ride Share Database System
-- Database: MySQL
-- Group: 5
-- =====================================================

-- =====================================================
-- PART 1: DATABASE CREATION AND DDL STATEMENTS
-- =====================================================

-- Create database
CREATE DATABASE IF NOT EXISTS husky_rideshare;
USE husky_rideshare;

-- =====================================================
-- TABLE: Users
-- Stores information about students, faculty, and staff
-- =====================================================
CREATE TABLE Users (
    user_id INT AUTO_INCREMENT PRIMARY KEY,
    email VARCHAR(100) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    phone VARCHAR(20),
    user_type ENUM('student', 'faculty', 'staff') NOT NULL DEFAULT 'student',
    uw_netid VARCHAR(20) NOT NULL UNIQUE,
    registration_date DATE NOT NULL DEFAULT (CURRENT_DATE),
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    CHECK (email LIKE '%@%'),
    CHECK (phone IS NULL OR LENGTH(phone) >= 10)
);

-- =====================================================
-- TABLE: Locations
-- Stores pickup and dropoff locations
-- =====================================================
CREATE TABLE Locations (
    location_id INT AUTO_INCREMENT PRIMARY KEY,
    location_name VARCHAR(100) NOT NULL,
    address VARCHAR(200) NOT NULL,
    city VARCHAR(50) NOT NULL DEFAULT 'Tacoma',
    state VARCHAR(2) NOT NULL DEFAULT 'WA',
    zip_code VARCHAR(10),
    latitude DECIMAL(10, 8),
    longitude DECIMAL(11, 8),
    location_type ENUM('campus', 'transit', 'housing', 'other') NOT NULL DEFAULT 'other',
    CHECK (zip_code IS NULL OR LENGTH(zip_code) >= 5)
);

-- =====================================================
-- TABLE: Vehicles
-- Stores vehicle information for drivers
-- =====================================================
CREATE TABLE Vehicles (
    vehicle_id INT AUTO_INCREMENT PRIMARY KEY,
    owner_id INT NOT NULL,
    make VARCHAR(50) NOT NULL,
    model VARCHAR(50) NOT NULL,
    year INT NOT NULL,
    color VARCHAR(30),
    license_plate VARCHAR(20) NOT NULL UNIQUE,
    capacity INT NOT NULL DEFAULT 4,
    is_verified BOOLEAN NOT NULL DEFAULT FALSE,
    registration_date DATE NOT NULL DEFAULT (CURRENT_DATE),
    FOREIGN KEY (owner_id) REFERENCES Users(user_id) 
        ON DELETE CASCADE 
        ON UPDATE CASCADE,
    CHECK (year >= 1900 AND year <= YEAR(CURRENT_DATE) + 1),
    CHECK (capacity >= 2 AND capacity <= 15)
);

-- =====================================================
-- TABLE: Routes
-- Stores route information connecting locations
-- =====================================================
CREATE TABLE Routes (
    route_id INT AUTO_INCREMENT PRIMARY KEY,
    route_name VARCHAR(100),
    pickup_location_id INT NOT NULL,
    dropoff_location_id INT NOT NULL,
    estimated_duration INT, -- in minutes
    distance_miles DECIMAL(6, 2),
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    FOREIGN KEY (pickup_location_id) REFERENCES Locations(location_id) 
        ON DELETE RESTRICT 
        ON UPDATE CASCADE,
    FOREIGN KEY (dropoff_location_id) REFERENCES Locations(location_id) 
        ON DELETE RESTRICT 
        ON UPDATE CASCADE,
    CHECK (pickup_location_id != dropoff_location_id),
    CHECK (estimated_duration IS NULL OR estimated_duration > 0),
    CHECK (distance_miles IS NULL OR distance_miles > 0)
);

-- =====================================================
-- TABLE: Rides
-- Stores ride offers and requests
-- =====================================================
CREATE TABLE Rides (
    ride_id INT AUTO_INCREMENT PRIMARY KEY,
    driver_id INT NOT NULL,
    route_id INT NOT NULL,
    vehicle_id INT NOT NULL,
    ride_date DATE NOT NULL,
    departure_time TIME NOT NULL,
    available_seats INT NOT NULL DEFAULT 1,
    max_seats INT NOT NULL DEFAULT 1,
    ride_type ENUM('offer', 'request') NOT NULL DEFAULT 'offer',
    status ENUM('scheduled', 'in_progress', 'completed', 'cancelled') NOT NULL DEFAULT 'scheduled',
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (driver_id) REFERENCES Users(user_id) 
        ON DELETE CASCADE 
        ON UPDATE CASCADE,
    FOREIGN KEY (route_id) REFERENCES Routes(route_id) 
        ON DELETE RESTRICT 
        ON UPDATE CASCADE,
    FOREIGN KEY (vehicle_id) REFERENCES Vehicles(vehicle_id) 
        ON DELETE RESTRICT 
        ON UPDATE CASCADE,
    CHECK (available_seats >= 0),
    CHECK (max_seats >= 1),
    CHECK (available_seats <= max_seats),
    CHECK (ride_date >= CURRENT_DATE)
);

-- =====================================================
-- TABLE: RideBookings
-- Stores bookings made by riders
-- =====================================================
CREATE TABLE RideBookings (
    booking_id INT AUTO_INCREMENT PRIMARY KEY,
    ride_id INT NOT NULL,
    rider_id INT NOT NULL,
    seats_requested INT NOT NULL DEFAULT 1,
    booking_status ENUM('pending', 'confirmed', 'cancelled', 'completed') NOT NULL DEFAULT 'pending',
    booking_date TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (ride_id) REFERENCES Rides(ride_id) 
        ON DELETE CASCADE 
        ON UPDATE CASCADE,
    FOREIGN KEY (rider_id) REFERENCES Users(user_id) 
        ON DELETE CASCADE 
        ON UPDATE CASCADE,
    CHECK (seats_requested >= 1 AND seats_requested <= 5)
);

-- =====================================================
-- TABLE: Ratings
-- Stores ratings and reviews between users
-- =====================================================
CREATE TABLE Ratings (
    rating_id INT AUTO_INCREMENT PRIMARY KEY,
    rater_id INT NOT NULL,
    rated_user_id INT NOT NULL,
    ride_id INT,
    rating_value INT NOT NULL,
    comment TEXT,
    rating_date TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (rater_id) REFERENCES Users(user_id) 
        ON DELETE CASCADE 
        ON UPDATE CASCADE,
    FOREIGN KEY (rated_user_id) REFERENCES Users(user_id) 
        ON DELETE CASCADE 
        ON UPDATE CASCADE,
    FOREIGN KEY (ride_id) REFERENCES Rides(ride_id) 
        ON DELETE SET NULL 
        ON UPDATE CASCADE,
    CHECK (rating_value >= 1 AND rating_value <= 5),
    CHECK (rater_id != rated_user_id)
);

-- =====================================================
-- TABLE: EnvironmentalImpact
-- Tracks environmental benefits (derived attribute source)
-- =====================================================
CREATE TABLE EnvironmentalImpact (
    impact_id INT AUTO_INCREMENT PRIMARY KEY,
    ride_id INT NOT NULL,
    riders_count INT NOT NULL DEFAULT 1,
    estimated_emissions_saved DECIMAL(8, 2), -- in kg CO2
    miles_saved DECIMAL(8, 2),
    calculation_date TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (ride_id) REFERENCES Rides(ride_id) 
        ON DELETE CASCADE 
        ON UPDATE CASCADE,
    CHECK (riders_count >= 1),
    CHECK (estimated_emissions_saved >= 0),
    CHECK (miles_saved >= 0)
);

-- =====================================================
-- PART 2: SAMPLE DATA POPULATION
-- =====================================================

-- Insert Users (minimum 10)
INSERT INTO Users (email, password_hash, first_name, last_name, phone, user_type, uw_netid) VALUES
('john.doe@uw.edu', 'hash1', 'John', 'Doe', '2065550101', 'student', 'jdoe123'),
('jane.smith@uw.edu', 'hash2', 'Jane', 'Smith', '2065550102', 'student', 'jsmith456'),
('mike.johnson@uw.edu', 'hash3', 'Mike', 'Johnson', '2065550103', 'faculty', 'mjohnson789'),
('sarah.williams@uw.edu', 'hash4', 'Sarah', 'Williams', '2065550104', 'staff', 'swilliams012'),
('david.brown@uw.edu', 'hash5', 'David', 'Brown', '2065550105', 'student', 'dbrown345'),
('emily.davis@uw.edu', 'hash6', 'Emily', 'Davis', '2065550106', 'student', 'edavis678'),
('robert.miller@uw.edu', 'hash7', 'Robert', 'Miller', '2065550107', 'faculty', 'rmiller901'),
('lisa.wilson@uw.edu', 'hash8', 'Lisa', 'Wilson', '2065550108', 'staff', 'lwilson234'),
('james.moore@uw.edu', 'hash9', 'James', 'Moore', '2065550109', 'student', 'jmoore567'),
('patricia.taylor@uw.edu', 'hash10', 'Patricia', 'Taylor', '2065550110', 'student', 'ptaylor890'),
('william.anderson@uw.edu', 'hash11', 'William', 'Anderson', '2065550111', 'faculty', 'wanderson123'),
('jennifer.thomas@uw.edu', 'hash12', 'Jennifer', 'Thomas', '2065550112', 'student', 'jthomas456');

-- Insert Locations (minimum 10)
INSERT INTO Locations (location_name, address, city, state, zip_code, latitude, longitude, location_type) VALUES
('UW Tacoma Campus', '1900 Commerce St', 'Tacoma', 'WA', '98402', 47.2436, -122.4374, 'campus'),
('Tacoma Dome Station', '610 Puyallup Ave', 'Tacoma', 'WA', '98421', 47.2414, -122.4278, 'transit'),
('Federal Way Transit Center', '31631 20th Ave S', 'Federal Way', 'WA', '98003', 47.3131, -122.3264, 'transit'),
('Kent Station', '524 W Meeker St', 'Kent', 'WA', '98032', 47.3819, -122.2347, 'transit'),
('Seattle King Street Station', '303 S Jackson St', 'Seattle', 'WA', '98104', 47.5985, -122.3301, 'transit'),
('UW Tacoma Student Housing', '1718 Market St', 'Tacoma', 'WA', '98402', 47.2450, -122.4350, 'housing'),
('Safeway Tacoma', '1201 6th Ave', 'Tacoma', 'WA', '98405', 47.2520, -122.4400, 'other'),
('Target Federal Way', '31520 Pacific Hwy S', 'Federal Way', 'WA', '98003', 47.3100, -122.3200, 'other'),
('Costco Kent', '18001 72nd Ave S', 'Kent', 'WA', '98032', 47.3750, -122.2300, 'other'),
('Tacoma Mall', '4502 S Steele St', 'Tacoma', 'WA', '98409', 47.2100, -122.4500, 'other'),
('Parking Lot A', '1900 Commerce St', 'Tacoma', 'WA', '98402', 47.2440, -122.4380, 'campus'),
('Parking Lot B', '1918 Pacific Ave', 'Tacoma', 'WA', '98402', 47.2420, -122.4360, 'campus');

-- Insert Vehicles (minimum 10)
INSERT INTO Vehicles (owner_id, make, model, year, color, license_plate, capacity, is_verified) VALUES
(1, 'Toyota', 'Camry', 2020, 'Silver', 'ABC1234', 4, TRUE),
(2, 'Honda', 'Civic', 2019, 'Blue', 'DEF5678', 4, TRUE),
(3, 'Ford', 'Fusion', 2021, 'Black', 'GHI9012', 5, TRUE),
(4, 'Chevrolet', 'Malibu', 2020, 'White', 'JKL3456', 4, FALSE),
(5, 'Nissan', 'Altima', 2018, 'Red', 'MNO7890', 4, TRUE),
(6, 'Hyundai', 'Elantra', 2022, 'Gray', 'PQR1234', 4, TRUE),
(7, 'Mazda', 'Mazda3', 2019, 'Blue', 'STU5678', 4, TRUE),
(8, 'Subaru', 'Impreza', 2020, 'Green', 'VWX9012', 4, FALSE),
(9, 'Volkswagen', 'Jetta', 2021, 'Black', 'YZA3456', 4, TRUE),
(10, 'Kia', 'Optima', 2019, 'Silver', 'BCD7890', 4, TRUE),
(11, 'Toyota', 'Prius', 2020, 'White', 'EFG1234', 5, TRUE),
(12, 'Honda', 'Accord', 2021, 'Blue', 'HIJ5678', 5, TRUE);

-- Insert Routes (minimum 10)
INSERT INTO Routes (route_name, pickup_location_id, dropoff_location_id, estimated_duration, distance_miles) VALUES
('Federal Way to Campus', 3, 1, 25, 12.5),
('Kent to Campus', 4, 1, 30, 15.0),
('Seattle to Campus', 5, 1, 45, 28.0),
('Campus to Tacoma Dome', 1, 2, 10, 2.5),
('Housing to Campus', 6, 1, 5, 1.2),
('Campus to Safeway', 1, 7, 8, 3.0),
('Federal Way to Transit', 3, 2, 20, 10.0),
('Kent to Transit', 4, 2, 25, 12.5),
('Campus to Parking A', 1, 11, 3, 0.5),
('Campus to Parking B', 1, 12, 3, 0.5),
('Transit to Campus', 2, 1, 10, 2.5),
('Campus to Mall', 1, 10, 15, 6.0);

-- Insert Rides (minimum 10)
INSERT INTO Rides (driver_id, route_id, vehicle_id, ride_date, departure_time, available_seats, max_seats, ride_type, status) VALUES
(1, 1, 1, DATE_ADD(CURRENT_DATE, INTERVAL 1 DAY), '08:00:00', 2, 4, 'offer', 'scheduled'),
(2, 2, 2, DATE_ADD(CURRENT_DATE, INTERVAL 1 DAY), '07:30:00', 1, 4, 'offer', 'scheduled'),
(3, 3, 3, DATE_ADD(CURRENT_DATE, INTERVAL 1 DAY), '09:00:00', 3, 5, 'offer', 'scheduled'),
(4, 4, 4, DATE_ADD(CURRENT_DATE, INTERVAL 1 DAY), '10:00:00', 2, 4, 'offer', 'scheduled'),
(5, 5, 5, DATE_ADD(CURRENT_DATE, INTERVAL 1 DAY), '08:15:00', 1, 4, 'offer', 'scheduled'),
(6, 6, 6, DATE_ADD(CURRENT_DATE, INTERVAL 2 DAY), '14:00:00', 2, 4, 'offer', 'scheduled'),
(7, 7, 7, DATE_ADD(CURRENT_DATE, INTERVAL 2 DAY), '16:00:00', 1, 4, 'offer', 'scheduled'),
(8, 8, 8, DATE_ADD(CURRENT_DATE, INTERVAL 2 DAY), '17:00:00', 3, 4, 'offer', 'scheduled'),
(9, 9, 9, DATE_ADD(CURRENT_DATE, INTERVAL 1 DAY), '12:00:00', 2, 4, 'offer', 'scheduled'),
(10, 10, 10, DATE_ADD(CURRENT_DATE, INTERVAL 1 DAY), '13:00:00', 1, 4, 'offer', 'scheduled'),
(11, 11, 11, DATE_ADD(CURRENT_DATE, INTERVAL 3 DAY), '08:30:00', 2, 5, 'offer', 'scheduled'),
(12, 12, 12, DATE_ADD(CURRENT_DATE, INTERVAL 3 DAY), '15:00:00', 3, 5, 'offer', 'scheduled');

-- Insert RideBookings (minimum 10)
INSERT INTO RideBookings (ride_id, rider_id, seats_requested, booking_status) VALUES
(1, 5, 1, 'confirmed'),
(1, 6, 1, 'confirmed'),
(2, 7, 1, 'pending'),
(3, 8, 2, 'confirmed'),
(3, 9, 1, 'confirmed'),
(4, 10, 1, 'confirmed'),
(5, 11, 1, 'pending'),
(6, 12, 1, 'confirmed'),
(7, 1, 1, 'confirmed'),
(8, 2, 2, 'confirmed'),
(9, 3, 1, 'confirmed'),
(10, 4, 1, 'pending');

-- Insert Ratings (minimum 10)
INSERT INTO Ratings (rater_id, rated_user_id, ride_id, rating_value, comment) VALUES
(5, 1, 1, 5, 'Great driver, very punctual!'),
(6, 1, 1, 5, 'Safe and friendly ride.'),
(7, 2, 2, 4, 'Good communication.'),
(8, 3, 3, 5, 'Excellent driver, highly recommend.'),
(9, 3, 3, 5, 'Very professional.'),
(10, 4, 4, 4, 'Comfortable ride.'),
(1, 5, 1, 5, 'Great passenger!'),
(2, 6, 2, 4, 'Punctual and polite.'),
(3, 7, 3, 5, 'Excellent passenger.'),
(4, 8, 4, 4, 'Good communication.'),
(5, 9, 5, 5, 'Very respectful.'),
(6, 10, 6, 4, 'Nice passenger.');

-- Insert EnvironmentalImpact (minimum 10)
INSERT INTO EnvironmentalImpact (ride_id, riders_count, estimated_emissions_saved, miles_saved) VALUES
(1, 3, 8.5, 12.5),
(2, 2, 6.0, 15.0),
(3, 4, 12.0, 28.0),
(4, 2, 2.0, 2.5),
(5, 2, 0.6, 1.2),
(6, 2, 3.0, 3.0),
(7, 2, 5.0, 10.0),
(8, 3, 6.5, 12.5),
(9, 2, 0.3, 0.5),
(10, 2, 0.3, 0.5),
(11, 3, 1.5, 2.5),
(12, 3, 3.5, 6.0);

-- =====================================================
-- PART 3: SQL QUERIES (10 non-trivial queries)
-- =====================================================

-- Query 1: Find all available rides from Federal Way to Campus tomorrow
-- Purpose: Help users find rides from a specific location
-- Expected: List of rides with driver info and available seats
SELECT 
    r.ride_id,
    CONCAT(u.first_name, ' ', u.last_name) AS driver_name,
    u.phone AS driver_phone,
    l1.location_name AS pickup,
    l2.location_name AS dropoff,
    r.departure_time,
    r.available_seats,
    v.make,
    v.model,
    v.color
FROM Rides r
JOIN Users u ON r.driver_id = u.user_id
JOIN Routes rt ON r.route_id = rt.route_id
JOIN Locations l1 ON rt.pickup_location_id = l1.location_id
JOIN Locations l2 ON rt.dropoff_location_id = l2.location_id
JOIN Vehicles v ON r.vehicle_id = v.vehicle_id
WHERE l1.location_name = 'Federal Way Transit Center'
  AND l2.location_name = 'UW Tacoma Campus'
  AND r.ride_date = DATE_ADD(CURRENT_DATE, INTERVAL 1 DAY)
  AND r.status = 'scheduled'
  AND r.available_seats > 0
ORDER BY r.departure_time;

-- Query 2: Find drivers with highest average ratings
-- Purpose: Help users identify most trusted drivers
-- Expected: List of drivers sorted by average rating
SELECT 
    u.user_id,
    CONCAT(u.first_name, ' ', u.last_name) AS driver_name,
    u.user_type,
    COUNT(rat.rating_id) AS total_ratings,
    ROUND(AVG(rat.rating_value), 2) AS avg_rating,
    COUNT(DISTINCT r.ride_id) AS total_rides
FROM Users u
LEFT JOIN Rides r ON u.user_id = r.driver_id
LEFT JOIN Ratings rat ON u.user_id = rat.rated_user_id
WHERE u.user_id IN (SELECT DISTINCT driver_id FROM Rides)
GROUP BY u.user_id, u.first_name, u.last_name, u.user_type
HAVING COUNT(rat.rating_id) > 0
ORDER BY avg_rating DESC, total_ratings DESC
LIMIT 10;

-- Query 3: Calculate total environmental impact (emissions saved)
-- Purpose: Track sustainability metrics
-- Expected: Total emissions and miles saved
SELECT 
    COUNT(DISTINCT ei.ride_id) AS total_rides,
    SUM(ei.riders_count) AS total_riders,
    ROUND(SUM(ei.estimated_emissions_saved), 2) AS total_emissions_saved_kg,
    ROUND(SUM(ei.miles_saved), 2) AS total_miles_saved,
    ROUND(AVG(ei.estimated_emissions_saved), 2) AS avg_emissions_per_ride
FROM EnvironmentalImpact ei
JOIN Rides r ON ei.ride_id = r.ride_id
WHERE r.status = 'completed';

-- Query 4: Find users who have both driven and ridden
-- Purpose: Identify active community members
-- Expected: List of users with both driver and rider activity
SELECT 
    u.user_id,
    CONCAT(u.first_name, ' ', u.last_name) AS user_name,
    u.user_type,
    COUNT(DISTINCT d.ride_id) AS rides_driven,
    COUNT(DISTINCT b.ride_id) AS rides_taken
FROM Users u
LEFT JOIN Rides d ON u.user_id = d.driver_id
LEFT JOIN RideBookings b ON u.user_id = b.rider_id
GROUP BY u.user_id, u.first_name, u.last_name, u.user_type
HAVING rides_driven > 0 AND rides_taken > 0
ORDER BY (rides_driven + rides_taken) DESC;

-- Query 5: Find most popular routes
-- Purpose: Identify high-demand routes for planning
-- Expected: Routes sorted by number of rides
SELECT 
    rt.route_id,
    rt.route_name,
    l1.location_name AS pickup_location,
    l2.location_name AS dropoff_location,
    COUNT(r.ride_id) AS total_rides,
    SUM(r.max_seats - r.available_seats) AS total_seats_used,
    ROUND(AVG(rt.distance_miles), 2) AS avg_distance
FROM Routes rt
JOIN Locations l1 ON rt.pickup_location_id = l1.location_id
JOIN Locations l2 ON rt.dropoff_location_id = l2.location_id
LEFT JOIN Rides r ON rt.route_id = r.route_id
GROUP BY rt.route_id, rt.route_name, l1.location_name, l2.location_name
ORDER BY total_rides DESC
LIMIT 10;

-- Query 6: Find rides with pending bookings
-- Purpose: Help drivers see booking requests
-- Expected: List of rides with pending booking details
SELECT 
    r.ride_id,
    CONCAT(u.first_name, ' ', u.last_name) AS driver_name,
    l1.location_name AS pickup,
    l2.location_name AS dropoff,
    r.ride_date,
    r.departure_time,
    COUNT(b.booking_id) AS pending_bookings,
    SUM(b.seats_requested) AS seats_requested
FROM Rides r
JOIN Users u ON r.driver_id = u.user_id
JOIN Routes rt ON r.route_id = rt.route_id
JOIN Locations l1 ON rt.pickup_location_id = l1.location_id
JOIN Locations l2 ON rt.dropoff_location_id = l2.location_id
LEFT JOIN RideBookings b ON r.ride_id = b.ride_id AND b.booking_status = 'pending'
WHERE r.status = 'scheduled'
GROUP BY r.ride_id, u.first_name, u.last_name, l1.location_name, l2.location_name, r.ride_date, r.departure_time
HAVING pending_bookings > 0
ORDER BY r.ride_date, r.departure_time;

-- Query 7: Find users who need to complete their profile (missing phone)
-- Purpose: Identify incomplete user profiles
-- Expected: List of users without phone numbers
SELECT 
    user_id,
    CONCAT(first_name, ' ', last_name) AS user_name,
    email,
    user_type,
    registration_date
FROM Users
WHERE phone IS NULL
ORDER BY registration_date DESC;

-- Query 8: Calculate ride statistics by user type
-- Purpose: Understand usage patterns by user category
-- Expected: Statistics grouped by student/faculty/staff
SELECT 
    u.user_type,
    COUNT(DISTINCT r.ride_id) AS total_rides_offered,
    COUNT(DISTINCT b.ride_id) AS total_rides_taken,
    COUNT(DISTINCT CASE WHEN r.status = 'completed' THEN r.ride_id END) AS completed_rides,
    ROUND(AVG(CASE WHEN r.ride_id IS NOT NULL THEN r.max_seats END), 2) AS avg_vehicle_capacity
FROM Users u
LEFT JOIN Rides r ON u.user_id = r.driver_id
LEFT JOIN RideBookings b ON u.user_id = b.rider_id
GROUP BY u.user_type
ORDER BY u.user_type;

-- Query 9: Find upcoming rides for a specific user
-- Purpose: Show user their scheduled rides
-- Expected: List of upcoming rides (as driver or rider)
SELECT 
    r.ride_id,
    CASE 
        WHEN r.driver_id = 1 THEN 'Driver'
        ELSE 'Rider'
    END AS role,
    l1.location_name AS pickup,
    l2.location_name AS dropoff,
    r.ride_date,
    r.departure_time,
    r.status,
    b.booking_status
FROM Rides r
JOIN Routes rt ON r.route_id = rt.route_id
JOIN Locations l1 ON rt.pickup_location_id = l1.location_id
JOIN Locations l2 ON rt.dropoff_location_id = l2.location_id
LEFT JOIN RideBookings b ON r.ride_id = b.ride_id AND b.rider_id = 1
WHERE (r.driver_id = 1 OR b.rider_id = 1)
  AND r.ride_date >= CURRENT_DATE
  AND r.status IN ('scheduled', 'in_progress')
ORDER BY r.ride_date, r.departure_time;

-- Query 10: Find vehicles that need verification
-- Purpose: Identify unverified vehicles for admin review
-- Expected: List of vehicles pending verification
SELECT 
    v.vehicle_id,
    CONCAT(u.first_name, ' ', u.last_name) AS owner_name,
    u.email AS owner_email,
    CONCAT(v.year, ' ', v.make, ' ', v.model) AS vehicle_info,
    v.color,
    v.license_plate,
    v.capacity,
    v.registration_date,
    COUNT(r.ride_id) AS rides_using_vehicle
FROM Vehicles v
JOIN Users u ON v.owner_id = u.user_id
LEFT JOIN Rides r ON v.vehicle_id = r.vehicle_id
WHERE v.is_verified = FALSE
GROUP BY v.vehicle_id, u.first_name, u.last_name, u.email, v.year, v.make, v.model, v.color, v.license_plate, v.capacity, v.registration_date
ORDER BY v.registration_date DESC;

