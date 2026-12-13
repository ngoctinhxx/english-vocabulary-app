const mongoose = require('mongoose');

const questionSchema = new mongoose.Schema({
  vocabulary_id: { type: mongoose.Schema.Types.ObjectId, ref: 'Vocabulary', required: true },
  correct_word: { type: String, required: true },
  meaning_vi: String,
  image_url: { type: String, required: true },
  normalized_bbox: [Number],
  aspect_ratio: Number,
  options: { type: [String], required: true },
  correct_choice: { type: String, enum: ['A', 'B', 'C'], required: true },
  selected_choice: { type: String, enum: ['A', 'B', 'C', null], default: null },
  response_time_ms: { type: Number, default: 0 },
});
const schema = new mongoose.Schema({
  user_id: { type: mongoose.Schema.Types.ObjectId, ref: 'User', required: true },
  questions: [questionSchema],
  result_session_id: { type: mongoose.Schema.Types.ObjectId, ref: 'QuizSession', default: null },
  expires_at: { type: Date, required: true },
}, { timestamps: { createdAt: 'created_at', updatedAt: 'updated_at' } });
schema.index({ expires_at: 1 }, { expireAfterSeconds: 0 });
module.exports = mongoose.model('RandomQuizAttempt', schema);
