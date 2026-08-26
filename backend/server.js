const express = require('express');
const cors = require('cors');

require('dotenv').config();

const authRoutes =
  require('./routes/authRoutes');

const farmerRoutes =
  require('./routes/farmerRoutes');

const adminFarmerRoutes =
  require('./routes/adminFarmerRoutes');

const adminCollectorRoutes =
  require('./routes/adminCollectorRoutes');

const app = express();

app.use(cors());

app.use(express.json());

// ==========================================================
// FARMER AUTH
// ==========================================================

app.use(
  '/api/auth',
  authRoutes
);

// ==========================================================
// FARMER PROFILE
// ==========================================================

app.use(
  '/api/farmers',
  farmerRoutes
);

// ==========================================================
// ADMIN FARMER MANAGEMENT
// ==========================================================

app.use(
  '/api/admin/farmers',
  adminFarmerRoutes
);

// ==========================================================
// ADMIN COLLECTOR MANAGEMENT
// ==========================================================

app.use(
  '/api/admin/collectors',
  adminCollectorRoutes
);

// ==========================================================
// SERVER
// ==========================================================

const PORT =
  process.env.PORT || 5000;

app.listen(
  PORT,
  () => {
    console.log(
      `Server running on port ${PORT}`
    );
  }
);