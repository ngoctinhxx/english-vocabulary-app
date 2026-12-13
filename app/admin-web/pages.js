import { $, state, escapeHtml as e, icon, dateText, rolePill, statusPill, person, empty, notice, logout, request, busy, actionButton, tablePage, confirmAction, detail, matchSearch } from './core.js';

const percent = (correct, total) => total ? Math.round(correct / total * 100) : 0;
const stat = (title, value, image, caption) => `<article class="stat-card"><div><p>${title}</p><strong>${value}</strong><small>${caption}</small></div><span class="stat-icon">${icon(image)}</span></article>`;

function serviceEntries(health) {
  return [
    ['Node.js API', health.api.online, health.api.online ? 'Đang hoạt động' : 'Mất kết nối'],
    ['Cơ sở dữ liệu', health.database.online, health.database.online ? 'Đã kết nối' : 'Mất kết nối'],
    ['Nhận diện YOLO', health.ai.online && health.ai.model_loaded, health.ai.online && health.ai.model_loaded ? 'Sẵn sàng' : health.ai.online ? 'Chưa nạp model' : 'Mất kết nối'],
  ];
}

export async function loadDashboard() {
  const [data, health] = await Promise.all([request('/admin/dashboard'), request('/admin/system-health')]);
  $('statGrid').innerHTML = [
    stat('Người học', data.users, 'user-round', `${data.admins} tài khoản quản trị`),
    stat('Kho từ vựng', data.vocabularies, 'book-open', 'Từ điển dùng chung'),
    stat('Lượt nhận diện', data.recognitions, 'scan-line', 'Ảnh đã gửi xử lý'),
    stat('Lượt ôn tập', data.quiz_sessions, 'layers', 'Kết quả đã được lưu'),
    stat('Tỷ lệ đúng', `${Math.round(data.accuracy * 100)}%`, 'target', 'Trên tổng số câu đã trả lời'),
    stat('Từ đã lưu', data.saved_words, 'bookmark', `${data.blocked_users} tài khoản đang khóa`),
  ].join('');
  $('navUserCount').textContent = data.users + data.admins;
  $('dashboardHealth').innerHTML = serviceEntries(health).map(([name, online, text]) => `<div><span>${name}</span><span class="pill ${online ? 'green' : 'red'}">${text}</span></div>`).join('');
  const dayMap = new Map();
  const dateFormat = new Intl.DateTimeFormat('vi-VN', { year: 'numeric', month: '2-digit', day: '2-digit', timeZone: 'Asia/Ho_Chi_Minh' });
  for (let offset = 6; offset >= 0; offset--) {
    const parts = Object.fromEntries(dateFormat.formatToParts(new Date(Date.now() - offset * 86400000)).map((part) => [part.type, part.value]));
    dayMap.set(`${parts.year}-${parts.month}-${parts.day}`, { label: `${parts.day}/${parts.month}`, quizzes: 0, recognitions: 0 });
  }
  for (const row of data.daily_quizzes) if (dayMap.has(row._id)) dayMap.get(row._id).quizzes = row.count;
  for (const row of data.daily_recognitions) if (dayMap.has(row._id)) dayMap.get(row._id).recognitions = row.count;
  const max = Math.max(1, ...Array.from(dayMap.values()).flatMap((day) => [day.quizzes, day.recognitions]));
  $('activityChart').innerHTML = Array.from(dayMap.values()).map((day) => `<div class="chart-day" role="img" aria-label="${day.label}: ${day.quizzes} lượt ôn, ${day.recognitions} lượt nhận diện"><em>${day.quizzes + day.recognitions}</em><div class="chart-bars"><div class="chart-bar" style="height:${day.quizzes / max * 130}px" title="${day.quizzes} lượt ôn"></div><div class="chart-bar light" style="height:${day.recognitions / max * 130}px" title="${day.recognitions} lượt nhận diện"></div></div><small>${day.label}</small></div>`).join('');
  $('recentUsers').innerHTML = data.recent_users.map((user) => `<div class="recent-row">${person(user)}${rolePill(user.role)}</div>`).join('') || '<p class="empty">Chưa có tài khoản.</p>';
  $('recentQuizzes').innerHTML = data.recent_quizzes.map((quiz) => `<div class="recent-row"><span class="avatar small">${icon('layers')}</span><span class="row-content"><strong>${e(quiz.user_id?.full_name || 'Tài khoản đã xóa')}</strong><small>${dateText(quiz.created_at)}</small></span><span class="pill purple">${quiz.correct_answers}/${quiz.total_questions} câu đúng</span></div>`).join('') || '<p class="empty">Các kết quả ôn tập đầu tiên sẽ xuất hiện tại đây.</p>';
}

