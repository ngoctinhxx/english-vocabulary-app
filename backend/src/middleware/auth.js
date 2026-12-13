const jwt = require('jsonwebtoken');
const User = require('../models/User');

async function auth(req, res, next) {
  try {
    const header = req.headers.authorization || '';
    const token = header.startsWith('Bearer ') ? header.slice(7) : null;
    if (!token) return res.status(401).json({ message: 'Vui lòng đăng nhập.' });
    const payload = jwt.verify(token, process.env.JWT_SECRET);
    const user = await User.findById(payload.sub).select('+session_version');
    if (!user) return res.status(401).json({ message: 'Tài khoản không tồn tại.' });
    if (user.is_active === false) return res.status(403).json({ message: 'Tài khoản đã bị khóa. Vui lòng liên hệ quản trị viên.' });
    if ((payload.ver || 0) !== (user.session_version || 0)) return res.status(401).json({ message: 'Mật khẩu đã thay đổi. Vui lòng đăng nhập lại.' });
    req.user = user;
    next();
  } catch (error) {
    return res.status(401).json({ message: 'Phiên đăng nhập không hợp lệ hoặc đã hết hạn.' });
  }
}

module.exports = auth;
