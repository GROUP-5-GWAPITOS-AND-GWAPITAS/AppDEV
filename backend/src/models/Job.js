const mongoose = require('mongoose');

const applicantSchema = new mongoose.Schema({
    workerId: { type: String, required: true },
    status: {
        type: String,
        enum: ['pending', 'accepted', 'rejected'],
        default: 'pending'
    },
    appliedAt: { type: Date, default: Date.now }
}, { _id: false });

const Job = mongoose.model('Job', new mongoose.Schema({
    title: { type: String, required: true },
    description: String,
    category: String,
    budget: String,
    location: { type: String, default: 'Your home' },
    status: { type: String, default: 'pending_admin' },
    requiredSkills: [String],
    clientId: { type: mongoose.Schema.Types.ObjectId, ref: 'User' },
    applicants: [applicantSchema]
}));

module.exports = Job;
