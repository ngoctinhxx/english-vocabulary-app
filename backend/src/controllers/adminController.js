const User = require('../models/User');
const Vocabulary = require('../models/Vocabulary');
const SavedWord = require('../models/SavedWord');
const QuizSession = require('../models/QuizSession');
const LearningEvent = require('../models/LearningEvent');
const RecognitionHistory = require('../models/RecognitionHistory');
const axios = require('axios');
const bcrypt = require('bcryptjs');
const mongoose = require('mongoose');
const QuizImage = require('../models/QuizImage');

const literalSearch = (value) => String(value || '').slice(0, 100).replace(/[.*+?^${}()|[\]\\]/g, '\\$&');
const validId = (id) => mongoose.isObjectIdOrHexString(id);
const publicUser = (user) => ({ _id: user._id, username: user.username, full_name: user.full_name, role: user.role, is_active: user.is_active !== false, created_at: user.created_at });

function accountInput(body, creating = false) {
  const changes = {};
  if (creating || Object.hasOwn(body, 'username')) {
    if (typeof body.username !== 'string' || !/^[a-z0-9._-]{3,40}$/.test(body.username.trim().toLowerCase())) throw Object.assign(new Error('Tên đăng nhập dài 3–40 ký tự: chữ, số, dấu chấm, gạch ngang hoặc gạch dưới.'), { status: 400 });
    changes.username = body.username.trim().toLowerCase();
  }
  if (creating || Object.hasOwn(body, 'full_name')) {
    if (typeof body.full_name !== 'string' || !body.full_name.trim() || body.full_name.trim().length > 100) throw Object.assign(new Error('Họ tên phải dài từ 1 đến 100 ký tự.'), { status: 400 });
    changes.full_name = body.full_name.trim();
  }
  if (Object.hasOwn(body, 'role')) {
    if (!['user', 'admin'].includes(body.role)) throw Object.assign(new Error('Vai trò không hợp lệ.'), { status: 400 });
    changes.role = body.role;
  }
  if (Object.hasOwn(body, 'is_active')) {
    if (typeof body.is_active !== 'boolean') throw Object.assign(new Error('Trạng thái tài khoản không hợp lệ.'), { status: 400 });
    changes.is_active = body.is_active;
  }
  return changes;
}

exports.dashboard = async (req, res, next) => {
  try {
    const [users, vocabularies, savedWords, quizSessions, learningEvents, recognitions] = await Promise.all([
      User.countDocuments({ role: 'user' }),
      Vocabulary.countDocuments(),
      SavedWord.countDocuments(),
      QuizSession.countDocuments(),
      LearningEvent.countDocuments(),
      RecognitionHistory.countDocuments(),
    ]);
    const quizSummary = await QuizSession.aggregate([
      { $group: { _id: null, total: { $sum: '$total_questions' }, correct: { $sum: '$correct_answers' } } },
    ]);
    const quiz = quizSummary[0] || { total: 0, correct: 0 };
    const since = new Date(Date.now() - 7 * 24 * 60 * 60 * 1000);
    const [admins, blocked, recentUsers, recentQuizzes, dailyQuizzes, dailyRecognitions] = await Promise.all([
      User.countDocuments({ role: 'admin' }), User.countDocuments({ is_active: false }),
      User.find().sort({ created_at: -1 }).limit(5).select('username full_name role created_at'),
      QuizSession.find().populate('user_id', 'username full_name').sort({ created_at: -1 }).limit(5).select('-answers'),
      QuizSession.aggregate([{ $match: { created_at: { $gte: since } } }, { $group: { _id: { $dateToString: { format: '%Y-%m-%d', date: '$created_at', timezone: 'Asia/Ho_Chi_Minh' } }, count: { $sum: 1 } } }]),
      RecognitionHistory.aggregate([{ $match: { created_at: { $gte: since } } }, { $group: { _id: { $dateToString: { format: '%Y-%m-%d', date: '$created_at', timezone: 'Asia/Ho_Chi_Minh' } }, count: { $sum: 1 } } }]),
    ]);
    res.json({ users, admins, blocked_users: blocked, vocabularies, saved_words: savedWords, quiz_sessions: quizSessions, learning_events: learningEvents, recognitions, accuracy: quiz.total ? quiz.correct / quiz.total : 0, recent_users: recentUsers, recent_quizzes: recentQuizzes, daily_quizzes: dailyQuizzes, daily_recognitions: dailyRecognitions });
  } catch (error) { next(error); }
};

