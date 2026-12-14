# Article lifecycle and push notifications

Deploy with `firebase deploy --only functions` after selecting the intended Firebase project. Cloud Functions requires the Blaze plan. The app subscribes opted-in installations to `new_articles`, regardless of account role. Preferences are per device. Configure APNs credentials and Push Notifications capability for iOS before testing on an iPhone.

`notifyNewArticle` sends on creation of a visible article by an active admin/mod (authorId). Editing or unhiding does not send another notification. Foreground messages appear as an in-app banner. FCM delivery is best effort; Firestore events may be delivered more than once.

`cleanDeletedArticle` recursively removes article subcollections and deletes matching favorites and reading_history in chunks. This runs asynchronously after deletion, with retries. Hiding changes only visibility; saved records and comments remain and reappear when visible. Saved vocabulary is independent of articles and has no articleId, so it is preserved.

Merge the email-immutability update in ../firestore.users.rules.example into deployed rules; the example is not a complete replacement for your existing rules. App UI and ViewModel no longer update email. Disabling email changes directly through Firebase Auth additionally requires a server-side policy; Firestore rules only protect profile documents.

Verify on physical devices: fresh install allow/deny, deny then enable in settings, app restart, foreground/background delivery, admin and mod publishing, user/admin/mod recipients, hide/unhide saved articles and history, delete article with more than 400 related records. The backend must be deployed before deletion cleanup or push works.
