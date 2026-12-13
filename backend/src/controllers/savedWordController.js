const SavedWord = require('../models/SavedWord');
const Vocabulary = require('../models/Vocabulary');
const mongoose = require('mongoose');

exports.list = async (req, res, next) => {
  try {
    const items = await SavedWord.find({ user_id: req.user._id }).populate('vocabulary_id').sort({ saved_at: -1 });
    res.json(items);
  } catch (error) { next(error); }
};
exports.create = async (req, res, next) => {
  try {
    if (!mongoose.isValidObjectId(req.body.vocabulary_id) || !await Vocabulary.exists({ _id: req.body.vocabulary_id })) return res.status(400).json({ message: 'Từ vựng không hợp lệ.' });
    if (req.body.image_url && (typeof req.body.image_url !== 'string' || req.body.image_url.length > 500000 || !/^data:image\/jpeg;base64,[A-Za-z0-9+/=]+$/.test(req.body.image_url))) return res.status(400).json({ message: 'Ảnh ôn tập không hợp lệ.' });
    const item = await SavedWord.create({ user_id: req.user._id, vocabulary_id: req.body.vocabulary_id, image_url: req.body.image_url || null });
    res.status(201).json(await item.populate('vocabulary_id'));
  } catch (error) {
    if (error.code === 11000) return res.status(409).json({ message: 'Từ này đã được lưu.' });
    next(error);
  }
};
exports.get = async (req, res, next) => {
  try {
    const item = await SavedWord.findOne({ _id: req.params.id, user_id: req.user._id }).populate('vocabulary_id');
    if (!item) return res.status(404).json({ message: 'Không tìm thấy từ đã lưu.' });
    res.json(item);
  } catch (error) { next(error); }
};
exports.update = async (req, res, next) => {
  try {
    if (!['learning', 'mastered'].includes(req.body.status)) return res.status(400).json({ message: 'Trạng thái không hợp lệ.' });
    const item = await SavedWord.findOneAndUpdate({ _id: req.params.id, user_id: req.user._id }, { status: req.body.status }, { returnDocument: 'after' }).populate('vocabulary_id');
    if (!item) return res.status(404).json({ message: 'Không tìm thấy từ đã lưu.' });
    res.json(item);
  } catch (error) { next(error); }
};
exports.remove = async (req, res, next) => {
  try {
    const item = await SavedWord.findOneAndDelete({ _id: req.params.id, user_id: req.user._id });
    if (!item) return res.status(404).json({ message: 'Không tìm thấy từ đã lưu.' });
    res.status(204).send();
  } catch (error) { next(error); }
};
