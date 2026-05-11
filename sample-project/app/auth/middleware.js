const jwt = require('jsonwebtoken');

// SAST may flag the hardcoded fallback string as a weak secret.
// In production: JWT_SECRET must be set in GitLab CI/CD Variables, never in source.
const SECRET = process.env.JWT_SECRET || 'default-secret-change-in-production';

function verifyToken(req, res, next) {
  const authHeader = req.headers.authorization;
  const token = authHeader && authHeader.split(' ')[1];

  if (!token) {
    return res.status(401).json({ error: 'No token provided' });
  }

  try {
    const decoded = jwt.verify(token, SECRET);
    req.user = decoded;
    next();
  } catch (err) {
    return res.status(401).json({ error: 'Invalid or expired token' });
  }
}

function generateToken(user) {
  return jwt.sign(
    { id: user.id, username: user.username, role: user.role },
    SECRET,
    { expiresIn: '1h' }
  );
}

module.exports = { verifyToken, generateToken };
