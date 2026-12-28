// Yousef (Task 1) | Screen 21 | Widgets p. 32 | Firebase p. 11 | Set the customer role after registration.
const { onDocumentCreated } =
    require('firebase-functions/v2/firestore');

const { getAuth } = require('firebase-admin/auth');

// Assign Customer Role
exports.setCustomerRole = onDocumentCreated(
    'users/{uid}',
    async (event) =>
    {
        // Get customer information
        const profile = event.data?.data();

        // Check customer account
        if(profile?.role !== 'customer' ||
            profile.active !== true)
        {
            return;
        }

        // Get user ID
        const uid = event.params.uid;

        // Firebase Authentication
        const auth = getAuth();

        const user = await auth.getUser(uid);

        // Get existing claims
        const claims = user.customClaims ?? {};

        // Protect existing roles
        if(user.disabled || claims.role != null)
        {
            return;
        }

        // Assign customer role
        await auth.setCustomUserClaims(uid,
        {
            ...claims,
            role: 'customer',
        });

        console.log('Customer role assigned:', uid);
    }
);