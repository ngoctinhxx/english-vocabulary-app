// Runs against local services; removes only the temporary account it creates.
require('dotenv').config({ path: require('node:path').resolve(__dirname, '../.env') });
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const mongoose = require('mongoose');
const base = 'http://127.0.0.1:3000/api';
let token, userId;
async function call(route, method = 'GET', body) {
  const response = await fetch(base + route, {
    method, headers: { ...(token ? { Authorization: `Bearer ${token}` } : {}), ...(body ? { 'Content-Type': 'application/json' } : {}) },
    body: body ? JSON.stringify(body) : undefined,
  });
  const value = response.status === 204 ? null : await response.json();
  assert.ok(response.ok, `${method} ${route}: ${response.status} ${JSON.stringify(value)}`);
  return value;
}
async function main() {
  const username = `smoke_${Date.now()}`;
  try {
    const account = await call('/auth/register', 'POST', { username, password: 'Smoke_Test_2026!', full_name: 'Temporary smoke test' });
    userId = account.user.id;
    token = (await call('/auth/login', 'POST', { username, password: 'Smoke_Test_2026!' })).token;
    assert.equal((await call('/auth/profile')).username, username);
    const imageDir = path.resolve(__dirname, '../../data/test/coco128/coco128/images/train2017');
    const image = fs.readdirSync(imageDir).find((name) => name.endsWith('.jpg'));
    const form = new FormData();
    form.append('image', new Blob([fs.readFileSync(path.join(imageDir, image))], { type: 'image/jpeg' }), image);
    const response = await fetch(base + '/detection', { method: 'POST', headers: { Authorization: `Bearer ${token}` }, body: form });
    assert.equal(response.status, 200);
    const detection = await response.json();
    assert.ok(detection.detections.length > 0);
    assert.ok(detection.detections.every((d) => d.vocabulary && typeof d.confidence === 'number'));
    assert.ok(detection.detections.every((d) => d.normalized_bbox?.length === 4 && d.aspect_ratio > 0), 'AI returns display coordinates');
    const vocabulary = await call('/vocabularies');
    const words = (Array.isArray(vocabulary) ? vocabulary : vocabulary.items || vocabulary.vocabularies).slice(0, 4);
    assert.equal(words.length, 4);
    const saved = [];
    for (const word of words) saved.push(await call('/saved-words', 'POST', { vocabulary_id: word._id, image_url: detection.detections[0].vocabulary.image_url }));
    const updated = await call('/saved-words/' + saved[0]._id, 'PATCH', { status: 'mastered' });
    assert.equal(updated.status, 'mastered');
    const quiz = await call('/quiz/generate', 'POST', { count: 4 });
    assert.ok(quiz.questions.every((q) => q.image_url?.startsWith('data:image/jpeg;base64,')), 'Quiz preserves the saved photo');
    const answers = quiz.questions.map((q) => ({ vocabulary_id: q.vocabulary_id, selected: words.find((w) => w._id === q.vocabulary_id).word, is_correct: false, response_time_ms: 1000 }));
    const result = await call('/quiz/submit', 'POST', { answers });
    assert.equal(result.correct_answers, 4, 'Server must ignore forged client correctness');
    assert.equal((await call('/quiz/history')).length, 1);
    assert.ok(await call('/statistics'));
    assert.ok(Array.isArray(await call('/recommendations')));
    for (const item of saved) await call('/saved-words/' + item._id, 'DELETE');
    assert.equal((await call('/saved-words')).length, 0);
    console.log('PASS: register/login/profile -> YOLOv8 + vocabulary -> save -> quiz/server scoring -> history/statistics/recommendations -> delete');
  } finally {
    if (userId) {
      await mongoose.connect(process.env.MONGODB_URI, { dbName: process.env.MONGODB_DB_NAME || 'english_vocabulary' });
      for (const file of ['SavedWord', 'RecognitionHistory', 'QuizSession', 'LearningEvent']) await require('../src/models/' + file).deleteMany({ user_id: userId });
      await require('../src/models/User').deleteOne({ _id: userId });
      await mongoose.disconnect();
    }
  }
}
main().catch((error) => { console.error(error); process.exitCode = 1; });
