const WEEK_MS = 7 * 24 * 60 * 60 * 1000;

// Events are newest first. This is a transparent rule baseline, not ML.
function recommend(savedWord, events, now = Date.now()) {
  const accuracy = events.length ? events.filter((event) => event.is_correct).length / events.length : 0;
  let score = 0;
  const reasons = [];
  if (!events.length) { score += 4; reasons.push('Bạn chưa ôn từ này.'); }
  if (events.length && accuracy < 0.6) { score += 3; reasons.push('Tỷ lệ trả lời đúng còn thấp.'); }
  if (events[0] && !events[0].is_correct) { score += 2; reasons.push('Lần gần nhất bạn trả lời sai.'); }
  if (events[0] && now - new Date(events[0].attempted_at).getTime() >= WEEK_MS) {
    score += 2;
    reasons.push('Bạn đã lâu chưa ôn từ này.');
  }
  return {
    saved_word_id: savedWord._id, vocabulary: savedWord.vocabulary_id,
    priority: score >= 5 ? 'high' : score >= 2 ? 'medium' : 'low',
    score, reason: reasons.join(' ') || 'Ôn lại để duy trì trí nhớ.',
    attempts: events.length, accuracy,
  };
}
module.exports = { recommend };