export async function loadUsers() { state.users = await request('/admin/users'); $('navUserCount').textContent = state.users.length; renderUsers(); }
export function renderUsers() {
  const rows = state.users.filter((user) => matchSearch(`${user.full_name} ${user.username}`, $('userSearch').value) && (!$('userRoleFilter').value || user.role === $('userRoleFilter').value) && (!$('userStatusFilter').value || (user.is_active ? 'active' : 'blocked') === $('userStatusFilter').value));
  tablePage('users', rows, 6, (user) => `<tr><td>${person(user)}${String(user._id) === String(state.profile.id) ? '<small class="subtext">Tài khoản của bạn</small>' : ''}</td><td>${rolePill(user.role)}</td><td>${statusPill(user.is_active)}</td><td>${user.saved_words} từ đã lưu <small class="subtext">${user.quiz_sessions} lượt ôn · ${Math.round(user.accuracy * 100)}% đúng</small></td><td>${dateText(user.created_at)}</td><td><div class="actions">${actionButton('detail-user', user._id, 'eye', 'Xem tài khoản')}${actionButton('edit-user', user._id, 'user-round', 'Sửa tài khoản')}${actionButton('password-user', user._id, 'lock-keyhole', 'Đặt lại mật khẩu')}${actionButton('block-user', user._id, user.is_active ? 'shield-check' : 'rotate-ccw', user.is_active ? 'Khóa tài khoản' : 'Mở tài khoản', String(user._id) === String(state.profile.id))}</div></td></tr>`);
}

export async function loadVocabularies() {
  state.vocabularies = await request('/admin/vocabularies');
  const selected = $('categoryFilter').value;
  $('categoryFilter').innerHTML = '<option value="">Tất cả danh mục</option>' + [...new Set(state.vocabularies.map((word) => word.category || 'other'))].sort().map((category) => `<option value="${e(category)}">${e(category)}</option>`).join('');
  $('categoryFilter').value = selected;
  renderVocabularies();
}
export function renderVocabularies() {
  const rows = state.vocabularies.filter((word) => matchSearch(`${word.word} ${word.meaning_vi} ${word.label}`, $('vocabularySearch').value) && (!$('categoryFilter').value || word.category === $('categoryFilter').value));
  tablePage('vocabularies', rows, 5, (word) => `<tr><td class="word-cell"><strong>${e(word.word)}</strong><small>${e(word.pronunciation || 'Chưa có IPA')}</small></td><td><span class="pill purple">${e(word.label)}</span></td><td>${e(word.meaning_vi)}</td><td><span class="pill gray">${e(word.category)}</span></td><td><div class="actions">${actionButton('edit-word', word._id, 'book-open', 'Sửa từ vựng')}${actionButton('delete-word', word._id, 'circle-x', 'Xóa từ vựng')}</div></td></tr>`);
}

export async function loadQuizzes() { state.quizzes = await request('/admin/quiz-sessions'); renderQuizzes(); }
export function renderQuizzes() {
  const rows = state.quizzes.filter((quiz) => matchSearch(`${quiz.user_id?.full_name || ''} ${quiz.user_id?.username || ''}`, $('quizSearch').value) && (!$('quizModeFilter').value || (quiz.mode || 'saved_words') === $('quizModeFilter').value) && (!$('quizResultFilter').value || ($('quizResultFilter').value === 'perfect' ? quiz.correct_answers === quiz.total_questions : quiz.correct_answers < quiz.total_questions)));
  tablePage('quizzes', rows, 5, (quiz) => `<tr><td>${person(quiz.user_id)}</td><td><strong>${quiz.correct_answers}/${quiz.total_questions} câu đúng</strong><span class="subtext">${quiz.mode === 'random_images' ? 'Ảnh A/B/C' : 'Ôn từ đã lưu'}</span></td><td>${percent(quiz.correct_answers, quiz.total_questions)}%<div class="progress-mini"><i style="width:${percent(quiz.correct_answers, quiz.total_questions)}%"></i></div></td><td>${dateText(quiz.created_at)}</td><td class="align-right">${actionButton('detail-quiz', quiz._id, 'eye', 'Xem đáp án')}</td></tr>`, 'Chưa có kết quả ôn tập phù hợp.');
}

