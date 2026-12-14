const express = require('express');
const router = express.Router();
const Job = require('../models/Job.js');

// GET all jobs (optionally filtered by clientId and/or status)
router.get('/jobs', async (req, res) => {
    try {
        const filter = {};
        if (req.query.clientId) {
            filter.clientId = req.query.clientId;
        }
        if (req.query.status) {
            filter.status = String(req.query.status).trim();
        }
        const jobs = await Job.find(filter)
            .populate('clientId', 'name')
            .sort({ createdAt: -1 });
        res.json(jobs);
    } catch (err) {
        res.status(500).json({ error: 'Failed to fetch jobs' });
    }
});

// POST a new job (defaults to pending_admin for admin review)
router.post('/jobs', async (req, res) => {
    try {
        const payload = {
            ...req.body,
            status: req.body.status || 'pending_admin'
        };
        const newJob = await Job.create(payload);
        res.status(201).json(newJob);
    } catch (err) {
        res.status(500).json({ error: 'Failed to create job' });
    }
});

// PUT update job status (Admin approval: open / rejected, or workflow updates)
router.put('/jobs/:id/status', async (req, res) => {
    try {
        const { status } = req.body;
        const allowedStatuses = ['open', 'rejected', 'pending_admin', 'in_progress', 'completed'];
        if (!status || !allowedStatuses.includes(status)) {
            return res.status(400).json({
                error: 'Invalid status. Expected "open" or "rejected".'
            });
        }

        const updatedJob = await Job.findByIdAndUpdate(
            req.params.id,
            { status },
            { new: true }
        );
        if (!updatedJob) {
            return res.status(404).json({ error: 'Job not found' });
        }

        res.json({
            message: `Job status updated to ${status}`,
            job: updatedJob
        });
    } catch (err) {
        res.status(500).json({ error: 'Failed to update job status' });
    }
});

// PUT update a job (general updates)
router.put('/jobs/:id', async (req, res) => {
    try {
        const updatedJob = await Job.findByIdAndUpdate(
            req.params.id,
            req.body,
            { new: true }
        );
        if (!updatedJob) {
            return res.status(404).json({ error: 'Job not found' });
        }
        res.json(updatedJob);
    } catch (err) {
        res.status(500).json({ error: 'Failed to update job' });
    }
});

// POST apply to a job
router.post('/jobs/:jobId/apply', async (req, res) => {
    try {
        const { workerId } = req.body;
        if (!workerId) {
            return res.status(400).json({ error: 'workerId is required' });
        }

        const job = await Job.findById(req.params.jobId);
        if (!job) {
            return res.status(404).json({ error: 'Job not found' });
        }

        const alreadyApplied = (job.applicants || []).some(
            (a) => String(a.workerId) === String(workerId)
        );
        if (alreadyApplied) {
            return res.status(400).json({ error: 'You have already applied to this job.' });
        }

        job.applicants.push({
            workerId: String(workerId),
            status: 'pending',
            appliedAt: new Date()
        });
        await job.save();

        res.status(201).json({
            message: 'Application submitted successfully',
            job
        });
    } catch (err) {
        res.status(500).json({ error: 'Failed to apply for job' });
    }
});

// GET all applications for a worker
router.get('/workers/:workerId/applications', async (req, res) => {
    try {
        const workerId = String(req.params.workerId);
        const jobs = await Job.find({ 'applicants.workerId': workerId })
            .populate('clientId', 'name');

        const applications = jobs.map((job) => {
            const applicant = (job.applicants || []).find(
                (a) => String(a.workerId) === workerId
            );
            return {
                jobId: job._id,
                title: job.title,
                description: job.description,
                location: job.location,
                budget: job.budget,
                jobStatus: job.status,
                status: applicant ? applicant.status : 'pending',
                appliedAt: applicant ? applicant.appliedAt : null,
                clientId: job.clientId ? job.clientId._id : null,
                clientName: job.clientId ? job.clientId.name : 'Unknown Client'
            };
        });

        res.json(applications);
    } catch (err) {
        res.status(500).json({ error: 'Failed to fetch worker applications' });
    }
});

module.exports = router;
