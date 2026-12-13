require('dotenv').config();
const app = require('./app');
const connectDatabase = require('./config/db');

const port = process.env.PORT || 3000;
if (!process.env.MONGODB_URI || !process.env.JWT_SECRET) {
  console.error('Missing MONGODB_URI or JWT_SECRET. Copy .env.example to .env.');
  process.exit(1);
}
connectDatabase().then(() => app.listen(port, () => console.log(`API running at http://localhost:${port}`))).catch((error) => {
  console.error('Cannot connect to MongoDB:', error.message);
  console.error('Với MongoDB Atlas, hãy kiểm tra Database User, Network Access và MONGODB_URI trong .env.');
  process.exit(1);
});
