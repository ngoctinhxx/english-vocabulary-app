require('dotenv').config();
const fs = require('node:fs');
const path = require('node:path');
const { execFileSync } = require('node:child_process');
const connectDatabase = require('../src/config/db');
const Vocabulary = require('../src/models/Vocabulary');
const QuizImage = require('../src/models/QuizImage');

async function seed() {
  await connectDatabase();
  if (process.argv.includes('--if-empty') && await QuizImage.exists({})) {
    console.log('Quiz image bank already exists; keeping admin changes.');
    return;
  }
  const root = path.resolve(__dirname, '../..');
  const dataset = path.join(root, 'data/test/coco128/coco128');
  if (!fs.existsSync(path.join(dataset, 'labels/train2017'))) {
    console.log('COCO128 is not available. Add quiz images through the admin website.');
    return;
  }
  const python = path.join(root, 'ai/.venv', process.platform === 'win32' ? 'Scripts/python.exe' : 'bin/python');
  const rows = JSON.parse(execFileSync(python, [path.join(root, 'scripts/prepare-quiz-images.py')], { encoding: 'utf8', maxBuffer: 10 * 1024 * 1024 }));
  const dictionary = new Map((await Vocabulary.find()).map((word) => [word.label, word._id]));
  const imageDir = path.join(root, 'server/public/quiz-images');
  fs.mkdirSync(imageDir, { recursive: true });
  const operations = [];
  const sources = new Set();
  for (const row of rows) {
    if (!dictionary.has(row.label)) continue;
    const sourceFile = path.resolve(root, row.source_file);
    if (!sourceFile.startsWith(dataset + path.sep)) throw new Error('Quiz source file is outside the dataset.');
    const targetFile = path.join(imageDir, row.source_key + '.jpg');
    if (!fs.existsSync(targetFile)) fs.copyFileSync(sourceFile, targetFile);
    sources.add(row.source_key);
    const { source_file, label, ...data } = row;
    operations.push({ updateOne: { filter: { image_key: row.image_key }, update: { $setOnInsert: { ...data, vocabulary_id: dictionary.get(label) } }, upsert: true } });
  }
  if (operations.length) await QuizImage.bulkWrite(operations);
  console.log(`Quiz bank: ${operations.length} labeled targets from ${sources.size} source images. Existing records are unchanged.`);
}
seed().catch((error) => { console.error(error.message); process.exitCode = 1; }).finally(() => require('mongoose').disconnect());

