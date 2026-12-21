// Member 3 (Task 3) | Screen 12 | Widgets p. 23 | Firebase p. 11 | Create a mechanic account from the manager Team page.

const { onCall, HttpsError } = require('firebase-functions/v2/https');
const { getAuth } = require('firebase-admin/auth');
const { getFirestore, FieldValue } = require('firebase-admin/firestore');
