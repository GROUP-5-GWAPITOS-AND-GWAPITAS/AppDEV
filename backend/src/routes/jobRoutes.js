const express = require('express');
const router = express.Router();
const Job = require('../models/Job.js'); // Assuming you have a Job model

// POST a new job
router.post('/jobs', async (req, res) => {
    try {
        const { title, description, category, budget, location } = req.body;
        
        const newJob = new Job({
            title,
            description,
            category,
            budget,
            location,
            status: "Finding pros..."
            // clientId: req.user.id // If you have auth middleware
        });

        await newJob.save();
        res.status(201).json({ message: "Job created", job: newJob });
    } catch (error) {
        console.error(error);
        res.status(500).json({ error: "Failed to create job" });
    }
});

module.exports = router;