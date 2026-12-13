const express = require('express');
const { GoogleGenAI } = require('@google/genai');
const Job = require('../models/Job.js');
const WorkerProfile = require('../models/WorkerProfile.js');
const Message = require('../models/Message.js');

const router = express.Router();

// Initialize the new GenAI client
const ai = new GoogleGenAI({ apiKey: process.env.GEMINI_API_KEY });

const PRIMARY_MODEL = 'gemini-3.8-flash';
const FALLBACK_MODELS = ['gemini-3.6-flash', 'gemini-3.5-flash'];
const RETRY_DELAYS_MS = [1000, 2000, 4000];
const FRIENDLY_BUSY_MESSAGE =
    'The AI assistant is temporarily busy, please try again later';

const sleep = (ms) => new Promise((resolve) => setTimeout(resolve, ms));

function isServiceUnavailableError(error) {
    if (!error) return false;
    const status = error.status ?? error.statusCode ?? error.code;
    if (status === 503 || status === '503') return true;
    const message = String(error.message || error).toLowerCase();
    return (
        message.includes('503') ||
        message.includes('high demand') ||
        message.includes('service unavailable') ||
        message.includes('overloaded')
    );
}

async function generateWithRetry(model, contents) {
    let lastError;
    for (let attempt = 0; attempt <= RETRY_DELAYS_MS.length; attempt++) {
        try {
            return await ai.models.generateContent({ model, contents });
        } catch (error) {
            lastError = error;
            const shouldRetry =
                isServiceUnavailableError(error) &&
                attempt < RETRY_DELAYS_MS.length;
            if (!shouldRetry) {
                throw error;
            }
            const delayMs = RETRY_DELAYS_MS[attempt];
            console.warn(
                `Gemini 503 on ${model} (retry ${attempt + 1}/${RETRY_DELAYS_MS.length} in ${delayMs}ms)`
            );
            await sleep(delayMs);
        }
    }
    throw lastError;
}

async function generateWithFallback(contents) {
    const modelsToTry = [PRIMARY_MODEL, ...FALLBACK_MODELS];
    let lastError;

    for (const model of modelsToTry) {
        try {
            return await generateWithRetry(model, contents);
        } catch (error) {
            lastError = error;
            const status = error?.status ?? error?.statusCode;
            const canFallback =
                isServiceUnavailableError(error) || status === 404;
            if (!canFallback) {
                throw error;
            }
            console.warn(
                `Model ${model} unavailable after retries; attempting fallback...`
            );
        }
    }

    throw lastError;
}

router.post('/chat', async (req, res) => {
    const { message } = req.body;
    if (!message) return res.status(400).json({ error: 'Message is required' });

    try {
        // 1. FETCH YOUR SYSTEM DATA (RAG Retrieval)
        const jobs = await Job.find().limit(10);
        const workers = await WorkerProfile.find()
            .limit(10)
            .populate('userId', 'name');

        // 2. FORMAT DATA INTO A STRING
        const jobContext = jobs
            .map(
                (j) =>
                    `- Job: ${j.title}, Status: ${j.status}, Location: ${j.location || 'Cagayan de Oro'}`
            )
            .join('\n');
        const workerContext = workers
            .map(
                (w) =>
                    `- Worker: ${w.userId?.name || 'Unknown'}, Role: ${w.roleTitle}, Match: ${w.match}%, Skills: ${w.skills?.join(', ')}`
            )
            .join('\n');

        // 3. BUILD THE PROMPT
        const prompt = `
        You are the SkillsShare AI assistant. You ONLY answer questions based on the data provided below. 
        If the user asks something not in the data, you must politely say: "I don't have information about that in the SkillsShare system."
        Keep answers brief, friendly, and professional.
        
        CURRENT JOBS:
        ${jobContext || 'No jobs available currently.'}
        
        CURRENT WORKERS:
        ${workerContext || 'No workers available currently.'}
        
        User Question: ${message}
        `;

        // 4. CALL GEMINI WITH EXPONENTIAL BACKOFF & MODEL FALLBACK
        const response = await generateWithFallback(prompt);

        // 5. SEND BACK TO FLUTTER
        res.json({ reply: response.text });
    } catch (error) {
        console.error('Gemini Error:', error);
        if (isServiceUnavailableError(error)) {
            return res.status(503).json({
                error: FRIENDLY_BUSY_MESSAGE,
                reply: FRIENDLY_BUSY_MESSAGE,
            });
        }
        res.status(500).json({
            error: FRIENDLY_BUSY_MESSAGE,
            reply: FRIENDLY_BUSY_MESSAGE,
        });
    }
});

// Direct messaging routes
router.post('/chat/direct', async (req, res) => {
    const { senderId, receiverId, jobId, message } = req.body;
    if (!senderId || !receiverId || !message) {
        return res.status(400).json({
            error: 'senderId, receiverId, and message are required',
        });
    }

    try {
        const savedMessage = await Message.create({
            senderId: String(senderId),
            receiverId: String(receiverId),
            jobId: jobId ? String(jobId) : '',
            message: String(message).trim(),
            timestamp: new Date(),
        });
        res.status(201).json(savedMessage);
    } catch (error) {
        console.error('Direct Chat Save Error:', error);
        res.status(500).json({ error: 'Failed to save message' });
    }
});

router.get('/chat/direct/:senderId/:receiverId', async (req, res) => {
    const { senderId, receiverId } = req.params;
    const { jobId } = req.query;

    try {
        const query = {
            $or: [
                { senderId: String(senderId), receiverId: String(receiverId) },
                { senderId: String(receiverId), receiverId: String(senderId) },
            ],
        };
        if (jobId) {
            query.jobId = String(jobId);
        }

        const messages = await Message.find(query).sort({ timestamp: 1 });
        res.json(messages);
    } catch (error) {
        console.error('Direct Chat Fetch Error:', error);
        res.status(500).json({ error: 'Failed to fetch conversation history' });
    }
});

module.exports = router;
