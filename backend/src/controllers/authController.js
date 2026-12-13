const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const User = require('../models/User');

function tokenFor(user) {
  return jwt.sign({ sub: user._id.toString(), role: user.role, ver: user.session_version || 0 }, process.env.JWT_SECRET, {
    expiresIn: process.env.JWT_EXPIRES_IN || '7d',
  });
}

exports.register = async (req, res, next) => {
  try {
    const { username, password, full_name } = req.body;
    if (!username || !password || !full_name) return res.status(400).json({ message: 'Vui lòng nhập đủ thông tin.' });
    if (password.length < 6) return res.status(400).json({ message: 'Mật khẩu cần ít nhất 6 ký tự.' });
    const normalized = username.trim().toLowerCase();
    if (await User.exists({ username: normalized })) return res.status(409).json({ message: 'Tên đăng nhập đã tồn tại.' });
    const user = await User.create({ username: normalized, full_name, password_hash: await bcrypt.hash(password, 10) });
    res.status(201).json({ token: tokenFor(user), user: { id: user._id, username: user.username, full_name: user.full_name, role: user.role } });
  } catch (error) { next(error); }
};

exports.login = async (req, res, next) => {
  try {
    const { username, password } = req.body;
    if (!username || !password) return res.status(400).json({ message: 'Vui lòng nhập tên đăng nhập và mật khẩu.' });
    const user = await User.findOne({ username: username.trim().toLowerCase() }).select('+password_hash +session_version');
    if (!user || !(await bcrypt.compare(password, user.password_hash))) return res.status(401).json({ message: 'Tên đăng nhập hoặc mật khẩu không đúng.' });
    if (user.is_active === false) return res.status(403).json({ message: 'Tài khoản đã bị khóa. Vui lòng liên hệ quản trị viên.' });
    if (req.adminLogin && user.role !== 'admin') return res.status(403).json({ message: 'Tài khoản người học không có quyền vào trang quản trị.' });
    res.json({ token: tokenFor(user), user: { id: user._id, username: user.username, full_name: user.full_name, role: user.role } });
  } catch (error) { next(error); }
};

exports.profile = (req, res) => res.json({ id: req.user._id, username: req.user.username, full_name: req.user.full_name, role: req.user.role, created_at: req.user.created_at });
