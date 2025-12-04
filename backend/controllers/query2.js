// Query 2 Controller - JSON Pattern
// Find drivers with highest average ratings (Oracle)
const { executeQuery } = require('../dbConfig');

module.exports = async (req, res) => {
  try {
    const query = `
      SELECT * FROM (
        SELECT 
          u.user_id,
          u.full_name AS driver_name,
          u.role,
          COUNT(rat.rating_id) AS total_ratings,
          ROUND(AVG(rat.score), 2) AS avg_rating,
          COUNT(DISTINCT o.offer_id) AS total_rides
        FROM Users u
        LEFT JOIN RideOffers o ON u.user_id = o.driver_id
        LEFT JOIN Ratings rat ON u.user_id = rat.ratee_user_id
        WHERE u.user_id IN (SELECT DISTINCT driver_id FROM RideOffers)
          AND u.role IN ('driver', 'both')
        GROUP BY u.user_id, u.full_name, u.role
        HAVING COUNT(rat.rating_id) > 0
        ORDER BY AVG(rat.score) DESC, COUNT(rat.rating_id) DESC
      ) WHERE ROWNUM <= 10
    `;

    const rows = await executeQuery(query);
    res.json(rows);
  } catch (error) {
    console.error('Query 2 Error:', error);
    const errorMsg = error.message || 'Failed to retrieve driver ratings';
    res.status(500).json({ 
      error: errorMsg,
      details: 'Make sure your Oracle database is configured correctly in backend/dbConfig.js'
    });
  }
};

