const mongoose = require('mongoose');

const connectDB = async () => {
  try {
    const conn = await mongoose.connect(process.env.MONGO_URI || 'mongodb://127.0.0.1:27017/agridrone_db');
    console.log(`====================================================`);
    console.log(` MongoDB Connected Successfully to: ${conn.connection.host}`);
    console.log(` Database: ${conn.connection.name}`);
    console.log(` View your collections in MongoDB Compass at:`);
    console.log(` ${process.env.MONGO_URI || 'mongodb://127.0.0.1:27017/agridrone_db'}`);
    console.log(`====================================================`);
  } catch (error) {
    console.error(`MongoDB Connection Error: ${error.message}`);
    console.log('Ensure MongoDB service is running or check your connection URI.');
    // Do not terminate process so demo API responses can still serve
  }
};

module.exports = connectDB;
