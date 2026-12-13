const test = require('node:test');
const assert = require('node:assert/strict');
const { buildQuestions, normalizeWord } = require('../src/services/randomImageQuiz');

function fixtures(count = 16) {
  const vocabulary = Array.from({ length: 20 }, (_, i) => ({ _id: `word-${i}`, word: `word ${i}`, label: `label ${i}`, meaning_vi: `Nghĩa ${i}` }));
  const images = vocabulary.slice(0, count).map((word, i) => ({ source_key: `photo-${i}`, image_url: `/quiz-images/${i}.jpg`, vocabulary_id: word, visible_labels: [word.label], enabled: true }));
  return { vocabulary, images };
}
function randomSeed(seed) { let value = seed; return () => { value = (value * 1664525 + 1013904223) >>> 0; return value / 4294967296; }; }

test('A full test has 10 distinct photos/correct words and exactly three unique database choices', () => {
  const { images, vocabulary } = fixtures();
  for (let seed = 1; seed <= 30; seed++) {
    const result = buildQuestions(images, vocabulary, randomSeed(seed));
    assert.equal(result.status.ready, true);
    assert.equal(result.questions.length, 10);
    assert.equal(new Set(result.questions.map((q) => q.image_url)).size, 10);
    assert.equal(new Set(result.questions.map((q) => normalizeWord(q.correct_word))).size, 10);
    for (const q of result.questions) {
      assert.equal(q.options.length, 3);
      assert.equal(new Set(q.options.map(normalizeWord)).size, 3);
      assert.equal(q.options.filter((word) => normalizeWord(word) === normalizeWord(q.correct_word)).length, 1);
      assert.equal(q.options['ABC'.indexOf(q.correct_choice)], q.correct_word);
      assert.ok(q.options.every((word) => vocabulary.some((item) => item.word === word)));
    }
  }
});

for (const count of [5, 6, 7, 8, 9]) test(`A bank with ${count} valid distinct images produces exactly ${count} questions`, () => {
  const { images, vocabulary } = fixtures(count);
  const result = buildQuestions(images, vocabulary);
  assert.equal(result.status.ready, true); assert.equal(result.questions.length, count);
});

test('Fewer than five valid images cannot generate a test', () => {
  const { images, vocabulary } = fixtures(4);
  const result = buildQuestions(images, vocabulary);
  assert.equal(result.status.ready, false); assert.equal(result.status.available_questions, 4); assert.deepEqual(result.questions, []);
});

test('Duplicate words and other visible objects cannot become distractors', () => {
  const { images, vocabulary } = fixtures(5);
  vocabulary.push({ _id: 'duplicate', word: '  WORD   0 ', label: 'alias' });
  images[0].visible_labels.push('label 1', 'label 2');
  const result = buildQuestions(images, vocabulary);
  const first = result.questions.find((q) => q.correct_word === 'word 0');
  assert.ok(first); assert.equal(new Set(first.options.map(normalizeWord)).size, 3);
  assert.ok(!first.options.includes('word 1')); assert.ok(!first.options.includes('word 2'));
});

test('Many pictures of one object cannot satisfy the five-different-correct-answers rule', () => {
  const { images, vocabulary } = fixtures(10);
  for (const image of images) image.vocabulary_id = vocabulary[0];
  const result = buildQuestions(images, vocabulary);
  assert.equal(result.status.ready, false); assert.equal(result.status.available_questions, 1);
});

test('Matching finds a valid five-image test even when a greedy first photo would block another word', () => {
  const { images, vocabulary } = fixtures(5);
  images[1].source_key = images[0].source_key;
  images[1].image_url = images[0].image_url;
  images.push({ ...images[0], source_key: 'alternative-photo', image_url: '/quiz-images/alternative.jpg' });
  const result = buildQuestions(images, vocabulary, randomSeed(12));
  assert.equal(result.questions.length, 5); assert.equal(new Set(result.questions.map((q) => q.image_url)).size, 5);
});

test('Different random seeds change the selected question/choice order', () => {
  const { images, vocabulary } = fixtures();
  assert.notDeepEqual(buildQuestions(images, vocabulary, randomSeed(1)).questions, buildQuestions(images, vocabulary, randomSeed(2)).questions);
});
