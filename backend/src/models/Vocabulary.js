const mongoose = require('mongoose');

const vocabularySchema = new mongoose.Schema({
  word: { type: String, required: true, trim: true },
  label: { type: String, required: true, unique: true, trim: true, lowercase: true },
  pronunciation: { type: String, default: null },
  meaning_vi: { type: String, required: true },
  example_en: { type: String, default: null },
  example_vi: { type: String, default: null },
  audio_url: { type: String, default: null },
  image_url: { type: String, default: null },
  category: { type: String, default: 'other' },
}, { timestamps: true });

module.exports = mongoose.model('Vocabulary', vocabularySchema);
