// Exercises role boundaries and account management using temporary records only.
require('dotenv').config({ path: require('node:path').resolve(__dirname, '../.env') });
const assert = require('node:assert/strict');
const crypto = require('node:crypto');
const mongoose = require('mongoose');
const base = 'http://127.0.0.1:3000/api';
const createdUsers = [];
let createdWord;

async function call(path, token, method = 'GET', body, expected = 200) {
  const response = await fetch(base + path, { method, headers: { ...(token ? { Authorization: `Bearer ${token}` } : {}), ...(body ? { 'Content-Type': 'application/json' } : {}) }, body: body ? JSON.stringify(body) : undefined });
  const data = response.status === 204 ? null : await response.json();
  assert.equal(response.status, expected, `${method} ${path}: ${JSON.stringify(data)}`);
  return data;
}

async function main() {
  const password = process.env.ADMIN_SMOKE_PASSWORD;
  assert.ok(password, 'Set ADMIN_SMOKE_PASSWORD before running this script.');
  const suffix = crypto.randomBytes(6).toString('hex');
  const initialPassword = crypto.randomBytes(12).toString('base64url');
  const nextPassword = crypto.randomBytes(12).toString('base64url');
  try {
    const admin = await call('/admin/auth/login', null, 'POST', { username: process.env.ADMIN_SMOKE_USERNAME || 'admin', password });
    const token = admin.token;
    const learner = await call('/auth/register', null, 'POST', { username: `role_${suffix}`, full_name: 'Temporary role test', password: initialPassword, role: 'admin' }, 201);
    createdUsers.push(learner.user.id);
    assert.equal(learner.user.role, 'user', 'Public registration must not assign admin rights');
    await call('/admin/auth/login', null, 'POST', { username: learner.user.username, password: initialPassword }, 403);
    for (const path of ['/admin/dashboard', '/admin/users', '/admin/vocabularies', '/admin/quiz-sessions', '/admin/recognitions', '/admin/system-health']) {
      await call(path, learner.token, 'GET', undefined, 403);
      await call(path, null, 'GET', undefined, 401);
    }
    const managed = await call('/admin/users', token, 'POST', { username: `managed_${suffix}`, full_name: 'Temporary managed user', password: initialPassword, role: 'user' }, 201);
    createdUsers.push(managed._id);
    assert.equal(managed.password_hash, undefined);
    await call('/admin/users', learner.token, 'POST', { username: `denied_${suffix}`, full_name: 'Denied', password: initialPassword }, 403);
    const oldSession = await call('/auth/login', null, 'POST', { username: managed.username, password: initialPassword });
    await call(`/admin/users/${managed._id}`, token, 'PATCH', { is_active: false });
    await call('/auth/profile', oldSession.token, 'GET', undefined, 403);
    await call('/auth/login', null, 'POST', { username: managed.username, password: initialPassword }, 403);
    await call(`/admin/users/${managed._id}`, token, 'PATCH', { is_active: true, full_name: 'Managed user edited' });
    await call('/auth/profile', oldSession.token, 'GET', undefined, 401);
    const newSession = await call('/auth/login', null, 'POST', { username: managed.username, password: initialPassword });
    await call(`/admin/users/${managed._id}/reset-password`, token, 'POST', { password: nextPassword });
    await call('/auth/profile', newSession.token, 'GET', undefined, 401);
    await call('/auth/login', null, 'POST', { username: managed.username, password: initialPassword }, 401);
    await call('/auth/login', null, 'POST', { username: managed.username, password: nextPassword });
    await call(`/admin/users/${managed._id}`, token, 'PATCH', { role: 'admin' });
    const promoted = await call('/admin/auth/login', null, 'POST', { username: managed.username, password: nextPassword });
    await call('/admin/dashboard', promoted.token);
    await call(`/admin/users/${managed._id}`, token, 'PATCH', { role: 'user' });
    await call('/admin/dashboard', promoted.token, 'GET', undefined, 403);
    await call(`/admin/users/${admin.user.id}`, token, 'PATCH', { is_active: false }, 409);
    await call(`/admin/users/${admin.user.id}`, token, 'PATCH', { role: 'user' }, 409);
    const detail = await call(`/admin/users/${managed._id}`, token);
    assert.equal(detail.user.full_name, 'Managed user edited');
    assert.equal(detail.user.password_hash, undefined);
    assert.equal(detail.user.session_version, undefined);
    await call('/admin/users/not-an-id', token, 'GET', undefined, 400);
    await call('/admin/users?search=%5B', token);
    const word = await call('/admin/vocabularies', token, 'POST', { label: `test_${suffix}`, word: 'test word', meaning_vi: 'Từ kiểm thử' }, 201);
    createdWord = word._id;
    await call(`/admin/vocabularies/${word._id}`, token, 'PATCH', { meaning_vi: 'Nghĩa kiểm thử cập nhật' });
    const saved = await call('/saved-words', learner.token, 'POST', { vocabulary_id: word._id }, 201);
    await call(`/admin/vocabularies/${word._id}`, token, 'DELETE', undefined, 409);
    await call(`/saved-words/${saved._id}`, learner.token, 'DELETE', undefined, 204);
    await call(`/admin/vocabularies/${word._id}`, token, 'DELETE', undefined, 204);
    createdWord = null;
    const health = await call('/admin/system-health', token);
    assert.equal(health.api.online, true); assert.equal(health.database.online, true);
    assert.ok(Array.isArray(await call('/admin/recognitions', token)));
    console.log('PASS: user/admin isolation, account creation/edit/lock/unlock, role changes, password reset/session revocation, self-protection, vocabulary CRUD/reference protection and system health.');
  } finally {
    await mongoose.connect(process.env.MONGODB_URI, { dbName: process.env.MONGODB_DB_NAME || 'english_vocabulary' });
    for (const model of ['SavedWord', 'RecognitionHistory', 'QuizSession', 'LearningEvent']) await require('../src/models/' + model).deleteMany({ user_id: { $in: createdUsers } });
    await require('../src/models/User').deleteMany({ _id: { $in: createdUsers } });
    if (createdWord) await require('../src/models/Vocabulary').deleteOne({ _id: createdWord });
    await mongoose.disconnect();
  }
}
main().catch((error) => { console.error(error.message); process.exitCode = 1; });
