require('dotenv').config();
const connectDatabase = require('../src/config/db');
const Vocabulary = require('../src/models/Vocabulary');
const data = require('./vocabularies.json');

async function seed() {
  await connectDatabase();
  if (process.argv.includes('--if-empty') && await Vocabulary.exists({})) {
    console.log('Vocabulary data already exists; keeping existing admin edits.');
    process.exit(0);
  }
  for (const item of data) await Vocabulary.findOneAndUpdate({ label: item.label }, item, { upsert: true, returnDocument: 'after', setDefaultsOnInsert: true });
  console.log(`Seeded ${data.length} COCO vocabularies.`);
  process.exit(0);
}
seed().catch((error) => { console.error(error); process.exit(1); });
