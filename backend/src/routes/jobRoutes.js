const express = require('express');
const router = express.Router();
const Job = require('../models/Job.js'); // Make sure .js is here

// GET all jobs
router.get('/jobs', async (req, res) => {
    try {
        const jobs = await Job.find();
        res.json(jobs);
    } catch (err) {
        res.status(500).json({ error: "Failed to fetch jobs" });
    }
});

// POST a new job
router.post('/jobs', async (req, res) => {
    try {
        const newJob = await Job.create(req.body);
        res.status(201).json(newJob);
    } catch (err) {
        res.status(500).json({ error: "Failed to create job" });
    }
});

module.exports = router;