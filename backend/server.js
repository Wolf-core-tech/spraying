const express = require('express');
const cors = require('cors');
const morgan = require('morgan');
const dotenv = require('dotenv');
const path = require('path');
const connectDB = require('./config/db');

// Load environment variables
dotenv.config();

// Connect to MongoDB
connectDB();

const app = express();

// Middlewares
app.use(cors());
app.use(express.json());
app.use(morgan('dev'));
app.use('/uploads', express.static(path.join(__dirname, 'uploads')));

// Health check endpoint for Flutter app & MongoDB Compass check
app.get('/api/health', (req, res) => {
  res.json({
    status: 'healthy',
    service: 'Agri-Drone Operations Backend',
    database: 'MongoDB Compass Connected',
    time: new Date().toISOString(),
  });
});

// Routes
app.use('/api/auth', require('./routes/authRoutes'));
app.use('/api/missions', require('./routes/missionRoutes'));
app.use('/api/billing', require('./routes/billingRoutes'));
app.use('/api/uploads', require('./routes/uploadRoutes'));

// 404 handler
app.use((req, res) => {
  res.status(404).json({ error: 'Endpoint not found' });
});

const PORT = process.env.PORT || 5000;

app.listen(PORT, () => {
  console.log(`====================================================`);
  console.log(` Agri-Drone Operations API Server running on port ${PORT}`);
  console.log(` Local URL: http://localhost:${PORT}/api/health`);
  console.log(` Android Emulator URL: http://10.0.2.2:${PORT}/api/health`);
  console.log(` MongoDB Compass Connection: ${process.env.MONGO_URI || 'mongodb://127.0.0.1:27017/agridrone_db'}`);
  console.log(`====================================================`);
});
