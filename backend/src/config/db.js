const mongoose = require('mongoose');

async function connectDatabase() {
  const uri = process.env.MONGODB_URI;
  if (!uri || !/^mongodb(\+srv)?:\/\//.test(uri)) {
    throw new Error('MONGODB_URI không hợp lệ. Hãy dùng connection string mongodb:// hoặc mongodb+srv://.');
  }
  mongoose.set('strictQuery', true);
  await mongoose.connect(uri, {
    dbName: process.env.MONGODB_DB_NAME || 'english_vocabulary',
    serverSelectionTimeoutMS: 10000,
  });
  console.log(`MongoDB connected (database: ${mongoose.connection.name})`);
}

module.exports = connectDatabase;
