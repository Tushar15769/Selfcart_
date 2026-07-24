const express = require('express');
const router = express.Router();
const { storeReceipt } = require('../controllers/blockchainController');

router.post('/storeReceipt', storeReceipt);

module.exports = router;
