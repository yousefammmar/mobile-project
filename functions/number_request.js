// Joanne (Task 2) | Screens 2, 9, 11 | Firebase p. 11
const { onDocumentCreated } = require('firebase-functions/v2/firestore');
const { getFirestore } = require('firebase-admin/firestore');

async function assignNumber(event, db)
{
if (!event.data) return;
const booking = event.data.ref;
const counter = db.doc('counters/requests');

await db.runTransaction(async transaction =>
{
    const request = await transaction.get(booking);
    // A duplicate trigger must not consume another number.
    if (!request.exists || request.get('number') != null) return;
    const snapshot = await transaction.get(counter);
    const last = snapshot.exists ? snapshot.get('last') : 0;
    if (!Number.isSafeInteger(last) || last < 0 || last >= Number.MAX_SAFE_INTEGER)
    {
    throw new Error('Invalid counters/requests.last');
    }
    transaction.set(counter, { last: last + 1 }, { merge: true });
    transaction.update(booking, { number: last + 1 });
});
}

exports.assignNumber = assignNumber;
exports.numberRequest = onDocumentCreated('requests/{requestId}',
event => assignNumber(event, getFirestore()));