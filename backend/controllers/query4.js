// Query 4 Controller - Direct HTML Pattern
// Find users who have both driven and ridden (using Phase II Oracle schema)
const { executeQuery } = require('../dbConfig');

module.exports = async (req, res) => {
  try {
    const query = `
      SELECT 
        u.user_id,
        u.full_name AS user_name,
        u.role,
        COUNT(DISTINCT o.offer_id) AS rides_driven,
        COUNT(DISTINCT r.request_id) AS rides_taken
      FROM Users u
      LEFT JOIN RideOffers o ON u.user_id = o.driver_id
      LEFT JOIN RideRequests r ON u.user_id = r.rider_id
      GROUP BY u.user_id, u.full_name, u.role
      HAVING COUNT(DISTINCT o.offer_id) > 0 AND COUNT(DISTINCT r.request_id) > 0
      ORDER BY (COUNT(DISTINCT o.offer_id) + COUNT(DISTINCT r.request_id)) DESC
    `;

    const rows = await executeQuery(query);

    let html = `
      <div class="card mt-4">
        <div class="card-header bg-warning text-dark">
          <h4>Active Community Members</h4>
        </div>
        <div class="card-body">
    `;

    if (rows.length === 0) {
      html += `
        <div class="alert alert-info">
          <p>No active users found who have both driven and taken rides.</p>
        </div>
      `;
    } else {
      html += `
        <p class="text-muted">Found ${rows.length} active community member(s)</p>
        <div class="table-responsive">
          <table class="table table-striped table-hover">
            <thead>
              <tr>
                <th>User Name</th>
                <th>User Type</th>
                <th>Rides Driven</th>
                <th>Rides Taken</th>
                <th>Total Activity</th>
              </tr>
            </thead>
            <tbody>
      `;

      rows.forEach(user => {
        const totalActivity = parseInt(user.rides_driven) + parseInt(user.rides_taken);
        html += `
          <tr>
            <td><strong>${user.user_name}</strong></td>
            <td><span class="badge bg-info">${user.role}</span></td>
            <td><span class="badge bg-primary">${user.rides_driven}</span></td>
            <td><span class="badge bg-success">${user.rides_taken}</span></td>
            <td><strong>${totalActivity}</strong></td>
          </tr>
        `;
      });

      html += `
            </tbody>
          </table>
        </div>
      `;
    }

    html += `
          <div class="mt-3">
            <a href="/query4.html" class="btn btn-warning">Refresh</a>
            <a href="/index.html" class="btn btn-secondary">Back to Home</a>
          </div>
        </div>
      </div>
    `;

    res.send(html);
  } catch (error) {
    console.error('Query 4 Error:', error);
    const errorMsg = error.message || 'An error occurred while retrieving active users.';
    res.status(500).send(`
      <div class="alert alert-danger">
        <h4>Database Error</h4>
        <p><strong>Error:</strong> ${errorMsg}</p>
        <p><small>Make sure your Oracle database is configured correctly in backend/dbConfig.js and that you've loaded the Phase II schema.</small></p>
        <a href="/query4.html" class="btn btn-secondary">Try Again</a>
        <a href="/index.html" class="btn btn-primary">Back to Home</a>
      </div>
    `);
  }
};