exports.users = async (req, res, next) => {
  try {
    const query = {};
    if (req.query.search) query.$or = ['username', 'full_name'].map((key) => ({ [key]: { $regex: literalSearch(req.query.search), $options: 'i' } }));
    if (['user', 'admin'].includes(req.query.role)) query.role = req.query.role;
    if (req.query.status === 'active') query.is_active = { $ne: false };
    if (req.query.status === 'blocked') query.is_active = false;
    const users = await User.find(query).sort({ created_at: -1 });
    const ids = users.map((user) => user._id);
    const [saved, quizzes] = await Promise.all([
      SavedWord.aggregate([{ $match: { user_id: { $in: ids } } }, { $group: { _id: '$user_id', count: { $sum: 1 } } }]),
      QuizSession.aggregate([{ $match: { user_id: { $in: ids } } }, { $group: { _id: '$user_id', count: { $sum: 1 }, total: { $sum: '$total_questions' }, correct: { $sum: '$correct_answers' } } }]),
    ]);
    const savedMap = new Map(saved.map((row) => [String(row._id), row.count]));
    const quizMap = new Map(quizzes.map((row) => [String(row._id), row]));
    res.json(users.map((user) => { const quiz = quizMap.get(String(user._id)); return { ...publicUser(user), saved_words: savedMap.get(String(user._id)) || 0, quiz_sessions: quiz?.count || 0, accuracy: quiz?.total ? quiz.correct / quiz.total : 0 }; }));
  } catch (error) { next(error); }
};

exports.vocabularies = async (req, res, next) => {
  try {
    const query = req.query.search ? { $or: [{ word: { $regex: literalSearch(req.query.search), $options: 'i' } }, { meaning_vi: { $regex: literalSearch(req.query.search), $options: 'i' } }] } : {};
    res.json(await Vocabulary.find(query).sort({ word: 1 }));
  } catch (error) { next(error); }
};

exports.createVocabulary = async (req, res, next) => {
  try {
    const { word, label, meaning_vi, pronunciation, example_en, example_vi, category } = req.body;
    if (!word || !label || !meaning_vi) return res.status(400).json({ message: 'Word, label và nghĩa tiếng Việt là bắt buộc.' });
    const item = await Vocabulary.create({ word, label: label.trim().toLowerCase(), meaning_vi, pronunciation: pronunciation || null, example_en: example_en || null, example_vi: example_vi || null, category: category || 'other' });
    res.status(201).json(item);
  } catch (error) { next(error); }
};

exports.updateVocabulary = async (req, res, next) => {
  try {
    if (!validId(req.params.id)) return res.status(400).json({ message: 'Mã từ vựng không hợp lệ.' });
    const allowed = ['word', 'label', 'meaning_vi', 'pronunciation', 'example_en', 'example_vi', 'category'];
    const update = Object.fromEntries(Object.entries(req.body).filter(([key]) => allowed.includes(key)));
    if (update.label) update.label = update.label.trim().toLowerCase();
    const item = await Vocabulary.findByIdAndUpdate(req.params.id, update, { returnDocument: 'after', runValidators: true });
    if (!item) return res.status(404).json({ message: 'Không tìm thấy từ vựng.' });
    res.json(item);
  } catch (error) { next(error); }
};

exports.deleteVocabulary = async (req, res, next) => {
  try {
    if (!validId(req.params.id)) return res.status(400).json({ message: 'Mã từ vựng không hợp lệ.' });
    if (await SavedWord.exists({ vocabulary_id: req.params.id })) return res.status(409).json({ message: 'Không thể xóa từ đang được người dùng lưu.' });
    if (await QuizImage.exists({ vocabulary_id: req.params.id })) return res.status(409).json({ message: 'Từ vựng đang gắn với ngân hàng ảnh trắc nghiệm. Hãy chỉnh sửa thay vì xóa.' });
    if (await LearningEvent.exists({ vocabulary_id: req.params.id }) || await QuizSession.exists({ 'answers.vocabulary_id': req.params.id })) return res.status(409).json({ message: 'Từ vựng đã có lịch sử học. Hãy chỉnh sửa thay vì xóa để giữ nguyên kết quả.' });
    const item = await Vocabulary.findByIdAndDelete(req.params.id);
    if (!item) return res.status(404).json({ message: 'Không tìm thấy từ vựng.' });
    res.status(204).send();
  } catch (error) { next(error); }
};

exports.quizSessions = async (req, res, next) => {
  try {
    const sessions = await QuizSession.find().populate('user_id', 'username full_name').sort({ created_at: -1 }).limit(100);
    res.json(sessions);
  } catch (error) { next(error); }
};

exports.aiHealth = async (req, res) => {
  try {
    const response = await axios.get(`${process.env.AI_SERVICE_URL}/health`, { timeout: 3000 });
    res.json({ online: response.status === 200, ...response.data });
  } catch (_) {
    res.json({ online: false, status: 'offline', model_loaded: false });
  }
};

