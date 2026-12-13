const mongoose = require('mongoose');

const schema = new mongoose.Schema({
  image_key: { type: String, required: true, unique: true },
  source_key: { type: String, required: true },
  vocabulary_id: { type: mongoose.Schema.Types.ObjectId, ref: 'Vocabulary', required: true },
  image_url: { type: String, required: true },
  normalized_bbox: { type: [Number], default: [] },
  aspect_ratio: { type: Number, default: 1.333333 },
  visible_labels: { type: [String], default: [] },
  source: { type: String, enum: ['coco128', 'admin_upload'], required: true },
  enabled: { type: Boolean, default: true },
}, { timestamps: { createdAt: 'created_at', updatedAt: 'updated_at' } });
module.exports = mongoose.model('QuizImage', schema);
