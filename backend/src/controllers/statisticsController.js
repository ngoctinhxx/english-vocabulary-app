const SavedWord = require('../models/SavedWord');
const QuizSession = require('../models/QuizSession');

exports.get = async (req, res, next) => {
  try {
    const [totalWords, learningWords, masteredWords, sessions, recentSessions] = await Promise.all([
      SavedWord.countDocuments({ user_id: req.user._id }),
      SavedWord.countDocuments({ user_id: req.user._id, status: 'learning' }),
      SavedWord.countDocuments({ user_id: req.user._id, status: 'mastered' }),
      QuizSession.aggregate([{ $match: { user_id: req.user._id } }, { $group: { _id: null, attempts: { $sum: 1 }, total: { $sum: '$total_questions' }, correct: { $sum: '$correct_answers' } } }]),
      QuizSession.find({ user_id: req.user._id }).sort({ created_at: -1 }).limit(5),
    ]);
    const quiz = sessions[0] || { attempts: 0, total: 0, correct: 0 };
    res.json({ total_words: totalWords, learning_words: learningWords, mastered_words: masteredWords, quiz_attempts: quiz.attempts, accuracy: quiz.total ? quiz.correct / quiz.total : 0, recent_sessions: recentSessions });
  } catch (error) { next(error); }
};
