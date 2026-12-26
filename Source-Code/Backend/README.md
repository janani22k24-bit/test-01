# HabitHive Backend

## Setup & Run
1. Install **Node.js (LTS)** from https://nodejs.org
2. Copy `.env.example` to `.env` and set your `DATABASE_URL` and `JWT_SECRET`.
3. Install dependencies and start:
   ```powershell
   cd Backend
   npm install
   npm start
   ```
4. Health check: `http://localhost:3000/api/v1/health`
