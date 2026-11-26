
require('dotenv').config();

const {
  router: bookingRoutes,
  expirePendingBookings,
} = require('./routes/bookingRoutes');
const authRoutes = require('./routes/authRoutes');
const seatRoutes = require('./routes/seatRoutes');
const express = require('express');
const cors = require('cors');
const connectDB = require('./config/db');

const app = express();
const PORT = process.env.PORT || 3000;

// Middleware
app.use(cors());
app.use(express.json());

// Test route
app.get('/', (req, res) => {
  res.json({
    message: 'Smart Library Backend is running!',
  });
});

// Health check route
app.get('/api/health', (req, res) => {
  res.json({
    success: true,
    message: 'Server is healthy',
  });
});

// Connect to MongoDB before starting the server

async function startServer() {
  await connectDB();

  // Check for expired reservations every 10 seconds.
  const expiryTimer = setInterval(() => {
    expirePendingBookings().catch((error) => {
      console.error('Reservation expiry check failed:', error.message);
    });
  }, 10_000);

  expiryTimer.unref();

  // Release overdue reservations after a server restart.
  await expirePendingBookings();

  app.listen(PORT, '0.0.0.0', () => {
    console.log(`Smart Library backend running on port ${PORT}`);
    console.log('Reservation expiry checks enabled');
  });
}


app.use('/api/auth', authRoutes);
app.use('/api/seats', seatRoutes);
app.use('/api/bookings', bookingRoutes);
startServer();
