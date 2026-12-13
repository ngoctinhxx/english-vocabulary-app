const mongoose = require('mongoose');

const savedWordSchema = new mongoose.Schema({
  user_id: { type: mongoose.Schema.Types.ObjectId, ref: 'User', required: true },
  vocabulary_id: { type: mongoose.Schema.Types.ObjectId, ref: 'Vocabulary', required: true },
  image_url: { type: String, default: null },
  status: { type: String, enum: ['learning', 'mastered'], default: 'learning' },
  saved_at: { type: Date, default: Date.now },
});
savedWordSchema.index({ user_id: 1, vocabulary_id: 1 }, { unique: true });

module.exports = mongoose.model('SavedWord', savedWordSchema);