exports.createUser = async (req, res, next) => {
  try {
    const changes = accountInput(req.body, true);
    if (typeof req.body.password !== 'string' || req.body.password.length < 8 || req.body.password.length > 72) return res.status(400).json({ message: 'Mật khẩu cần từ 8 đến 72 ký tự.' });
    if (await User.exists({ username: changes.username })) return res.status(409).json({ message: 'Tên đăng nhập đã tồn tại.' });
    const user = await User.create({ ...changes, password_hash: await bcrypt.hash(req.body.password, 10) });
    res.status(201).json(publicUser(user));
  } catch (error) { next(error); }
};

exports.updateUser = async (req, res, next) => {
  try {
    if (!validId(req.params.id)) return res.status(400).json({ message: 'Mã tài khoản không hợp lệ.' });
    const user = await User.findById(req.params.id).select('+session_version');
    if (!user) return res.status(404).json({ message: 'Không tìm thấy tài khoản.' });
    const changes = accountInput(req.body);
    if (!Object.keys(changes).length) return res.status(400).json({ message: 'Chưa có thông tin cần cập nhật.' });
    const removesAdmin = changes.role === 'user' || changes.is_active === false;
    if (String(user._id) === String(req.user._id) && removesAdmin) return res.status(409).json({ message: 'Bạn không thể tự khóa hoặc tự hạ quyền tài khoản đang đăng nhập.' });
    if (user.role === 'admin' && user.is_active !== false && removesAdmin && await User.countDocuments({ role: 'admin', is_active: { $ne: false } }) <= 1) return res.status(409).json({ message: 'Phải giữ ít nhất một quản trị viên đang hoạt động.' });
    if (changes.is_active === false && user.is_active !== false) user.session_version = (user.session_version || 0) + 1;
    Object.assign(user, changes);
    await user.save();
    res.json(publicUser(user));
  } catch (error) { next(error); }
};

exports.resetPassword = async (req, res, next) => {
  try {
    if (!validId(req.params.id)) return res.status(400).json({ message: 'Mã tài khoản không hợp lệ.' });
    const password = req.body.password;
    if (typeof password !== 'string' || password.length < 8 || password.length > 72) return res.status(400).json({ message: 'Mật khẩu mới cần từ 8 đến 72 ký tự.' });
    const user = await User.findByIdAndUpdate(req.params.id, { $set: { password_hash: await bcrypt.hash(password, 10) }, $inc: { session_version: 1 } }, { returnDocument: 'after' });
    if (!user) return res.status(404).json({ message: 'Không tìm thấy tài khoản.' });
    res.json({ message: 'Đã đổi mật khẩu và kết thúc các phiên đăng nhập cũ.', self: String(user._id) === String(req.user._id) });
  } catch (error) { next(error); }
};

exports.userDetail = async (req, res, next) => {
  try {
    if (!validId(req.params.id)) return res.status(400).json({ message: 'Mã tài khoản không hợp lệ.' });
    const user = await User.findById(req.params.id);
    if (!user) return res.status(404).json({ message: 'Không tìm thấy tài khoản.' });
    const userQuery = { user_id: user._id };
    const [saved, quizzes, recognitions] = await Promise.all([
      SavedWord.find(userQuery).select('-image_url').populate('vocabulary_id', 'word meaning_vi').sort({ saved_at: -1 }),
      QuizSession.find(userQuery).select('-answers').sort({ created_at: -1 }).limit(20),
      RecognitionHistory.countDocuments(userQuery),
    ]);
    res.json({ user: publicUser(user), saved_words: saved, quiz_sessions: quizzes, recognitions });
  } catch (error) { next(error); }
};

exports.quizDetail = async (req, res, next) => {
  try {
    if (!validId(req.params.id)) return res.status(400).json({ message: 'Mã lượt ôn không hợp lệ.' });
    const session = await QuizSession.findById(req.params.id).populate('user_id', 'username full_name').populate('answers.vocabulary_id', 'word meaning_vi');
    if (!session) return res.status(404).json({ message: 'Không tìm thấy lượt ôn tập.' });
    res.json(session);
  } catch (error) { next(error); }
};

exports.recognitions = async (req, res, next) => {
  try {
    res.json(await RecognitionHistory.find().select('-image_url').populate('user_id', 'username full_name').sort({ created_at: -1 }).limit(200));
  } catch (error) { next(error); }
};

exports.systemHealth = async (req, res) => {
  let ai = { online: false, model_loaded: false };
  try {
    const response = await axios.get(`${process.env.AI_SERVICE_URL}/health`, { timeout: 3000 });
    ai = { online: response.status === 200 && response.data.status === 'ok', model_loaded: response.data.model_loaded === true };
  } catch (_) { /* Keep the actual offline state; other services remain visible. */ }
  res.json({ api: { online: true, uptime_seconds: Math.floor(process.uptime()) }, database: { online: mongoose.connection.readyState === 1 }, ai, checked_at: new Date() });
};
