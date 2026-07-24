const mongoose = require('mongoose');

const itemSchema = new mongoose.Schema({
  product: {
    barcode: String,
    name: String,
    brand: String,
    price: Number,
    image: String,
    category: String,
  },
  quantity: {
    type: Number,
    required: true,
  },
});

const receiptSchema = new mongoose.Schema(
  {
    receiptId: {
      type: String,
      required: true,
      unique: true,
    },
    userId: {
      type: String,
      required: true,
      default: 'default_user',
    },
    items: [itemSchema],
    subtotal: {
      type: Number,
      required: true,
    },
    gst: {
      type: Number,
      required: true,
    },
    grandTotal: {
      type: Number,
      required: true,
    },
    paymentMethod: {
      type: String,
      required: true,
    },
    blockchainStatus: {
      type: String,
      enum: ['Pending', 'Verified', 'Failed'],
      default: 'Verified',
    },
    transactionHash: {
      type: String,
      required: true,
    },
    contractId: {
      type: String,
      required: true,
    },
    receiptHash: {
      type: String,
    },
    network: {
      type: String,
      default: 'testnet',
    },
    verifiedAt: {
      type: Date,
      default: Date.now,
    },
  },
  {
    timestamps: true,
  }
);

module.exports = mongoose.model('Receipt', receiptSchema);
