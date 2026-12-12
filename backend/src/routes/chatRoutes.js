const express = require('express');
const { GoogleGenAI } = require('@google/genai'); // New SDK
const Job = require('../models/Job'); 
const WorkerProfile = require('../models/WorkerProfile'); 

const router = express.Router();

// Initialize the new GenAI client
const ai = new GoogleGenAI({ apiKey: process.env.GEMINI_API_KEY });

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

        // 3. BUILD THE PROMPT
        const prompt = `
        You are the SkillsShare AI assistant. You ONLY answer questions based on the data provided below. 
        If the user asks something not in the data, you must politely say: "I don't have information about that in the SkillsShare system."
        Keep answers brief, friendly, and professional.
        
        CURRENT JOBS:
        ${jobContext || "No jobs available currently."}
        
        CURRENT WORKERS:
        ${workerContext || "No workers available currently."}
        
        User Question: ${message}
        `;

        // 4. CALL GEMINI (Using the new SDK syntax)
        const response = await ai.models.generateContent({
            model: 'gemini-2.0-flash', // Using a stable model
            contents: prompt,
        });

        // 5. SEND BACK TO FLUTTER
        res.json({ reply: response.text });

    } catch (error) {
        console.error("Gemini Error:", error);
        res.status(500).json({ error: 'AI failed to respond. Check backend logs.' });
    }
});

module.exports = router;