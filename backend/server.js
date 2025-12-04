const express = require('express');
const bodyParser = require('body-parser');
const path = require('path');

const app = express();
const PORT = process.env.PORT || 3000;

// Middleware
app.use(bodyParser.urlencoded({ extended: true }));
app.use(bodyParser.json());
app.use(express.static(path.join(__dirname, '../frontend/public')));

// Import controllers
const query1Controller = require('./controllers/query1');
const query2Controller = require('./controllers/query2');
const query3Controller = require('./controllers/query3');
const query4Controller = require('./controllers/query4');
const query5Controller = require('./controllers/query5');
const query6Controller = require('./controllers/query6');

// Routes
app.get('/', (req, res) => {
  res.sendFile(path.join(__dirname, '../frontend/public/index.html'));
});

// Test connection endpoint
app.get('/api/test-connection', async (req, res) => {
  try {
    const { getConnection } = require('./dbConfig');
    const connection = await getConnection();
    const result = await connection.execute('SELECT 1 FROM DUAL');
    await connection.close();
    res.json({ success: true, message: 'Database connection successful!' });
  } catch (error) {
    res.status(500).json({ 
      success: false, 
      error: error.message,
      message: 'Database connection failed. Please check backend/dbConfig.js'
    });
  }
});

// Query routes
app.post('/api/query1', query1Controller);
app.post('/api/query2', query2Controller);
app.post('/api/query3', query3Controller);
app.post('/api/query4', query4Controller);
app.post('/api/query5', query5Controller);
app.post('/api/query6', query6Controller);

// Start server
app.listen(PORT, () => {
  console.log(`Husky Ride Share server running on http://localhost:${PORT}`);
});

