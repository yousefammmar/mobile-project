// Yousef (Task 1) | Screens 2, 9, 12, 15–16, 21 | Widgets pp. 12–13, 20, 23, 26–27, 32 | Firebase p. 11 | Firebase Admin setup and Cloud Function entry point. | Shared with Joanne, Member 3, Member 4

const { initializeApp } = require('firebase-admin/app');

// Initialize Firebase
initializeApp();

// Customer Role
const { setCustomerRole } =
    require('./set_customer_role');

// Export Functions
exports.setCustomerRole = setCustomerRole;

// Other team functions will be connected
// when their implementations are ready.