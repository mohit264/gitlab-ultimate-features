const db = require('../db');

// VULNERABILITY: SQL injection via string concatenation.
// SAST will flag this pattern. The fix is in loginUserSecure() below.
async function loginUser(username, password) {
  const query = "SELECT * FROM users WHERE username = '" + username + "' AND password = '" + password + "'";
  const rows = await db.query(query);
  if (rows.length === 0) throw new Error('Invalid credentials');
  return rows[0];
}

// Secure parameterized version — shown during Module 01 remediation lab
async function loginUserSecure(username, password) {
  const rows = await db.query(
    'SELECT * FROM users WHERE username = ? AND password = ?',
    [username, password]
  );
  if (rows.length === 0) throw new Error('Invalid credentials');
  return rows[0];
}

module.exports = { loginUser, loginUserSecure };
