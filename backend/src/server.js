const dns = require('dns');
dns.setServers(['8.8.8.8']);

require('dotenv').config();
const express = require('express');
const cors = require('cors');
const connectDB = require('./config/db');
const authRoutes = require('./routes/authRoutes.js'); // Added .js
const jobRoutes = require('./routes/jobRoutes.js');   // Added .js
const workerRoutes = require('./routes/workerRoutes.js'); // Added .js
const chatRoutes = require('./routes/chatRoutes.js'); // Added .js

const app = express();
const PORT = process.env.PORT || 3000;

app.use(cors());
app.use(express.json());

// Routes
app.use('/api', authRoutes);
app.use('/api', jobRoutes);
app.use('/api', workerRoutes);
app.use('/api', chatRoutes);

// Database Connection
connectDB().catch((err) => {
    console.error('❌ DB Error: ', err);
});

// Start Server
app.listen(PORT, () => {
    console.log(`🚀 Backend running on http://localhost:${PORT}`);
});