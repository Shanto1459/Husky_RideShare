// Query 1 Controller - Direct HTML Pattern
// Find available rides from a specific location to campus (Oracle)
const { executeQuery } = require('../dbConfig');

module.exports = async (req, res) => {
  try {
    const { pickup, dropoff, rideDate } = req.body;

    if (!pickup || !dropoff || !rideDate) {
      return res.status(400).send(`
        <div class="alert alert-danger">
          <h4>Error</h4>
          <p>Please provide all required fields: pickup location, dropoff location, and ride date.</p>
          <a href="/query1.html" class="btn btn-secondary">Try Again</a>
        </div>
      `);
    }

    const query = `
      SELECT 
        o.offer_id AS ride_id,
        u.full_name AS driver_name,
        u.uw_email AS driver_email,
        o.start_zone AS pickup,
        o.end_zone AS dropoff,
        TO_CHAR(o.start_time, 'HH24:MI:SS') AS departure_time,
        o.seats_available AS available_seats,
        v.make,
        v.model,
        v.color
      FROM RideOffers o
      JOIN Users u ON o.driver_id = u.user_id
      JOIN Vehicles v ON o.vehicle_id = v.vehicle_id
      WHERE o.start_zone = :pickup
        AND o.end_zone = :dropoff
        AND TRUNC(o.start_time) = TO_DATE(:rideDate, 'YYYY-MM-DD')
        AND o.seats_available > 0
      ORDER BY o.start_time
    `;

    const rows = await executeQuery(query, { pickup, dropoff, rideDate });

    let html = `
      <div class="card mt-4">
        <div class="card-header bg-primary text-white">
          <h4>Available Rides</h4>
        </div>
        <div class="card-body">
    `;

    if (rows.length === 0) {
      html += `
        <div class="alert alert-info">
          <p>No available rides found for the selected route and date.</p>
          <a href="/query1.html" class="btn btn-primary">Search Again</a>
        </div>
      `;
    } else {
      html += `
        <p class="text-muted">Found ${rows.length} available ride(s)</p>
        <div class="table-responsive">
          <table class="table table-striped table-hover">
            <thead>
              <tr>
                <th>Driver Name</th>
                <th>Pickup</th>
                <th>Dropoff</th>
                <th>Departure Time</th>
                <th>Available Seats</th>
                <th>Vehicle</th>
                <th>Contact</th>
              </tr>
            </thead>
            <tbody>
      `;

      rows.forEach(ride => {
        html += `
          <tr>
            <td><strong>${ride.driver_name}</strong></td>
            <td>${ride.pickup}</td>
            <td>${ride.dropoff}</td>
            <td>${ride.departure_time}</td>
            <td><span class="badge bg-success">${ride.available_seats}</span></td>
            <td>${ride.color} ${ride.make} ${ride.model}</td>
            <td>${ride.driver_email || 'N/A'}</td>
          </tr>
        `;
      });

      html += `
            </tbody>
          </table>
        </div>
        <div class="mt-3">
          <a href="/query1.html" class="btn btn-primary">New Search</a>
          <a href="/index.html" class="btn btn-secondary">Back to Home</a>
        </div>
      `;
    }

    html += `
        </div>
      </div>
    `;

    res.send(html);
  } catch (error) {
    console.error('Query 1 Error:', error);
    const errorMsg = error.message || 'An error occurred while searching for rides.';
    res.status(500).send(`
      <div class="alert alert-danger">
        <h4>Database Error</h4>
        <p><strong>Error:</strong> ${errorMsg}</p>
        <p><small>Make sure your Oracle database is configured correctly in backend/dbConfig.js and that you've loaded the Phase II schema.</small></p>
        <a href="/query1.html" class="btn btn-secondary">Try Again</a>
        <a href="/index.html" class="btn btn-primary">Back to Home</a>
      </div>
    `);
  }
};

