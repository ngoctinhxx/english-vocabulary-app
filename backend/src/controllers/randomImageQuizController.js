const fs = require('node:fs');
const path = require('node:path');
const crypto = require('node:crypto');
const mongoose = require('mongoose');
const axios = require('axios');
const FormData = require('form-data');
const Vocabulary = require('../models/Vocabulary');
const QuizImage = require('../models/QuizImage');
const RandomQuizAttempt = require('../models/RandomQuizAttempt');
const QuizSession = require('../models/QuizSession');
const LearningEvent = require('../models/LearningEvent');
const { buildQuestions } = require('../services/randomImageQuiz');

const imageRoot = path.resolve(__dirname, '../../public/quiz-images');
const validId = (id) => mongoose.isObjectIdOrHexString(id);
function imageExists(url) { return /^\/quiz-images\/[a-f0-9-]+\.jpg$/.test(url || '') && fs.existsSync(path.join(imageRoot, path.basename(url))); }
async function bank() {
  const [images, vocabulary] = await Promise.all([QuizImage.find({ enabled: true }).populate('vocabulary_id').lean(), Vocabulary.find().lean()]);
  return buildQuestions(images.filter((image) => imageExists(image.image_url)), vocabulary);
}
function publicQuestion(question) {
  return { question_id: String(question._id), image_url: question.image_url, normalized_bbox: question.normalized_bbox, aspect_ratio: question.aspect_ratio, options: question.options };
}
function feedback(question) {
  return { question_id: String(question._id), selected_choice: question.selected_choice, correct_choice: question.correct_choice, correct_word: question.correct_word, meaning_vi: question.meaning_vi, is_correct: question.selected_choice === question.correct_choice };
}

exports.status = async (req, res, next) => {
  try { res.json((await bank()).status); } catch (error) { next(error); }
};

exports.generate = async (req, res, next) => {
  try {
    const { status, questions } = await bank();
    if (!status.ready) return res.status(422).json({ code: 'INSUFFICIENT_IMAGE_QUIZ_BANK', message: `Chưa đủ 5 ảnh và đáp án đúng khác nhau để tạo bài kiểm tra (hiện có ${status.available_questions} câu hợp lệ). Vui lòng nhờ admin cập nhật thêm ảnh và từ vựng.`, ...status });
    const draft = await RandomQuizAttempt.create({ user_id: req.user._id, questions, expires_at: new Date(Date.now() + 30 * 60 * 1000) });
    res.status(201).json({ attempt_id: draft._id, expires_at: draft.expires_at, question_count: draft.questions.length, notice: draft.questions.length < 10 ? `Ngân hàng hiện đủ ${draft.questions.length} câu hợp lệ. Bài kiểm tra này có ${draft.questions.length} câu thay vì 10.` : null, questions: draft.questions.map(publicQuestion) });
  } catch (error) { next(error); }
};

exports.answer = async (req, res, next) => {
  try {
    if (!validId(req.params.id) || !validId(req.body.question_id)) return res.status(400).json({ message: 'Mã bài kiểm tra hoặc câu hỏi không hợp lệ.' });
    const { selected_choice, question_id, response_time_ms = 0 } = req.body;
    if (!['A', 'B', 'C'].includes(selected_choice) || !Number.isFinite(response_time_ms) || response_time_ms < 0 || response_time_ms > 86400000) return res.status(400).json({ message: 'Đáp án hoặc thời gian trả lời không hợp lệ.' });
    let draft = await RandomQuizAttempt.findOne({ _id: req.params.id, user_id: req.user._id });
    if (!draft) return res.status(404).json({ message: 'Không tìm thấy bài kiểm tra.' });
    if (draft.expires_at <= new Date()) return res.status(410).json({ message: 'Bài kiểm tra đã hết hạn sau 30 phút. Hãy tạo đề mới.' });
    let question = draft.questions.id(question_id);
    if (!question) return res.status(404).json({ message: 'Câu hỏi không thuộc bài kiểm tra này.' });
    if (!question.selected_choice) {
      draft = await RandomQuizAttempt.findOneAndUpdate({ _id: draft._id, user_id: req.user._id, expires_at: { $gt: new Date() }, questions: { $elemMatch: { _id: question._id, selected_choice: null } } }, { $set: { 'questions.$.selected_choice': selected_choice, 'questions.$.response_time_ms': response_time_ms } }, { returnDocument: 'after' });
      if (!draft) draft = await RandomQuizAttempt.findOne({ _id: req.params.id, user_id: req.user._id });
      if (!draft || draft.expires_at <= new Date()) return res.status(410).json({ message: 'Bài kiểm tra đã hết hạn. Hãy tạo đề mới.' });
      question = draft.questions.id(question_id);
    }
    if (question.selected_choice !== selected_choice) return res.status(409).json({ message: 'Câu hỏi đã được trả lời, không thể đổi đáp án sau khi xem kết quả.' });
    res.json(feedback(question));
  } catch (error) { next(error); }
};

async function recordEvents(session) {
  const operations = session.answers.map((answer) => ({ updateOne: { filter: { quiz_session_id: session._id, vocabulary_id: answer.vocabulary_id }, update: { $setOnInsert: { user_id: session.user_id, vocabulary_id: answer.vocabulary_id, quiz_session_id: session._id, is_correct: answer.is_correct, response_time_ms: answer.response_time_ms || 0, attempted_at: session.created_at, question_type: 'image_to_word' } }, upsert: true } }));
  try { await LearningEvent.bulkWrite(operations, { ordered: false }); }
  catch (error) { if (!error.writeErrors?.length || error.writeErrors.some((item) => item.code !== 11000)) throw error; }
}

