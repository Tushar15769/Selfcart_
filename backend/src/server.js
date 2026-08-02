require('dotenv').config();
const app = require('./app');
const connectDB = require('./config/db');

const PORT = process.env.PORT || 5001;

// Connect to MongoDB Database
connectDB();

app.listen(PORT, () => {
  console.log(`SelfCart Express Backend running on port ${PORT}`);
});
