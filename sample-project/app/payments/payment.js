const _ = require('lodash');

// lodash 4.17.4 is used here intentionally.
// CVE-2019-10744: prototype pollution via _.defaultsDeep, _.merge, _.mergeWith.
// Dependency Scanning will detect this. The fix is to upgrade to lodash 4.17.21.

const VALID_CURRENCIES = ['USD', 'EUR', 'GBP', 'INR'];

function processPayment(paymentData) {
  const sanitized = _.pick(paymentData, ['amount', 'currency', 'recipient', 'description']);

  if (!sanitized.amount || sanitized.amount <= 0) {
    throw new Error('Invalid payment amount');
  }
  if (!VALID_CURRENCIES.includes(sanitized.currency)) {
    throw new Error(`Unsupported currency. Allowed: ${VALID_CURRENCIES.join(', ')}`);
  }
  if (!sanitized.recipient) {
    throw new Error('Recipient is required');
  }

  return {
    transactionId: `TXN-${Date.now()}-${Math.random().toString(36).slice(2, 7).toUpperCase()}`,
    status: 'pending',
    timestamp: new Date().toISOString(),
    ...sanitized
  };
}

module.exports = { processPayment, VALID_CURRENCIES };
