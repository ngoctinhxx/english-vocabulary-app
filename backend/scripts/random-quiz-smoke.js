// Uses an isolated, randomly named test database. Production records are untouched.
require('dotenv').config({ path: require('node:path').resolve(__dirname, '../.env') });
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const crypto = require('node:crypto');
const mongoose = require('mongoose');
const app = require('../src/app');
const User = require('../src/models/User');
const Vocabulary = require('../src/models/Vocabulary');
const QuizImage = require('../src/models/QuizImage');
const Attempt = require('../src/models/RandomQuizAttempt');
const QuizSession = require('../src/models/QuizSession');
const LearningEvent = require('../src/models/LearningEvent');
const testName = 'vocalens_random_quiz_test_' + crypto.randomBytes(6).toString('hex');
let server;
let uploadedFile;

async function main() {
  try {
    await mongoose.connect(process.env.MONGODB_URI, { dbName: testName });
    await Promise.all([User.init(), Vocabulary.init(), QuizImage.init(), Attempt.init(), QuizSession.init(), LearningEvent.init()]);
    server = app.listen(0);
    await new Promise((resolve) => server.once('listening', resolve));
    const base = `http://127.0.0.1:${server.address().port}/api`;
    async function call(route, token, body, expected = 200) {
      const response = await fetch(base + route, { method: body === undefined ? 'GET' : 'POST', headers: { ...(token ? { Authorization: `Bearer ${token}` } : {}), ...(body ? { 'Content-Type': 'application/json' } : {}) }, body: body ? JSON.stringify(body) : undefined });
      const data = await response.json();
      assert.equal(response.status, expected, `${route}: ${JSON.stringify(data)}`);
      return data;
    }
    const a = await call('/auth/register', null, { username: 'learner_a', full_name: 'Isolated test A', password: 'Test_Only_123!' }, 201);
    const b = await call('/auth/register', null, { username: 'learner_b', full_name: 'Isolated test B', password: 'Test_Only_123!' }, 201);
    const vocabulary = await Vocabulary.insertMany(Array.from({ length: 20 }, (_, i) => ({ label: `fixture_${i}`, word: `fixture word ${i}`, meaning_vi: `Nghĩa ${i}` })));
    const directory = path.resolve(__dirname, '../public/quiz-images');
    const files = fs.readdirSync(directory).filter((name) => /^[a-f0-9]{24}\.jpg$/.test(name)).slice(0, 12);
    assert.equal(files.length, 12, 'Run npm run seed:quiz-images before this test');
    const images = await QuizImage.insertMany(files.map((file, index) => ({ image_key: `fixture_${index}`, source_key: file, vocabulary_id: vocabulary[index]._id, image_url: '/quiz-images/' + file, source: 'coco128', normalized_bbox: [.1, .1, .8, .8], aspect_ratio: 4 / 3 })));
    const draft = await call('/quiz/random-images/generate', a.token, {}, 201);
    assert.equal(draft.questions.length, 10);
    assert.equal(new Set(draft.questions.map((q) => q.image_url)).size, 10);
    for (const q of draft.questions) {
      assert.equal(q.options.length, 3); assert.equal(new Set(q.options).size, 3);
      assert.equal(q.correct_choice, undefined); assert.equal(q.correct_word, undefined); assert.equal(q.vocabulary_id, undefined);
    }
    assert.equal((await fetch(`http://127.0.0.1:${server.address().port}${draft.questions[0].image_url}`)).status, 200);
    const stored = await Attempt.findById(draft.attempt_id);
    assert.equal(new Set(stored.questions.map((q) => q.correct_word)).size, 10);
    const first = stored.questions[0];
    const answerRoute = `/quiz/random-images/${draft.attempt_id}/answer`;
    const finishRoute = `/quiz/random-images/${draft.attempt_id}/finish`;
    await call(answerRoute, b.token, { question_id: first.id, selected_choice: 'A' }, 404);
    await call(finishRoute, b.token, {}, 404);
    await call(answerRoute, a.token, { question_id: first.id, selected_choice: 'D' }, 400);
    await call(finishRoute, a.token, {}, 400);
    const firstBody = { question_id: first.id, selected_choice: first.correct_choice, response_time_ms: 1234, is_correct: false };
    assert.equal((await call(answerRoute, a.token, firstBody)).is_correct, true);
    assert.equal((await call(answerRoute, a.token, firstBody)).is_correct, true);
    await call(answerRoute, a.token, { ...firstBody, selected_choice: first.correct_choice === 'A' ? 'B' : 'A' }, 409);
    let expectedCorrect = 1;
    for (let i = 1; i < stored.questions.length; i++) {
      const q = stored.questions[i];
      const correct = i % 3 !== 0;
      if (correct) expectedCorrect++;
      await call(answerRoute, a.token, { question_id: q.id, selected_choice: correct ? q.correct_choice : q.correct_choice === 'A' ? 'B' : 'A', response_time_ms: 1234 });
    }
    const results = await Promise.all([call(finishRoute, a.token, {}), call(finishRoute, a.token, {})]);
    assert.equal(results[0]._id, results[1]._id);
    assert.equal(results[0].correct_answers, expectedCorrect);
    assert.equal(results[0].mode, 'random_images');
    assert.equal(await QuizSession.countDocuments({ attempt_id: draft.attempt_id }), 1);
    assert.equal(await LearningEvent.countDocuments({ quiz_session_id: results[0]._id }), 10);
    await call(finishRoute, a.token, {});
    assert.equal(await LearningEvent.countDocuments({ quiz_session_id: results[0]._id }), 10);
    assert.equal((await call('/quiz/history', a.token))[0].mode, 'random_images');
    const expired = await call('/quiz/random-images/generate', a.token, {}, 201);
    await Attempt.updateOne({ _id: expired.attempt_id }, { $set: { expires_at: new Date(Date.now() - 1000) } });
    await call(`/quiz/random-images/${expired.attempt_id}/answer`, a.token, { question_id: expired.questions[0].question_id, selected_choice: 'A' }, 410);
    for (const count of [9, 7, 5, 4]) {
      await QuizImage.updateMany({}, { $set: { enabled: false } });
      await QuizImage.updateMany({ _id: { $in: images.slice(0, count).map((image) => image._id) } }, { $set: { enabled: true } });
      const test = await call('/quiz/random-images/generate', a.token, {}, count >= 5 ? 201 : 422);
      if (count >= 5) assert.equal(test.questions.length, count);
      else { assert.equal(test.available_questions, 4); assert.match(test.message, /cập nhật thêm/); }
    }
    await call('/admin/quiz-images', a.token, undefined, 403);
    console.log('PASS: 10 images / unique ABC / one correct answer; 5–9 fallback; <5 update warning; answer ownership/locking; server scoring; expiry; concurrent/idempotent finish without duplicate results/events.');
  } finally {
    if (server) await new Promise((resolve) => server.close(resolve));
    if (mongoose.connection.readyState === 1 && mongoose.connection.name === testName && /^vocalens_random_quiz_test_[a-f0-9]{12}$/.test(testName)) await mongoose.connection.dropDatabase();
    await mongoose.disconnect();
    if (uploadedFile) fs.unlinkSync(uploadedFile);
  }
}
main().catch((error) => { console.error(error); process.exitCode = 1; });