export async function loadQuizImages() {
  const [images, vocabulary, status] = await Promise.all([request('/admin/quiz-images'), request('/admin/vocabularies'), request('/quiz/random-images/status')]);
  state.quizImages = images;
  $('quizImageVocabulary').innerHTML = '<option value="">Chọn từ vựng</option>' + vocabulary.map((word) => `<option value="${e(word._id)}">${e(word.word)} — ${e(word.meaning_vi)}</option>`).join('');
  $('quizImageBankStatus').textContent = status.ready ? `Có thể tạo đề ${status.available_questions} câu hợp lệ; ${status.available_images} ảnh nguồn đang đủ điều kiện.` : `Chưa đủ 5 câu hợp lệ (hiện có ${status.available_questions}). Cần cập nhật thêm ảnh và các từ vựng khác nhau.`;
  renderQuizImages();
}
export function renderQuizImages() {
  const rows = state.quizImages.filter((image) => matchSearch(`${image.vocabulary_id?.word || ''} ${image.vocabulary_id?.meaning_vi || ''}`, $('quizImageSearch').value) && (!$('quizImageStatus').value || (image.enabled ? 'active' : 'disabled') === $('quizImageStatus').value));
  tablePage('quizimages', rows, 5, (image) => `<tr><td><img class="quiz-thumbnail" src="${e(image.image_url)}" alt="Ảnh trắc nghiệm"></td><td class="word-cell"><strong>${e(image.vocabulary_id?.word || 'Từ vựng đã xóa')}</strong><small>${e(image.vocabulary_id?.meaning_vi || '')}</small></td><td><span class="pill gray">${image.source === 'coco128' ? 'COCO128' : 'Admin thêm'}</span></td><td><span class="pill ${image.enabled ? 'green' : 'gray'}">${image.enabled ? 'Đang sử dụng' : 'Tạm ngưng'}</span></td><td class="align-right">${actionButton('toggle-image', image._id, image.enabled ? 'circle-x' : 'rotate-ccw', image.enabled ? 'Tạm ngưng ảnh' : 'Kích hoạt ảnh')}</td></tr>`);
}

export async function loadRecognitions() { state.recognitions = await request('/admin/recognitions'); renderRecognitions(); }
export function renderRecognitions() {
  const rows = state.recognitions.filter((row) => matchSearch(`${row.user_id?.full_name || ''} ${row.user_id?.username || ''} ${row.detections.map((detection) => detection.label).join(' ')}`, $('recognitionSearch').value) && (!$('recognitionResultFilter').value || ($('recognitionResultFilter').value === 'found' ? row.detections.length > 0 : row.detections.length === 0)));
  tablePage('recognitions', rows, 5, (row) => `<tr><td>${person(row.user_id)}</td><td><div class="label-list">${row.detections.length ? [...new Set(row.detections.map((item) => item.label))].slice(0, 4).map((label) => `<span class="pill purple">${e(label)}</span>`).join('') : '<span class="pill gray">Không tìm thấy vật thể</span>'}</div><small class="subtext">${row.detections.length} vật thể</small></td><td>${row.detections.length ? `${Math.round(Math.max(...row.detections.map((item) => item.confidence)) * 100)}%` : '—'}</td><td>${dateText(row.created_at)}</td><td class="align-right">${actionButton('detail-recognition', row._id, 'eye', 'Xem nhận diện')}</td></tr>`);
}

export async function loadSystem() {
  const data = await request('/admin/system-health');
  const entries = serviceEntries(data);
  const descriptions = ['Tiếp nhận và xử lý yêu cầu của ứng dụng.', 'Lưu tài khoản, từ vựng và kết quả học tập.', data.ai.model_loaded ? 'Model đã được nạp, có thể nhận ảnh để xử lý.' : 'Kiểm tra dịch vụ AI trước khi nhận diện.'];
  $('systemCards').innerHTML = entries.map(([name, online, text], index) => `<article class="system-card">${icon(['shield-check', 'layers', 'scan-line'][index])}<span class="pill ${online ? 'green' : 'red'}">${text}</span><h2>${name}</h2><p>${descriptions[index]}</p></article>`).join('');
  $('adminAddress').textContent = `${location.origin}/admin/`; $('lastHealthCheck').textContent = dateText(data.checked_at);
  const seconds = data.api.uptime_seconds;
  $('apiUptime').textContent = `${Math.floor(seconds / 3600)} giờ ${Math.floor(seconds % 3600 / 60)} phút ${seconds % 60} giây`;
}

