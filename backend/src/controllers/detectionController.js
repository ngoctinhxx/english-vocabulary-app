const axios = require('axios');
const FormData = require('form-data');
const Vocabulary = require('../models/Vocabulary');
const RecognitionHistory = require('../models/RecognitionHistory');

exports.detect = async (req, res, next) => {
  try {
    if (!req.file) return res.status(400).json({ message: 'Vui lòng chọn ảnh.' });
    const form = new FormData();
    form.append('file', req.file.buffer, { filename: req.file.originalname, contentType: req.file.mimetype });
    const response = await axios.post(`${process.env.AI_SERVICE_URL}/detect`, form, { headers: form.getHeaders(), timeout: 60000 });
    const detections = response.data.detections || [];
    const labels = [...new Set(detections.map((item) => item.label))];
    const words = await Vocabulary.find({ label: { $in: labels } });
    const wordMap = Object.fromEntries(words.map((word) => [word.label, word]));
    const enriched = detections.map((item) => ({
      ...item,
      confidence_level: item.confidence >= 0.7 ? 'high' : item.confidence >= 0.4 ? 'low' : 'very_low',
      warning: item.confidence < 0.7 ? 'Độ tin cậy thấp, hãy kiểm tra vật thể trước khi học.' : null,
      vocabulary: wordMap[item.label] ? { ...wordMap[item.label].toObject(), image_url: response.data.image_url || wordMap[item.label].image_url } : null,
    }));
    await RecognitionHistory.create({ user_id: req.user._id, detections });
    res.json({ success: true, detections: enriched });
  } catch (error) {
    if (error.response) return res.status(error.response.status || 502).json({ message: error.response.data.detail || 'Dịch vụ nhận diện gặp lỗi.' });
    if (error.code === 'ECONNREFUSED') return res.status(503).json({ message: 'Không kết nối được dịch vụ nhận diện.' });
    next(error);
  }
};
