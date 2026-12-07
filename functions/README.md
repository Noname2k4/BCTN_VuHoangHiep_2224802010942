# User management

The app now deletes only users/{uid} in Firestore. Firebase Authentication accounts remain. Existing emails cannot be registered again while Auth accounts exist.

Cloud Functions is no longer called or configured. No backend deployment or Blaze upgrade is required for this flow. Remaining npm files are unused.

Admins can delete user/Mod profiles, but cannot delete admin profiles. Mods cannot manage users.

If the previous rules blocked deletion, merge the users block from ../firestore.users.rules.example into your existing Firebase Console rules. Preserve rules for other collections.
