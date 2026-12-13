const MIN_QUESTIONS = 5;
const MAX_QUESTIONS = 10;
const normalizeWord = (word) => String(word || '').normalize('NFKC').trim().toLowerCase().replace(/\s+/g, ' ');

function shuffle(items, random = Math.random) {
  const output = [...items];
  for (let i = output.length - 1; i > 0; i--) {
    const j = Math.floor(random() * (i + 1));
    [output[i], output[j]] = [output[j], output[i]];
  }
  return output;
}

function preparePool(images, vocabulary) {
  const uniqueWords = new Map();
  for (const word of vocabulary) {
    const key = normalizeWord(word.word);
    if (key && !uniqueWords.has(key)) uniqueWords.set(key, word);
  }
  const pool = [];
  for (const image of images) {
    const correct = image.vocabulary_id;
    if (!correct || !normalizeWord(correct.word) || !image.image_url || image.enabled === false) continue;
    const visible = new Set((image.visible_labels || []).map(normalizeWord));
    const candidates = [...uniqueWords.values()].filter((word) => normalizeWord(word.word) !== normalizeWord(correct.word) && !visible.has(normalizeWord(word.label)) && !visible.has(normalizeWord(word.word)));
    if (candidates.length >= 2) pool.push({ image, correct, candidates });
  }
  return pool;
}

// Maximum bipartite matching prevents repeated source photos AND repeated correct words.
function selectImages(pool, random = Math.random) {
  const groups = new Map();
  for (const item of shuffle(pool, random)) {
    const key = normalizeWord(item.correct.word);
    if (!groups.has(key)) groups.set(key, []);
    groups.get(key).push(item);
  }
  const matched = new Map();
  function augment(wordKey, visited) {
    for (const item of groups.get(wordKey)) {
      const photoKey = item.image.source_key || item.image.image_url;
      if (visited.has(photoKey)) continue;
      visited.add(photoKey);
      const old = matched.get(photoKey);
      if (!old || augment(normalizeWord(old.correct.word), visited)) { matched.set(photoKey, item); return true; }
    }
    return false;
  }
  for (const key of shuffle([...groups.keys()], random)) {
    augment(key, new Set());
    if (matched.size >= MAX_QUESTIONS) break;
  }
  return shuffle([...matched.values()], random);
}

function buildQuestions(images, vocabulary, random = Math.random) {
  const pool = preparePool(images, vocabulary);
  const selected = selectImages(pool, random);
  const status = { minimum_questions: MIN_QUESTIONS, maximum_questions: MAX_QUESTIONS, available_questions: selected.length, available_images: new Set(pool.map((item) => item.image.source_key || item.image.image_url)).size, ready: selected.length >= MIN_QUESTIONS };
  if (!status.ready) return { status, questions: [] };
  const questions = selected.map(({ image, correct, candidates }) => {
    const options = shuffle([correct.word.trim(), ...shuffle(candidates, random).slice(0, 2).map((word) => word.word.trim())], random);
    return {
      vocabulary_id: correct._id, correct_word: correct.word.trim(), meaning_vi: correct.meaning_vi,
      image_url: image.image_url, normalized_bbox: image.normalized_bbox || [], aspect_ratio: image.aspect_ratio || 4 / 3,
      options, correct_choice: 'ABC'[options.findIndex((word) => normalizeWord(word) === normalizeWord(correct.word))],
    };
  });
  return { status, questions };
}

module.exports = { MIN_QUESTIONS, MAX_QUESTIONS, normalizeWord, shuffle, preparePool, selectImages, buildQuestions };