export const loaders = { dashboard: loadDashboard, users: loadUsers, vocabularies: loadVocabularies, quizzes: loadQuizzes, recognitions: loadRecognitions, system: loadSystem, quizimages: loadQuizImages };
export const renderers = { users: renderUsers, vocabularies: renderVocabularies, quizzes: renderQuizzes, recognitions: renderRecognitions, quizimages: renderQuizImages };

export function openUser(user) {
  $('userForm').reset(); $('userFormError').textContent = '';
  $('userDialogTitle').textContent = user ? 'Chỉnh sửa tài khoản' : 'Tạo tài khoản';
  $('userId').value = user?._id || ''; $('userFullName').value = user?.full_name || ''; $('userUsername').value = user?.username || '';
  $('userRole').value = user?.role || 'user'; $('userActive').value = String(user?.is_active !== false);
  const self = user && String(user._id) === String(state.profile.id);
  $('userRole').disabled = !!self; $('userActive').disabled = !!self;
  $('newUserPasswordField').classList.toggle('hidden', !!user); $('userPassword').required = !user; $('userPassword').disabled = !!user;
  $('userDialog').showModal();
}

export function openVocabulary(word = {}) {
  $('vocabularyForm').reset(); $('vocabularyFormError').textContent = '';
  $('dialogTitle').textContent = word._id ? 'Chỉnh sửa từ vựng' : 'Thêm từ vựng';
  for (const [id, field] of Object.entries({ vocabularyId: '_id', word: 'word', label: 'label', meaning: 'meaning_vi', pronunciation: 'pronunciation', category: 'category', exampleEn: 'example_en', exampleVi: 'example_vi' })) $(id).value = word[field] || '';
  $('vocabularyDialog').showModal();
}

async function userDetail(id) {
  await detail('Thông tin người dùng', async () => {
    const data = await request(`/admin/users/${id}`);
    const savedRows = data.saved_words.map((word) => `<tr><td>${e(word.vocabulary_id?.word || 'Từ vựng đã xóa')}</td><td>${e(word.vocabulary_id?.meaning_vi || '')}</td><td><span class="pill ${word.status === 'mastered' ? 'green' : 'purple'}">${word.status === 'mastered' ? 'Đã thuộc' : 'Đang học'}</span></td></tr>`).join('') || empty('Chưa lưu từ vựng.', 3);
    return `${person(data.user)}<p style="margin-top:12px">${rolePill(data.user.role)} ${statusPill(data.user.is_active)}</p><div class="detail-stats"><div class="detail-stat"><strong>${data.saved_words.length}</strong><small>Từ đã lưu</small></div><div class="detail-stat"><strong>${data.quiz_sessions.length}</strong><small>Lượt ôn gần nhất (tối đa 20)</small></div><div class="detail-stat"><strong>${data.recognitions}</strong><small>Lượt nhận diện</small></div></div><div class="detail-section"><h3>Bộ từ đã lưu</h3><table><thead><tr><th>Từ</th><th>Nghĩa</th><th>Trạng thái</th></tr></thead><tbody>${savedRows}</tbody></table></div><div class="detail-section"><h3>Lịch sử ôn gần đây</h3>${data.quiz_sessions.map((quiz) => `<div class="answer-row"><span>${dateText(quiz.created_at)}</span><span class="pill purple">${quiz.correct_answers}/${quiz.total_questions} câu đúng</span></div>`).join('') || '<p class="muted">Chưa có lượt ôn tập.</p>'}</div>`;
  });
}

async function quizDetail(id) {
  await detail('Chi tiết lượt ôn tập', async () => {
    const quiz = await request(`/admin/quiz-sessions/${id}`);
    return `${person(quiz.user_id)}<p class="muted" style="margin-top:12px">${dateText(quiz.created_at)} · ${quiz.mode === 'random_images' ? 'Ảnh A/B/C' : 'Ôn từ đã lưu'} · ${quiz.correct_answers}/${quiz.total_questions} câu đúng</p>${quiz.answers.map((answer, index) => `<div class="answer-row"><span><strong>${index + 1}. ${e(answer.correct_word || answer.vocabulary_id?.word || 'Từ vựng đã xóa')}</strong><small>${e(answer.vocabulary_id?.meaning_vi || '')}</small><small>Đã chọn: ${e(answer.selected)}</small></span><span class="pill ${answer.is_correct ? 'green' : 'red'}">${answer.is_correct ? 'Đúng' : 'Sai'}</span></div>`).join('')}`;
  });
}

