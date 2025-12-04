// Query 6 Controller - Transaction Processing (Oracle)
// Book a ride with transaction control (BEGIN, COMMIT, ROLLBACK)
const { getTransactionConnection } = require('../dbConfig');
const oracledb = require('oracledb');

module.exports = async (req, res) => {
  let connection;
  
  try {
    const { rideId, riderId, seatsRequested, simulateError } = req.body;

    // Validation
    if (!rideId || !riderId || !seatsRequested) {
      return res.json({
        success: false,
        error: 'Missing required fields: rideId, riderId, and seatsRequested are required'
      });
    }

    if (seatsRequested < 1 || seatsRequested > 5) {
      return res.json({
        success: false,
        error: 'Seats requested must be between 1 and 5'
      });
    }

    // Get connection for transaction
    connection = await getTransactionConnection();

    // Step 1: Check if offer exists and has enough available seats
    const offerResult = await connection.execute(
      `SELECT offer_id, driver_id, seats_available 
       FROM RideOffers 
       WHERE offer_id = :rideId`,
      { rideId }
    );

    if (offerResult.rows.length === 0) {
      await connection.rollback();
      await connection.close();
      return res.json({
        success: false,
        error: 'Ride offer not found',
        details: 'The offer ID does not exist'
      });
    }

    const offer = offerResult.rows[0];

    // Check if rider is trying to book their own ride
    if (offer.DRIVER_ID === riderId) {
      await connection.rollback();
      await connection.close();
      return res.json({
        success: false,
        error: 'Cannot book your own ride',
        details: 'A driver cannot book a seat in their own ride'
      });
    }

    // Check available seats
    if (offer.SEATS_AVAILABLE < seatsRequested) {
      await connection.rollback();
      await connection.close();
      return res.json({
        success: false,
        error: 'Insufficient available seats',
        details: `Requested ${seatsRequested} seats, but only ${offer.SEATS_AVAILABLE} available`
      });
    }

    // Check if a request exists for this rider (create one if needed for matching)
    const requestResult = await connection.execute(
      `SELECT request_id FROM RideRequests 
       WHERE rider_id = :riderId AND status = 'open' 
       AND ROWNUM = 1`,
      { riderId }
    );

    let requestId;
    if (requestResult.rows.length === 0) {
      // Create a request for matching - get the offer details first
      const offerDetails = await connection.execute(
        `SELECT start_zone, end_zone, start_time FROM RideOffers WHERE offer_id = :rideId`,
        { rideId }
      );
      
      if (offerDetails.rows.length === 0) {
        await connection.rollback();
        await connection.close();
        return res.json({
          success: false,
          error: 'Offer not found',
          details: 'Could not find offer details'
        });
      }
      
      const offer = offerDetails.rows[0];
      const insertResult = await connection.execute(
        `INSERT INTO RideRequests (rider_id, from_zone, to_zone, desired_time, seats_needed, status)
         VALUES (:riderId, :fromZone, :toZone, :desiredTime, :seatsRequested, 'open')
         RETURNING request_id INTO :requestId`,
        {
          riderId,
          fromZone: offer.START_ZONE,
          toZone: offer.END_ZONE,
          desiredTime: offer.START_TIME,
          seatsRequested,
          requestId: { type: oracledb.NUMBER, dir: oracledb.BIND_OUT }
        }
      );
      requestId = insertResult.outBinds.requestId[0];
    } else {
      requestId = requestResult.rows[0].REQUEST_ID;
    }

    // Simulate error if requested (for testing rollback)
    if (simulateError) {
      throw new Error('Simulated transaction failure for testing rollback');
    }

    // Step 2: Create match record (use MERGE for Oracle)
    const matchResult = await connection.execute(
      `MERGE INTO Matches m
       USING (SELECT :offerId AS offer_id, :requestId AS request_id FROM DUAL) src
       ON (m.offer_id = src.offer_id AND m.request_id = src.request_id)
       WHEN MATCHED THEN UPDATE SET m.status = 'confirmed'
       WHEN NOT MATCHED THEN INSERT (offer_id, request_id, status) 
       VALUES (src.offer_id, src.request_id, 'confirmed')`,
      { offerId: rideId, requestId }
    );

    // Step 3: Update available seats in the offer
    const newAvailableSeats = offer.SEATS_AVAILABLE - seatsRequested;
    await connection.execute(
      `UPDATE RideOffers 
       SET seats_available = :newSeats 
       WHERE offer_id = :rideId`,
      { newSeats: newAvailableSeats, rideId }
    );

    // Commit transaction
    await connection.commit();

    // Get the match_id that was created/updated
    const matchCheck = await connection.execute(
      `SELECT match_id FROM Matches WHERE offer_id = :offerId AND request_id = :requestId`,
      { offerId: rideId, requestId }
    );
    const matchId = matchCheck.rows.length > 0 ? matchCheck.rows[0].MATCH_ID : null;

    res.json({
      success: true,
      matchId: matchId,
      requestId: requestId,
      offerId: rideId,
      riderId: riderId,
      seatsRequested: seatsRequested,
      remainingSeats: newAvailableSeats,
      message: 'Match created successfully and seats updated'
    });

  } catch (error) {
    // Rollback transaction on any error
    if (connection) {
      try {
        await connection.rollback();
        await connection.close();
      } catch (rollbackErr) {
        console.error('Rollback error:', rollbackErr);
      }
    }
    
    console.error('Transaction Error:', error);
    
    res.json({
      success: false,
      error: error.message || 'Transaction failed',
      details: simulateError 
        ? 'This was a simulated error to demonstrate rollback functionality'
        : 'All changes have been rolled back. Please try again.'
    });
  } finally {
    // Close connection if still open
    if (connection) {
      try {
        await connection.close();
      } catch (closeErr) {
        console.error('Error closing connection:', closeErr);
      }
    }
  }
};