exports.finish = async (req, res, next) => {
  try {
    if (!validId(req.params.id)) return res.status(400).json({ message: 'Mã bài kiểm tra không hợp lệ.' });
    let session = await QuizSession.findOne({ attempt_id: req.params.id, user_id: req.user._id });
    if (session) { await recordEvents(session); return res.json(session); }
    const draft = await RandomQuizAttempt.findOne({ _id: req.params.id, user_id: req.user._id });
    if (!draft) return res.status(404).json({ message: 'Không tìm thấy bài kiểm tra.' });
    if (draft.expires_at <= new Date()) return res.status(410).json({ message: 'Bài kiểm tra đã hết hạn. Hãy tạo đề mới.' });
    if (draft.questions.some((question) => !question.selected_choice)) return res.status(400).json({ message: 'Hãy trả lời đủ các câu trước khi lưu kết quả.' });
    const answers = draft.questions.map((question) => ({ vocabulary_id: question.vocabulary_id, selected: question.options['ABC'.indexOf(question.selected_choice)], correct_word: question.correct_word, is_correct: question.selected_choice === question.correct_choice, response_time_ms: question.response_time_ms }));
    const data = { user_id: req.user._id, mode: 'random_images', attempt_id: draft._id, total_questions: answers.length, correct_answers: answers.filter((answer) => answer.is_correct).length, answers };
    try { session = await QuizSession.findOneAndUpdate({ attempt_id: draft._id }, { $setOnInsert: data }, { upsert: true, returnDocument: 'after', setDefaultsOnInsert: true }); }
    catch (error) { if (error.code !== 11000) throw error; session = await QuizSession.findOne({ attempt_id: draft._id, user_id: req.user._id }); if (!session) throw error; }
    await recordEvents(session);
    await RandomQuizAttempt.updateOne({ _id: draft._id }, { $set: { result_session_id: session._id } });
    res.json(session);
  } catch (error) { next(error); }
};

exports.adminList = async (req, res, next) => {
  try { res.json(await QuizImage.find().populate('vocabulary_id', 'word meaning_vi label').sort({ created_at: -1 })); }
  catch (error) { next(error); }
};

exports.adminUpload = async (req, res, next) => {
  try {
    if (!req.file) return res.status(400).json({ message: 'Chọn ảnh JPG hoặc PNG, tối đa 5 MB.' });
    if (!validId(req.body.vocabulary_id)) return res.status(400).json({ message: 'Hãy chọn từ vựng là đáp án đúng.' });
    const word = await Vocabulary.findById(req.body.vocabulary_id);
    if (!word) return res.status(404).json({ message: 'Không tìm thấy từ vựng.' });
    const form = new FormData();
    form.append('file', req.file.buffer, { filename: req.file.originalname, contentType: req.file.mimetype });
    const response = await axios.post(`${process.env.AI_SERVICE_URL}/detect`, form, { headers: form.getHeaders(), timeout: 60000 });
    const data = response.data;
    if (!/^data:image\/jpeg;base64,[A-Za-z0-9+/=]+$/.test(data.image_url || '')) throw new Error('AI did not return a valid preview image.');
    const content = Buffer.from(data.image_url.split(',')[1], 'base64');
    const sourceKey = crypto.createHash('sha256').update(req.file.buffer).digest('hex').slice(0, 24);
    if (await QuizImage.exists({ source_key: sourceKey, vocabulary_id: word._id, enabled: true })) return res.status(409).json({ message: 'Ảnh này đã được gắn với từ vựng đã chọn.' });
    const imageKey = crypto.randomUUID();
    const imageUrl = `/quiz-images/${imageKey}.jpg`;
    await fs.promises.mkdir(imageRoot, { recursive: true });
    await fs.promises.writeFile(path.join(imageRoot, imageKey + '.jpg'), content);
    const detection = (data.detections || []).find((item) => item.label === word.label);
    const created = await QuizImage.create({ image_key: imageKey, source_key: sourceKey, vocabulary_id: word._id, image_url: imageUrl, normalized_bbox: detection?.normalized_bbox || [], aspect_ratio: data.image_width && data.image_height ? data.image_width / data.image_height : (data.detections?.[0]?.aspect_ratio || 4 / 3), visible_labels: [...new Set([word.label, ...(data.detections || []).map((item) => item.label)])], source: 'admin_upload' });
    res.status(201).json(created);
  } catch (error) {
    if (error.response) return res.status(error.response.status).json({ message: error.response.data.detail || 'Không xử lý được ảnh.' });
    if (error.code === 'ECONNREFUSED') return res.status(503).json({ message: 'Dịch vụ AI chưa chạy để kiểm tra và chuẩn hóa ảnh.' });
    next(error);
  }
};

exports.adminToggle = async (req, res, next) => {
  try {
    if (!validId(req.params.id) || typeof req.body.enabled !== 'boolean') return res.status(400).json({ message: 'Mã ảnh hoặc trạng thái không hợp lệ.' });
    const image = await QuizImage.findByIdAndUpdate(req.params.id, { $set: { enabled: req.body.enabled } }, { returnDocument: 'after' });
    if (!image) return res.status(404).json({ message: 'Không tìm thấy ảnh.' });
    res.json(image);
  } catch (error) { next(error); }
};
