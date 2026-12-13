export const $ = (id) => document.getElementById(id);
export const state = {
  token: sessionStorage.getItem('vocalens_admin_token') || localStorage.getItem('admin_token'),
  profile: null, page: 'dashboard', users: [], vocabularies: [], quizzes: [], recognitions: [], quizImages: [],
  pages: { users: 1, vocabularies: 1, quizzes: 1, recognitions: 1, quizimages: 1 }, confirmAction: null,
};

export function escapeHtml(value) {
  const node = document.createElement('span');
  node.textContent = value ?? '';
  return node.innerHTML;
}

export function icon(name) { return `<img src="assets/icons/lucide/${name}.svg" alt="">`; }
export function dateText(value) {
  const date = new Date(value);
  return value && !Number.isNaN(date.getTime()) ? new Intl.DateTimeFormat('vi-VN', { dateStyle: 'medium', timeStyle: 'short' }).format(date) : '—';
}
export function rolePill(role) { return `<span class="pill ${role === 'admin' ? 'purple' : 'gray'}">${role === 'admin' ? 'Quản trị viên' : 'Người học'}</span>`; }
export function statusPill(active) { return `<span class="pill ${active ? 'green' : 'red'}">${active ? 'Đang hoạt động' : 'Đã khóa'}</span>`; }
export function person(user) {
  return `<div class="person-cell"><span class="avatar small">${escapeHtml(Array.from(user?.full_name || '?')[0].toUpperCase())}</span><span><strong>${escapeHtml(user?.full_name || 'Tài khoản đã xóa')}</strong><small>@${escapeHtml(user?.username || '—')}</small></span></div>`;
}
export function empty(message, columns) { return `<tr><td colspan="${columns}" class="empty">${icon('layers')}${escapeHtml(message)}</td></tr>`; }

let noticeTimer;
export function notice(message, bad = false) {
  clearTimeout(noticeTimer);
  $('notice').textContent = message;
  $('notice').className = `notice${bad ? ' bad' : ''}`;
  noticeTimer = setTimeout(() => $('notice').classList.add('hidden'), 7000);
}

export function logout(message = '') {
  state.token = null; state.profile = null;
  state.users = []; state.vocabularies = []; state.quizzes = []; state.recognitions = [];
  state.quizImages = [];
  sessionStorage.removeItem('vocalens_admin_token'); localStorage.removeItem('admin_token');
  document.querySelectorAll('dialog[open]').forEach((dialog) => dialog.close());
  document.querySelectorAll('dialog form').forEach((form) => form.reset());
  for (const id of ['userRows', 'vocabularyRows', 'quizRows', 'recognitionRows', 'quizImageRows', 'detailBody', 'statGrid', 'recentUsers', 'recentQuizzes']) $(id).replaceChildren();
  $('appView').classList.add('hidden'); $('loginView').classList.remove('hidden');
  $('password').value = ''; $('loginError').textContent = message;
  $('sidebar').classList.remove('open');
}

export async function request(path, options = {}, timeoutMs = 15000) {
  const requestToken = state.token;
  const controller = new AbortController();
  const timer = setTimeout(() => controller.abort(), timeoutMs);
  const multipart = options.body instanceof FormData;
  try {
    const response = await fetch(`/api${path}`, {
      ...options, signal: controller.signal,
      headers: { ...(multipart ? {} : { 'Content-Type': 'application/json' }), ...(state.token ? { Authorization: `Bearer ${state.token}` } : {}), ...options.headers },
      body: options.body === undefined ? undefined : multipart ? options.body : JSON.stringify(options.body),
    });
    const body = response.status === 204 ? null : await response.json().catch(() => null);
    if (!response.ok) {
      if (state.token && [401, 403].includes(response.status) && path !== '/admin/auth/login') logout(body?.message || 'Phiên quản trị đã kết thúc. Vui lòng đăng nhập lại.');
      throw new Error(body?.message || `Yêu cầu thất bại (${response.status}).`);
    }
    if (requestToken && state.token !== requestToken) throw new Error('Phiên đăng nhập đã thay đổi.');
    return body;
  } catch (error) {
    if (error.name === 'AbortError') throw new Error('Máy chủ phản hồi quá lâu. Hãy thử lại.');
    if (error instanceof TypeError) throw new Error('Không kết nối được máy chủ. Hãy kiểm tra dịch vụ server.');
    throw error;
  } finally { clearTimeout(timer); }
}

export async function busy(button, action) {
  if (button.disabled) return;
  const original = button.innerHTML;
  button.disabled = true; button.textContent = 'Đang xử lý…';
  try { return await action(); } finally { button.disabled = false; button.innerHTML = original; }
}

export function actionButton(action, id, image, label, disabled = false) {
  return `<button type="button" class="icon-button${action === 'block-user' || action === 'delete-word' ? ' danger' : ''}" data-action="${action}" data-id="${escapeHtml(id)}" title="${escapeHtml(label)}" aria-label="${escapeHtml(label)}"${disabled ? ' disabled' : ''}>${icon(image)}</button>`;
}

export function tablePage(key, rows, columns, renderRow, message = 'Chưa có dữ liệu phù hợp.') {
  const pages = Math.max(1, Math.ceil(rows.length / 10));
  const page = state.pages[key] = Math.max(1, Math.min(state.pages[key], pages));
  const ids = { users: 'userRows', vocabularies: 'vocabularyRows', quizzes: 'quizRows', recognitions: 'recognitionRows', quizimages: 'quizImageRows' };
  $(ids[key]).innerHTML = rows.slice((page - 1) * 10, page * 10).map(renderRow).join('') || empty(message, columns);
  $(`${key}Pager`).innerHTML = `<span>${rows.length ? `${(page - 1) * 10 + 1}–${Math.min(page * 10, rows.length)}` : '0'} / ${rows.length} kết quả</span><div class="pager-buttons"><button data-pagination="${key}" data-delta="-1"${page === 1 ? ' disabled' : ''}>Trước</button><span>${page} / ${pages}</span><button data-pagination="${key}" data-delta="1"${page === pages ? ' disabled' : ''}>Sau</button></div>`;
}

export function confirmAction(title, message, action) {
  $('confirmTitle').textContent = title; $('confirmMessage').textContent = message;
  $('confirmButton').textContent = title; $('confirmError').textContent = '';
  state.confirmAction = action; $('confirmDialog').showModal();
}

export async function detail(title, action) {
  $('detailTitle').textContent = title; $('detailBody').textContent = 'Đang tải thông tin…';
  if (!$('detailDialog').open) $('detailDialog').showModal();
  try { const html = await action(); if (state.token) $('detailBody').innerHTML = html; }
  catch (error) { $('detailBody').textContent = error.message; }
}

export const matchSearch = (value, search) => String(value || '').toLocaleLowerCase('vi').includes(search.trim().toLocaleLowerCase('vi'));