async function handleAction(action, id) {
  if (action === 'toggle-image') {
    const image = state.quizImages.find((item) => item._id === id);
    if (image) confirmAction(image.enabled ? 'Tạm ngưng ảnh' : 'Kích hoạt ảnh', image.enabled ? 'Ảnh sẽ không được chọn vào đề mới. Bài đang làm vẫn giữ nguyên ảnh.' : 'Đưa ảnh này trở lại ngân hàng trắc nghiệm?', async () => { await request(`/admin/quiz-images/${id}`, { method: 'PATCH', body: { enabled: !image.enabled } }); await loadQuizImages(); notice('Đã cập nhật trạng thái ảnh.'); });
    return;
  }
  const user = state.users.find((row) => row._id === id);
  const word = state.vocabularies.find((row) => row._id === id);
  if (action === 'detail-user') return userDetail(id);
  if (action === 'edit-user') return openUser(user);
  if (action === 'password-user' && user) {
    $('passwordForm').reset(); $('passwordFormError').textContent = ''; $('passwordUserId').value = id; $('passwordTarget').textContent = `Tài khoản: ${user.full_name} (@${user.username})`; $('passwordDialog').showModal();
  }
  if (action === 'block-user' && user) confirmAction(user.is_active ? 'Khóa tài khoản' : 'Mở tài khoản', `${user.is_active ? 'Khóa' : 'Mở lại'} tài khoản @${user.username}? ${user.is_active ? 'Người dùng sẽ mất quyền truy cập và các phiên hiện tại sẽ kết thúc.' : 'Người dùng sẽ có thể đăng nhập trở lại.'}`, async () => { await request(`/admin/users/${id}`, { method: 'PATCH', body: { is_active: !user.is_active } }); await loadUsers(); notice('Đã cập nhật trạng thái tài khoản.'); });
  if (action === 'edit-word') openVocabulary(word);
  if (action === 'delete-word' && word) confirmAction('Xóa từ vựng', `Xóa “${word.word}” khỏi kho từ dùng chung? Từ đã được lưu hoặc có lịch sử học sẽ không thể xóa.`, async () => { await request(`/admin/vocabularies/${id}`, { method: 'DELETE' }); await loadVocabularies(); notice('Đã xóa từ vựng.'); });
  if (action === 'detail-quiz') return quizDetail(id);
  if (action === 'detail-recognition') {
    const row = state.recognitions.find((item) => item._id === id);
    return detail('Kết quả nhận diện', async () => `${person(row.user_id)}<p class="muted" style="margin-top:12px">${dateText(row.created_at)}</p><div class="detail-section"><table><thead><tr><th>Vật thể</th><th>Độ tin cậy</th><th>Khung vị trí</th></tr></thead><tbody>${row.detections.map((item) => `<tr><td>${e(item.label)}</td><td>${Math.round(item.confidence * 100)}%</td><td>${e((item.bbox || []).map((value) => Math.round(value)).join(', '))}</td></tr>`).join('') || empty('Không tìm thấy vật thể.', 3)}</tbody></table></div>`);
  }
}

