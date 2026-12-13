require('dotenv').config();
const bcrypt = require('bcryptjs');
const connectDatabase = require('../src/config/db');
const User = require('../src/models/User');

async function createAdmin() {
  const username = process.env.ADMIN_USERNAME?.trim().toLowerCase();
  const password = process.env.ADMIN_PASSWORD;
  const fullName = process.env.ADMIN_FULL_NAME || 'Quản trị viên';
  if (!username || !password || password.length < 8) throw new Error('Cần ADMIN_USERNAME và ADMIN_PASSWORD dài ít nhất 8 ký tự trong .env.');
  await connectDatabase();
  const passwordHash = await bcrypt.hash(password, 10);
  const user = await User.findOneAndUpdate(
    { username },
    { username, full_name: fullName, password_hash: passwordHash, role: 'admin' },
    { upsert: true, returnDocument: 'after', setDefaultsOnInsert: true },
  );
  console.log(`Admin ready: ${user.username}`);
  process.exit(0);
}

createAdmin().catch((error) => { console.error(error.message); process.exit(1); });
