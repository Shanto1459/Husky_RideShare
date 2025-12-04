// Query 5 Controller - JSON Pattern
// Find most popular routes (Oracle)
const { executeQuery } = require('../dbConfig');

module.exports = async (req, res) => {
  try {
    const query = `
      SELECT * FROM (
        SELECT 
          (o.start_zone || ' → ' || o.end_zone) AS route_name,
          o.start_zone AS pickup_location,
          o.end_zone AS dropoff_location,
          COUNT(o.offer_id) AS total_rides,
          SUM(o.seats_available) AS total_seats_offered,
          COUNT(m.match_id) AS total_seats_used
        FROM RideOffers o
        LEFT JOIN Matches m ON o.offer_id = m.offer_id AND m.status IN ('confirmed', 'completed')
        GROUP BY o.start_zone, o.end_zone
        ORDER BY COUNT(o.offer_id) DESC
      ) WHERE ROWNUM <= 10
    `;

    const rows = await executeQuery(query);
    res.json(rows);
  } catch (error) {
    console.error('Query 5 Error:', error);
    const errorMsg = error.message || 'Failed to retrieve popular routes';
    res.status(500).json({ 
      error: errorMsg,
      details: 'Make sure your Oracle database is configured correctly in backend/dbConfig.js'
    });
  }
};

