const {onDocumentCreated, onDocumentDeleted} = require('firebase-functions/v2/firestore');
const {initializeApp} = require('firebase-admin/app');
const {getFirestore} = require('firebase-admin/firestore');
const {getMessaging} = require('firebase-admin/messaging');
initializeApp();
const db = getFirestore();

exports.cleanDeletedArticle = onDocumentDeleted({document: 'articles/{articleId}', retry: true}, async event => {
  const id = event.params.articleId;
  // recursiveDelete also removes nested comments and any future subcollections.
  await db.recursiveDelete(db.collection('articles').doc(id));
  for (const collection of ['favorites', 'reading_history']) {
    const query = db.collection(collection).where('articleId', '==', id);
    let snapshot;
    do {
      snapshot = await query.limit(400).get();
      if (snapshot.empty) break;
      const batch = db.batch();
      snapshot.docs.forEach(doc => batch.delete(doc.ref));
      await batch.commit();
    } while (!snapshot.empty);
  }
});

exports.notifyNewArticle = onDocumentCreated('articles/{articleId}', async event => {
  const article = event.data.data();
  if (article.isVisible === false || !article.authorId) return;
  const author = await db.collection('users').doc(article.authorId).get();
  if (!author.exists || author.data().isActive === false ||
      !['admin', 'mod'].includes(String(author.data().role || '').toLowerCase())) return;
  await getMessaging().send({
    topic: 'new_articles',
    notification: {title: 'Có bài viết mới', body: String(article.title || 'Newss').slice(0, 200)},
    data: {articleId: event.params.articleId},
    android: {priority: 'high'},
    apns: {payload: {aps: {sound: 'default'}}},
  });
});
