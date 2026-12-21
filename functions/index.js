// Yousef (Task 1) | Screens 2, 9, 12, 15–16, 21 | Widgets pp. 12–13, 20, 23, 26–27, 32 | Firebase p. 11 | Firebase Admin setup and Cloud Function entry point. | Shared with Joanne, Member 3, Member 4

const { initializeApp } = require('firebase-admin/app');
const { numberRequest } = require('./number_request');
const { setCustomerRole } = require('./set_customer_role');
const { createMechanic } = require('./create_mechanic');
const { notifyOnRequestChange } = require('./notify_on_request_change');
