const mongoose = require('mongoose');

const learningEventSchema = new mongoose.Schema({
  user_id: { type: mongoose.Schema.Types.ObjectId, ref: 'User', required: true },
  vocabulary_id: { type: mongoose.Schema.Types.ObjectId, ref: 'Vocabulary', required: true },
  question_type: { type: String, enum: ['image_to_word'], default: 'image_to_word' },
  is_correct: { type: Boolean, required: true },
  response_time_ms: { type: Number, min: 0, default: 0 },
  attempted_at: { type: Date, default: Date.now },
  quiz_session_id: { type: mongoose.Schema.Types.ObjectId, ref: 'QuizSession' },
});
learningEventSchema.index({ user_id: 1, vocabulary_id: 1, attempted_at: -1 });
learningEventSchema.index({ quiz_session_id: 1, vocabulary_id: 1 }, { unique: true, partialFilterExpression: { quiz_session_id: { $exists: true } } });

module.exports = mongoose.model('LearningEvent', learningEventSchema);
