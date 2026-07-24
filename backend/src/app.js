const express = require('express');
const cors = require('cors');

const blockchainRoutes = require('./routes/blockchainRoutes');
const receiptRoutes = require('./routes/receiptRoutes');

const app = express();

app.use(cors());
app.use(express.json());

// Routes
app.use('/api/blockchain', blockchainRoutes);
app.use('/api/receipts', receiptRoutes);

app.get('/health', (req, res) => {
  res.status(200).json({ status: 'ok', service: 'selfcart-backend' });
});

module.exports = app;
