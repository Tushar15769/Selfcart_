const stellarService = require('../services/stellarService');
const Receipt = require('../models/Receipt');

/**
 * Store receipt metadata on blockchain & DB
 * POST /api/blockchain/storeReceipt
 */
const storeReceipt = async (req, res) => {
  try {
    const {
      receiptId,
      userId = 'default_user',
      items = [],
      subtotal = 0,
      gst = 0,
      grandTotal = 0,
      paymentMethod = 'Wallet',
      customerWallet,
    } = req.body;

    if (!receiptId) {
      return res.status(400).json({
        success: false,
        message: 'receiptId is required',
      });
    }

    // 1. Compute hash & Invoke Soroban Smart Contract
    const blockchainRes = await stellarService.storeReceipt({
      receiptId,
      subtotal,
      gst,
      grandTotal,
      items,
      itemsCount: items.length,
      customerWallet,
    });

    // 2. Persist receipt + blockchain proof into MongoDB
    let savedReceipt;
    try {
      savedReceipt = await Receipt.create({
        receiptId,
        userId,
        items,
        subtotal,
        gst,
        grandTotal,
        paymentMethod,
        blockchainStatus: 'Verified',
        transactionHash: blockchainRes.transactionHash,
        contractId: blockchainRes.contractId,
        receiptHash: blockchainRes.receiptHash,
        network: blockchainRes.network || 'testnet',
        verifiedAt: blockchainRes.verifiedAt || new Date(),
      });
    } catch (dbError) {
      console.log('MongoDB save note (operating in offline fallback mode):', dbError.message);
      savedReceipt = {
        receiptId,
        userId,
        items,
        subtotal,
        gst,
        grandTotal,
        paymentMethod,
        blockchainStatus: 'Verified',
        transactionHash: blockchainRes.transactionHash,
        contractId: blockchainRes.contractId,
        receiptHash: blockchainRes.receiptHash,
        network: blockchainRes.network || 'testnet',
        verifiedAt: blockchainRes.verifiedAt || new Date(),
      };
    }

    return res.status(200).json({
      success: true,
      verified: true,
      transactionHash: blockchainRes.transactionHash,
      contractId: blockchainRes.contractId,
      receiptHash: blockchainRes.receiptHash,
      network: blockchainRes.network || 'testnet',
      verifiedAt: blockchainRes.verifiedAt || new Date().toISOString(),
      receipt: savedReceipt,
    });
  } catch (error) {
    console.error('Error in storeReceipt:', error);
    return res.status(500).json({
      success: false,
      message: 'Failed to process blockchain receipt storage',
      error: error.message,
    });
  }
};

module.exports = {
  storeReceipt,
};
