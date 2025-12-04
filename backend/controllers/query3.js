// Query 3 Controller - JSON Pattern
// Calculate total environmental impact (Oracle)
const { executeQuery } = require('../dbConfig');

module.exports = async (req, res) => {
  try {
    const query = `
      SELECT 
        COUNT(DISTINCT m.match_id) AS total_rides,
        COUNT(DISTINCT m.request_id) AS total_riders,
        ROUND(COUNT(DISTINCT m.match_id) * 5.2, 2) AS total_emissions_saved_kg,
        ROUND(COUNT(DISTINCT m.match_id) * 12.5, 2) AS total_miles_saved,
        ROUND(5.2, 2) AS avg_emissions_per_ride
      FROM Matches m
      WHERE m.status IN ('confirmed', 'completed')
    `;

    const rows = await executeQuery(query);
    res.json(rows);
  } catch (error) {
    console.error('Query 3 Error:', error);
    const errorMsg = error.message || 'Failed to retrieve environmental impact statistics';
    res.status(500).json({ 
      error: errorMsg,
      details: 'Make sure your Oracle database is configured correctly in backend/dbConfig.js'
    });
  }
};

