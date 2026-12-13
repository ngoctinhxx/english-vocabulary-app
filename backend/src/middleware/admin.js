function admin(req, res, next) {
  if (!req.user || req.user.role !== 'admin') {
    return res.status(403).json({ message: 'Chỉ quản trị viên được thực hiện thao tác này.' });
  }
  next();
}

module.exports = admin;
