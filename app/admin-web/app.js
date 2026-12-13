import { $, state, request, notice, logout, busy } from './core.js';
import { loaders, installPageEvents } from './pages.js';

const pages = {
  dashboard: ['Tổng quan', 'Tổng quan hệ thống', 'Theo dõi người học, nội dung và hoạt động tại một nơi.', 'DỮ LIỆU TOÀN HỆ THỐNG'],
  users: ['Người dùng', 'Quản lý người dùng', 'Tài khoản, phân quyền và trạng thái truy cập.', 'TÀI KHOẢN & PHÂN QUYỀN'],
  vocabularies: ['Kho từ vựng', 'Quản lý kho từ vựng', 'Từ điển dùng chung cho nhận diện và học tập.', 'NỘI DUNG HỌC TẬP'],
  quizimages: ['Ảnh trắc nghiệm', 'Ngân hàng ảnh trắc nghiệm', 'Ảnh dùng chung cho đề ngẫu nhiên 5–10 câu, mỗi câu có 3 lựa chọn A/B/C.', 'NỘI DUNG KIỂM TRA'],
  quizzes: ['Lịch sử ôn tập', 'Kết quả ôn tập', '100 lượt ôn gần nhất và đáp án từng câu.', 'HOẠT ĐỘNG HỌC TẬP'],
  recognitions: ['Lịch sử nhận diện', 'Lịch sử nhận diện', '200 lần nhận diện gần nhất, vật thể và độ tin cậy.', 'KHÁM PHÁ QUA HÌNH ẢNH'],
  system: ['Trạng thái hệ thống', 'Trạng thái hệ thống', 'Kiểm tra kết nối thực tế tới API, cơ sở dữ liệu và AI.', 'VẬN HÀNH HỆ THỐNG'],
};
let loadTicket = 0;

async function showPage(key) {
  if (!state.token || !state.profile) return;
  key = Object.hasOwn(pages, key) ? key : 'dashboard';
  state.page = key;
  $('notice').classList.add('hidden');
  const ticket = ++loadTicket;
  document.querySelectorAll('.page').forEach((page) => page.classList.toggle('hidden', page.id !== `${key}Page`));
  document.querySelectorAll('[data-page]').forEach((button) => { button.classList.toggle('active', button.dataset.page === key); if (button.dataset.page === key) button.setAttribute('aria-current', 'page'); else button.removeAttribute('aria-current'); });
  const [breadcrumb, title, subtitle, eyebrow] = pages[key];
  $('breadcrumbPage').textContent = breadcrumb; $('pageTitle').textContent = title;
  $('pageSubtitle').textContent = subtitle; $('pageEyebrow').textContent = eyebrow;
  document.title = `${breadcrumb} · VocaLens Admin`;
  $('sidebar').classList.remove('open'); $('menuButton').setAttribute('aria-expanded', 'false');
  $('pageLoading').classList.remove('hidden'); $('refreshButton').disabled = true;
  try { await loaders[key](); }
  catch (error) { if (state.token) notice(error.message, true); }
  finally { if (ticket === loadTicket) { $('pageLoading').classList.add('hidden'); $('refreshButton').disabled = false; } }
}

function navigate(key) {
  if (location.hash === `#${key}`) showPage(key); else location.hash = key;
}

async function startApp() {
  if (!state.token) return;
  try {
    state.profile = await request('/auth/profile');
    if (state.profile.role !== 'admin') { logout('Tài khoản người học không có quyền quản trị. Vui lòng mở ứng dụng VocaLens.'); return; }
    sessionStorage.setItem('vocalens_admin_token', state.token); localStorage.removeItem('admin_token');
    $('loginView').classList.add('hidden'); $('appView').classList.remove('hidden');
    $('adminName').textContent = state.profile.full_name; $('adminInitial').textContent = Array.from(state.profile.full_name)[0].toUpperCase();
    $('password').value = '';
    await showPage(location.hash.slice(1) || 'dashboard');
  } catch (error) { if (state.token) $('loginError').textContent = error.message; }
}

$('loginForm').addEventListener('submit', (event) => {
  event.preventDefault(); $('loginError').textContent = '';
  busy($('loginButton'), async () => {
    try {
      const result = await request('/admin/auth/login', { method: 'POST', body: { username: $('username').value.trim(), password: $('password').value } });
      if (result.user.role !== 'admin') throw new Error('Tài khoản này không có quyền quản trị.');
      state.token = result.token; await startApp();
    } catch (error) { $('loginError').textContent = error.message; }
  });
});
$('logoutButton').addEventListener('click', () => { logout(); document.title = 'VocaLens Admin'; });
$('refreshButton').addEventListener('click', () => showPage(state.page));
$('togglePassword').addEventListener('click', () => { const hidden = $('password').type === 'password'; $('password').type = hidden ? 'text' : 'password'; $('togglePassword').setAttribute('aria-label', hidden ? 'Ẩn mật khẩu' : 'Hiện mật khẩu'); });
$('menuButton').addEventListener('click', () => { const open = $('sidebar').classList.toggle('open'); $('menuButton').setAttribute('aria-expanded', String(open)); });
document.addEventListener('click', (event) => { const button = event.target.closest('[data-page], [data-go]'); if (button) navigate(button.dataset.page || button.dataset.go); });
window.addEventListener('hashchange', () => showPage(location.hash.slice(1)));
installPageEvents();
startApp();
