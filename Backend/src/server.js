const express = require('express');
const cors = require('cors');
require('dotenv').config();

const app = express();
const PORT = process.env.PORT || 3000;

app.use(cors());
app.use(express.json());

// In-memory starter store (replace with PostgreSQL / Prisma when ready)
const habits = [];
const hives = [];
const checkIns = [];
const nudges = [];

app.get('/api/v1/health', (req, res) => {
  res.json({ status: 'ok', app: 'HabitHive API' });
});

app.get('/api/v1/habits', (req, res) => res.json(habits));
app.post('/api/v1/habits', (req, res) => {
  const habit = { id: `hab_${Date.now()}`, ...req.body };
  habits.push(habit);
  res.status(201).json(habit);
});

app.get('/api/v1/hives', (req, res) => res.json(hives));
app.post('/api/v1/hives', (req, res) => {
  const hive = { id: `hive_${Date.now()}`, ...req.body };
  hives.push(hive);
  res.status(201).json(hive);
});

app.get('/api/v1/checkins', (req, res) => res.json(checkIns));
app.post('/api/v1/checkins', (req, res) => {
  const checkIn = { id: `ci_${Date.now()}`, ...req.body };
  checkIns.push(checkIn);
  res.status(201).json(checkIn);
});

app.get('/api/v1/nudges', (req, res) => res.json(nudges));
app.post('/api/v1/nudges', (req, res) => {
  const nudge = { id: `nudge_${Date.now()}`, ...req.body };
  nudges.push(nudge);
  res.status(201).json(nudge);
});

app.listen(PORT, () => {
  console.log(`HabitHive backend listening on http://localhost:${PORT}`);
});
