const test = require('node:test');
const assert = require('node:assert/strict');
const { recommend } = require('../src/services/recommendationService');
const word = { _id: 'saved', vocabulary_id: { _id: 'apple', word: 'apple' } };
const now = Date.parse('2026-12-12T00:00:00Z');

test('A new word is not described as overdue', () => {
  const result = recommend(word, [], now);
  assert.equal(result.reason, 'Bạn chưa ôn từ này.');
  assert.equal(result.attempts, 0);
  assert.equal(result.priority, 'medium');
});
test('Recent mistakes take priority over a recently correct word', () => {
  const wrong = recommend(word, [{ is_correct: false, attempted_at: new Date(now) }], now);
  const correct = recommend(word, [{ is_correct: true, attempted_at: new Date(now) }], now);
  assert.equal(wrong.priority, 'high');
  assert.ok(wrong.score > correct.score);
  assert.match(wrong.reason, /trả lời sai/);
  assert.equal(correct.accuracy, 1);
});
test('A previously reviewed word becomes overdue after seven days', () => {
  const result = recommend(word, [{ is_correct: true, attempted_at: '2026-12-01' }], now);
  assert.equal(result.priority, 'medium');
  assert.match(result.reason, /đã lâu/);
});
