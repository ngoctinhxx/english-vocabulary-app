const SavedWord = require('../models/SavedWord');
const QuizSession = require('../models/QuizSession');
const LearningEvent = require('../models/LearningEvent');

function shuffle(items) { return [...items].sort(() => Math.random() - 0.5); }

exports.generate = async (req, res, next) => {
  try {
    const saved = await SavedWord.find({ user_id: req.user._id }).populate('vocabulary_id');
    const words = saved.map((item) => item.vocabulary_id).filter(Boolean);
    if (words.length < 4) return res.status(400).json({ message: 'Cần lưu ít nhất 4 từ để tạo trắc nghiệm.' });
    const count = Math.min(Math.max(Number(req.body.count) || 5, 1), 10, words.length);
    const questions = shuffle(words).slice(0, count).map((correct) => {
      const distractors = shuffle(words.filter((word) => word.id !== correct.id)).slice(0, 3);
      const savedWord = saved.find((item) => item.vocabulary_id.id === correct.id);
      return { vocabulary_id: correct.id, image_url: savedWord.image_url || correct.image_url, meaning_vi: correct.meaning_vi, options: shuffle([correct, ...distractors]).map((word) => word.word) };
    });
    res.json({ questions });
  } catch (error) { next(error); }
};

exports.submit = async (req, res, next) => {
  try {
    if (!Array.isArray(req.body.answers) || req.body.answers.length === 0) return res.status(400).json({ message: 'Danh sách câu trả lời không hợp lệ.' });
    if (req.body.answers.length > 10) return res.status(400).json({ message: 'Tối đa 10 câu mỗi lượt.' });
    const mongoose = require('mongoose');
    if (req.body.answers.some((a) => !mongoose.isValidObjectId(a.vocabulary_id) || typeof a.selected !== 'string' || !Number.isFinite(a.response_time_ms ?? 0) || (a.response_time_ms ?? 0) < 0)) {
      return res.status(400).json({ message: 'Câu trả lời không hợp lệ.' });
    }
    const saved = await SavedWord.find({ user_id: req.user._id, vocabulary_id: { $in: req.body.answers.map((a) => a.vocabulary_id) } }).populate('vocabulary_id');
    const words = new Map(saved.filter((s) => s.vocabulary_id).map((s) => [s.vocabulary_id.id, s.vocabulary_id.word]));
    if (req.body.answers.some((a) => !words.has(a.vocabulary_id)) || new Set(req.body.answers.map((a) => a.vocabulary_id)).size !== req.body.answers.length) {
      return res.status(400).json({ message: 'Chỉ được ôn các từ đã lưu, mỗi từ một lần.' });
    }
    // Chấm bằng dữ liệu máy chủ, không tin is_correct từ client.
    const answers = req.body.answers.map((answer) => ({ vocabulary_id: answer.vocabulary_id, selected: answer.selected, is_correct: answer.selected === words.get(answer.vocabulary_id) }));
    const session = await QuizSession.create({ user_id: req.user._id, total_questions: answers.length, correct_answers: answers.filter((answer) => answer.is_correct).length, answers });
    await LearningEvent.insertMany(answers.map((answer, index) => ({ user_id: req.user._id, vocabulary_id: answer.vocabulary_id, is_correct: answer.is_correct, response_time_ms: req.body.answers[index].response_time_ms || 0 })));
    res.status(201).json(session);
  } catch (error) { next(error); }
};
exports.history = async (req, res, next) => {
  try { res.json(await QuizSession.find({ user_id: req.user._id }).sort({ created_at: -1 }).limit(20)); } catch (error) { next(error); }
};
