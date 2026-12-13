const Vocabulary = require('../models/Vocabulary');

exports.list = async (req, res, next) => {
  try {
    const query = req.query.search ? { word: { $regex: req.query.search, $options: 'i' } } : {};
    res.json(await Vocabulary.find(query).sort({ word: 1 }));
  } catch (error) { next(error); }
};
exports.get = async (req, res, next) => {
  try {
    const item = await Vocabulary.findById(req.params.id);
    if (!item) return res.status(404).json({ message: 'Không tìm thấy từ vựng.' });
    res.json(item);
  } catch (error) { next(error); }
};
exports.byLabel = async (req, res, next) => {
  try {
    const item = await Vocabulary.findOne({ label: req.params.label.toLowerCase() });
    if (!item) return res.status(404).json({ message: 'Chưa có dữ liệu từ vựng cho vật thể này.' });
    res.json(item);
  } catch (error) { next(error); }
};
