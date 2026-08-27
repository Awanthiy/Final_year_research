const jwt = require('jsonwebtoken');

const authenticateUser = (req, res, next) => {
  const authHeader = req.headers.authorization;

  // =========================================================
  // CHECK AUTHORIZATION HEADER
  // =========================================================

  if (!authHeader || !authHeader.startsWith('Bearer ')) {
    return res.status(401).json({
      success: false,
      message: 'Authentication token is required',
    });
  }

  // =========================================================
  // GET TOKEN
  // =========================================================

  const token = authHeader.split(' ')[1];

  if (!token) {
    return res.status(401).json({
      success: false,
      message: 'Authentication token is required',
    });
  }

  // =========================================================
  // VERIFY TOKEN
  // =========================================================

  try {
    const decoded = jwt.verify(
      token,
      process.env.JWT_SECRET
    );

    // =======================================================
    // SAVE USER INFORMATION
    // =======================================================

    req.user = {
      id: decoded.id,
      role: decoded.role,
    };

    next();
  } catch (error) {
    console.error(
      'AUTHENTICATION ERROR:',
      error.message
    );

    return res.status(401).json({
      success: false,
      message: 'Invalid or expired token',
    });
  }
};

module.exports = authenticateUser;