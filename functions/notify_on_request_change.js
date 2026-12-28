// Member 4 (Task 4) | Screens 2, 9, 15–16 | Firebase p. 11
const { onDocumentWritten } = require('firebase-functions/v2/firestore');
const { getFirestore } = require('firebase-admin/firestore');
const { getMessaging } = require('firebase-admin/messaging');

function plan(before, after)
{
if (!after || before?.status === after.status) return [];
const customer = { role: 'customer', uid: after.customerId };
const managers = { role: 'manager' };
const mechanic = { role: 'mechanic', uid: after.mechanicId };
if (!before && after.status === 'new')
    return [{ ...managers, body: 'A new service request is ready for review.' }];
if (before?.status === 'new' && after.status === 'assigned')
    return [
    { ...customer, body: 'A mechanic has been assigned to your request.' },
    { ...mechanic, body: 'A new job has been assigned to you.' },
    ];
if ((before?.status === 'assigned' && after.status === 'in_progress') ||
    (before?.status === 'in_progress' && after.status === 'completed'))
{
    const body = after.status === 'completed' ? 'Service completed.' : 'Service started.';
    return [{ ...customer, body }, { ...managers, body }];
}
return [];
}

async function notify(event, db, messaging)
{
const before = event.data?.before.data();
const after = event.data?.after.data();
const users = db.collection('users');
const seen = new Set();
for (const target of plan(before, after))
{
    let profiles;
    if (target.role === 'manager')
    profiles = (await users.where('role', '==', 'manager').get()).docs;
    else if (typeof target.uid === 'string' && target.uid && !target.uid.includes('/'))
    profiles = [await users.doc(target.uid).get()];
    else continue;

    const tokens = [];
    for (const profile of profiles)
    {
    const user = profile.data();
    if (user?.role !== target.role || user.active !== true ||
        user.notificationsOn === false) continue;
    const devices = await profile.ref.collection('devices').get();
    for (const device of devices.docs)
    {
        const token = device.get('token');
        if (typeof token !== 'string' || !token.trim() || seen.has(token)) continue;
        seen.add(token);
        tokens.push(token);
    }
    }

    for (let i = 0; i < tokens.length; i += 500)
    {
    const batch = tokens.slice(i, i + 500);
    if (process.env.FUNCTIONS_EMULATOR === 'true')
    {
        console.info('FCM preview only', after.status, target.role, batch.length);
        continue;
    }
    const result = await messaging.sendEachForMulticast({
        tokens: batch,
        notification: { title: 'Torque Auto Care', body: target.body },
        data: { requestId: event.params.requestId, status: after.status, eventId: event.id },
    });
    if (result.failureCount)
        console.warn('Failed FCM deliveries', result.failureCount, event.id);
    }
}
}

exports.plan = plan;
exports.notify = notify;
exports.notifyOnRequestChange = onDocumentWritten('requests/{requestId}',
event => notify(event, getFirestore(), getMessaging()));