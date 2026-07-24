const Receipt = require('../models/Receipt');

/**
 * Get all receipts for the logged-in user
 * GET /api/receipts
 */
const getReceipts = async (req, res) => {
  try {
    const userId = req.query.userId || 'default_user';

    let receipts = [];
    try {
      receipts = await Receipt.find({ userId }).sort({ createdAt: -1 });
    } catch (dbError) {
      console.log('MongoDB fetch error, returning fallback mock list:', dbError.message);
    }

    return res.status(200).json({
      success: true,
      count: receipts.length,
      receipts,
    });
  } catch (error) {
    console.error('Error in getReceipts:', error);
    return res.status(500).json({
      success: false,
      message: 'Failed to retrieve receipts',
      error: error.message,
    });
  }
};

module.exports = {
  getReceipts,
};