export function installPageEvents() {
  $('addQuizImage').addEventListener('click', () => { $('quizImageForm').reset(); $('quizImageFormError').textContent = ''; $('quizImagePreview').classList.add('hidden'); $('quizImageDialog').showModal(); });
  let previewUrl;
  $('quizImageFile').addEventListener('change', () => { if (previewUrl) URL.revokeObjectURL(previewUrl); const file = $('quizImageFile').files[0]; $('quizImagePreview').classList.toggle('hidden', !file); if (file) { previewUrl = URL.createObjectURL(file); $('quizImagePreview').src = previewUrl; } });
  $('quizImageDialog').addEventListener('close', () => { if (previewUrl) { URL.revokeObjectURL(previewUrl); previewUrl = null; } $('quizImagePreview').removeAttribute('src'); });
  $('quizImageForm').addEventListener('submit', (event) => { event.preventDefault(); busy($('saveQuizImageButton'), async () => { $('quizImageFormError').textContent = ''; const file = $('quizImageFile').files[0]; if (!file || file.size > 5 * 1024 * 1024) { $('quizImageFormError').textContent = 'Chọn ảnh JPG/PNG không quá 5 MB.'; return; } const form = new FormData(); form.append('image', file); form.append('vocabulary_id', $('quizImageVocabulary').value); try { await request('/admin/quiz-images', { method: 'POST', body: form }, 70000); $('quizImageDialog').close(); await loadQuizImages(); notice('Đã thêm ảnh vào ngân hàng.'); } catch (error) { $('quizImageFormError').textContent = error.message; } }); });
  $('addUser').addEventListener('click', () => openUser()); $('addVocabulary').addEventListener('click', () => openVocabulary());
  for (const [key, ids] of Object.entries({ users: ['userSearch', 'userRoleFilter', 'userStatusFilter'], vocabularies: ['vocabularySearch', 'categoryFilter'], quizzes: ['quizSearch', 'quizResultFilter', 'quizModeFilter'], recognitions: ['recognitionSearch', 'recognitionResultFilter'], quizimages: ['quizImageSearch', 'quizImageStatus'] })) for (const id of ids) $(id).addEventListener('input', () => { state.pages[key] = 1; renderers[key](); });
  document.addEventListener('click', (event) => {
    const close = event.target.closest('[data-close]'); if (close) $(close.dataset.close).close();
    const page = event.target.closest('[data-pagination]'); if (page && !page.disabled) { state.pages[page.dataset.pagination] += Number(page.dataset.delta); renderers[page.dataset.pagination](); }
    const action = event.target.closest('[data-action]'); if (action && !action.disabled) handleAction(action.dataset.action, action.dataset.id).catch((error) => notice(error.message, true));
  });
  $('confirmForm').addEventListener('submit', (event) => { event.preventDefault(); busy($('confirmButton'), async () => { $('confirmError').textContent = ''; try { await state.confirmAction(); $('confirmDialog').close(); } catch (error) { $('confirmError').textContent = error.message; } }); });
  $('userForm').addEventListener('submit', (event) => { event.preventDefault(); busy($('saveUserButton'), async () => {
    $('userFormError').textContent = '';
    const id = $('userId').value;
    const body = { username: $('userUsername').value.trim(), full_name: $('userFullName').value.trim(), role: $('userRole').value, is_active: $('userActive').value === 'true' };
    if (!id) body.password = $('userPassword').value;
    try {
      await request(`/admin/users${id ? `/${id}` : ''}`, { method: id ? 'PATCH' : 'POST', body });
      if (id === state.profile.id) { state.profile = await request('/auth/profile'); $('adminName').textContent = state.profile.full_name; $('adminInitial').textContent = Array.from(state.profile.full_name)[0].toUpperCase(); }
      $('userDialog').close(); $('userPassword').value = ''; await loadUsers(); notice(id ? 'Đã cập nhật tài khoản.' : 'Đã tạo tài khoản.');
    } catch (error) { $('userFormError').textContent = error.message; }
  }); });
  $('passwordForm').addEventListener('submit', (event) => { event.preventDefault(); busy($('resetPasswordButton'), async () => {
    $('passwordFormError').textContent = '';
    if ($('newPassword').value !== $('confirmPassword').value) { $('passwordFormError').textContent = 'Mật khẩu xác nhận không khớp.'; return; }
    try { const result = await request(`/admin/users/${$('passwordUserId').value}/reset-password`, { method: 'POST', body: { password: $('newPassword').value } }); $('passwordDialog').close(); $('passwordForm').reset(); if (result.self) logout('Đã đổi mật khẩu. Vui lòng đăng nhập lại.'); else notice(result.message); } catch (error) { $('passwordFormError').textContent = error.message; }
  }); });
  $('vocabularyForm').addEventListener('submit', (event) => { event.preventDefault(); busy($('saveVocabularyButton'), async () => {
    $('vocabularyFormError').textContent = ''; const id = $('vocabularyId').value;
    const body = { word: $('word').value.trim(), label: $('label').value.trim(), meaning_vi: $('meaning').value.trim(), pronunciation: $('pronunciation').value.trim(), category: $('category').value.trim(), example_en: $('exampleEn').value.trim(), example_vi: $('exampleVi').value.trim() };
    try { await request(`/admin/vocabularies${id ? `/${id}` : ''}`, { method: id ? 'PATCH' : 'POST', body }); $('vocabularyDialog').close(); await loadVocabularies(); notice(id ? 'Đã cập nhật từ vựng.' : 'Đã thêm từ vựng.'); } catch (error) { $('vocabularyFormError').textContent = error.message; }
  }); });
}
