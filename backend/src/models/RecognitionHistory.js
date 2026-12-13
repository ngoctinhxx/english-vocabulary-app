const mongoose = require('mongoose');

const detectionSchema = new mongoose.Schema({
  label: String,
  confidence: Number,
  bbox: [Number],
}, { _id: false });

const recognitionHistorySchema = new mongoose.Schema({
  user_id: { type: mongoose.Schema.Types.ObjectId, ref: 'User', required: true },
  image_url: { type: String, default: null },
  detections: [detectionSchema],
  created_at: { type: Date, default: Date.now },
});

module.exports = mongoose.model('RecognitionHistory', recognitionHistorySchema);
