const express = require('express');
const { GoogleGenerativeAI } = require('@google/generative-ai');
const Job = require('../models/Job'); 
const WorkerProfile = require('../models/WorkerProfile'); 

const router = express.Router();

// Initialize Gemini with your free key
const genAI = new GoogleGenerativeAI(process.env.GEMINI_API_KEY);

router.post('/chat', async (req, res) => {
    const { message } = req.body;
    if (!message) return res.status(400).json({ error: 'Message is required' });

    try {
        // 1. FETCH YOUR SYSTEM DATA (RAG Retrieval)
        const jobs = await Job.find().limit(10); 
        const workers = await WorkerProfile.find().limit(10).populate('userId', 'name');

        // 2. FORMAT DATA INTO A STRING
        const jobContext = jobs.map(j => `- Job: ${j.title}, Status: ${j.status}, Location: ${j.location || 'Cagayan de Oro'}`).join('\n');
        const workerContext = workers.map(w => `- Worker: ${w.userId?.name || 'Unknown'}, Role: ${w.roleTitle}, Match: ${w.match}%, Skills: ${w.skills?.join(', ')}`).join('\n');

        // 3. BUILD THE SYSTEM PROMPT
        const systemPrompt = `
        You are the SkillsShare AI assistant. You ONLY answer questions based on the data provided below. 
        If the user asks something not in the data, you must politely say: "I don't have information about that in the SkillsShare system."
        Keep answers brief, friendly, and professional.
        
        CURRENT JOBS:
        ${jobContext || "No jobs available currently."}
        
        CURRENT WORKERS:
        ${workerContext || "No workers available currently."}
        `;

        // 4. CALL GEMINI (FIXED MODEL NAME)
        const model = genAI.getGenerativeModel({ model: "gemini-3.5-flash" }); 
        
        const result = await model.generateContent(`${systemPrompt}\n\nUser Question: ${message}`);
        const response = await result.response;
        const reply = response.text();

        // 5. SEND BACK TO FLUTTER
        res.json({ reply });

    } catch (error) {
        console.error("Gemini Error:", error);
        res.status(500).json({ error: 'AI failed to respond. Check backend logs.' });
    }
});

module.exports = router;