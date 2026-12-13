const mongoose = require('mongoose');

const answerSchema = new mongoose.Schema({
  vocabulary_id: { type: mongoose.Schema.Types.ObjectId, ref: 'Vocabulary', required: true },
  selected: { type: String, required: true },
  is_correct: { type: Boolean, required: true },
  correct_word: String,
  response_time_ms: { type: Number, min: 0, default: 0 },
}, { _id: false });

const quizSessionSchema = new mongoose.Schema({
  user_id: { type: mongoose.Schema.Types.ObjectId, ref: 'User', required: true },
  total_questions: { type: Number, required: true },
  correct_answers: { type: Number, required: true },
  answers: [answerSchema],
  mode: { type: String, enum: ['saved_words', 'random_images'], default: 'saved_words' },
  attempt_id: { type: mongoose.Schema.Types.ObjectId },
  created_at: { type: Date, default: Date.now },
});
quizSessionSchema.index({ attempt_id: 1 }, { unique: true, sparse: true });

module.exports = mongoose.model('QuizSession', quizSessionSchema);
