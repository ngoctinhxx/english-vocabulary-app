const SavedWord = require('../models/SavedWord');
const LearningEvent = require('../models/LearningEvent');
const { recommend } = require('../services/recommendationService');

exports.list = async (req, res, next) => {
  try {
    const saved = await SavedWord.find({ user_id: req.user._id }).populate('vocabulary_id');
    const words = saved.filter((item) => item.vocabulary_id);
    const events = await LearningEvent.find({
      user_id: req.user._id,
      vocabulary_id: { $in: words.map((item) => item.vocabulary_id._id) },
    }).sort({ attempted_at: -1 }).lean();
    const byWord = new Map();
    for (const event of events) {
      const id = String(event.vocabulary_id);
      if (!byWord.has(id)) byWord.set(id, []);
      byWord.get(id).push(event);
    }
    const now = Date.now();
    const recommendations = words.map((item) => recommend(item, byWord.get(String(item.vocabulary_id._id)) || [], now));
    res.json(recommendations.sort((a, b) => b.score - a.score));
  } catch (error) { next(error); }
};
