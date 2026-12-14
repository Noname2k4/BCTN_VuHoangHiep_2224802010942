const test = require('node:test');
const assert = require('node:assert/strict');
const fs = require('node:fs');
const vm = require('node:vm');
function setup() {
  const sent = [], deleted = [];
  let role = 'mod';
  const db = {
    recursiveDelete: async ref => deleted.push(ref.id),
    collection: name => ({
      doc: id => ({id, get: async () => ({exists: true, data: () => ({role, isActive: true})})}),
      where: () => ({limit: () => ({get: async () => ({empty: true, docs: []})})}),
    }),
  };
  const context = {exports: {}, require: name => {
    if (name.includes('v2/firestore')) return {onDocumentCreated: (_, fn) => fn, onDocumentDeleted: (_, fn) => fn};
    if (name.endsWith('/app')) return {initializeApp() {}};
    if (name.endsWith('/firestore')) return {getFirestore: () => db};
    return {getMessaging: () => ({send: async message => sent.push(message)})};
  }};
  vm.runInNewContext(fs.readFileSync(__dirname + '/index.js', 'utf8'), context);
  return {...context.exports, sent, deleted, setRole: value => role = value};
}
test('visible admin/mod article broadcasts to the common topic', async () => {
  const app = setup();
  for (const role of ['admin', 'mod']) {
    app.setRole(role);
    await app.notifyNewArticle({params: {articleId: 'a'}, data: {data: () => ({authorId: 'u', title: 'Title'})}});
  }
  assert.equal(app.sent.length, 2);
  assert.equal(app.sent[0].topic, 'new_articles');
});
test('hidden articles and normal users do not broadcast', async () => {
  const app = setup();
  await app.notifyNewArticle({params: {articleId: 'a'}, data: {data: () => ({authorId: 'u', isVisible: false})}});
  app.setRole('user');
  await app.notifyNewArticle({params: {articleId: 'a'}, data: {data: () => ({authorId: 'u'})}});
  assert.equal(app.sent.length, 0);
});
test('deletion recursively removes article subtree', async () => {
  const app = setup();
  await app.cleanDeletedArticle({params: {articleId: 'a'}});
  assert.deepEqual(app.deleted, ['a']);
});
