// Member 4 (Task 4) | Screens 2, 9, 15–16 | Widgets pp. 12–13, 20, 26–27 | Firebase p. 11 | Notify users when a booking is created, assigned, started or completed. | Shared with Joanne, Member 3

const { onDocumentWritten } = require('firebase-functions/v2/firestore');
const { getFirestore } = require('firebase-admin/firestore');
const { getMessaging } = require('firebase-admin/messaging');
