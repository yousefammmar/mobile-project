// Member 3 (Task 3) | Screen 12 | Firebase p. 11
const { onCall, HttpsError } = require('firebase-functions/v2/https');
const { getAuth } = require('firebase-admin/auth');
const { getFirestore, FieldValue } = require('firebase-admin/firestore');

async function provision(request, auth, db)
{
    const caller = request.auth;
    if (!caller) throw new HttpsError('unauthenticated', 'Sign in first.');
    if (caller.token.role !== 'manager')
    throw new HttpsError('permission-denied', 'Manager access required.');

    const manager = (await db.collection('users').doc(caller.uid).get()).data();
    const account = await auth.getUser(caller.uid);
    if (manager?.role !== 'manager' || manager.active !== true ||
        account.disabled || account.customClaims?.role !== 'manager')
    throw new HttpsError('permission-denied', 'Active manager access required.');

    const data = request.data ?? {};
    const clean = value => typeof value === 'string' ? value.trim() : '';
    const fullName = clean(data.fullName).replace(/\s+/g, ' ');
    const email = clean(data.email);
    const phone = clean(data.phone).replace(/[\s()-]/g, '');
    const password = data.password;
    if (!fullName || fullName.length > 128 || !email ||
        !/^\+[1-9]\d{7,14}$/.test(phone) ||
        typeof password !== 'string' || password.length < 8 || password.length > 128)
    throw new HttpsError('invalid-argument',
        'Provide fullName, email, international phone and an 8–128 character password.');

    const words = fullName.split(' ');
    const initials = (Array.from(words[0])[0] +
    (words.length > 1 ? Array.from(words.at(-1))[0] : '')).toUpperCase();

  // Keep sign-in disabled until both the claim and profile exist.
    let user;
    try
    {
        user = await auth.createUser({ email, password, displayName: fullName, disabled: true });
    }
    catch (error)
    {
        if (error.code === 'auth/email-already-exists')
        throw new HttpsError('already-exists', 'This email already has an account.');
        if (['auth/invalid-email', 'auth/invalid-password'].includes(error.code))
        throw new HttpsError('invalid-argument', 'Check the email and password.');
        throw new HttpsError('internal', 'Could not create the account.');
    }

    const ref = db.collection('users').doc(user.uid);
    let written = false;
    try
    {
        await auth.setCustomUserClaims(user.uid, { role: 'mechanic' });
        await ref.create({
        fullName, email: user.email, phone, initials, role: 'mechanic',
        active: true, offUntil: null, navigationApp: 'google_maps',
        notificationsOn: true, createdAt: FieldValue.serverTimestamp(),
        });
        written = true;
        await auth.updateUser(user.uid, { disabled: false });
        return { uid: user.uid };
    }
    catch (error)
    {
        const cleanup = [auth.deleteUser(user.uid)];
        if (written) cleanup.push(ref.delete());
        const results = await Promise.allSettled(cleanup);
        if (results.some(result => result.status === 'rejected'))
        console.error('Review incomplete mechanic setup for UID', user.uid);
        throw new HttpsError('internal', 'Mechanic setup failed. Check the account before retrying.');
    }
}

exports.provision = provision;
exports.createMechanic = onCall(request => provision(request, getAuth(), getFirestore()));