require('dotenv').config();
const express = require('express');
const cors = require('cors');
const path = require('path');
const routes = require('./routes');
const { notFound, errorHandler } = require('./middleware/errorHandler');

const app = express();
app.use(cors());
app.use(express.json({ limit: '1mb' }));
app.get('/health', (req, res) => res.json({ status: 'ok' }));
app.use('/admin', express.static(path.join(__dirname, '../../app/admin-web')));
app.use('/quiz-images', express.static(path.join(__dirname, '../public/quiz-images'), { maxAge: '1d', index: false, dotfiles: 'deny' }));
app.use('/api', routes);
app.use(notFound);
app.use(errorHandler);
module.exports = app;
