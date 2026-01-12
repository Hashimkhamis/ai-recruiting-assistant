# AI-Powered HR Recruiting Assistant

A job postings management system with AI-powered candidate scoring using Google Gemini.

## Quick Start (Local Setup)

### Prerequisites
- **Node.js** 18+ 
- **Python** 3.10+
- **Google Gemini API Key** – Get one free at: https://aistudio.google.com/apikey

### 1. Clone & Install

```bash
git clone https://git.haw-hamburg.de/infwwx928/recruiting-akquise-bot.git
cd recruiting-akquise-bot

# Install frontend dependencies
npm install

# Install backend dependencies
python -m venv .venv
source .venv/bin/activate  # On Windows: .venv\Scripts\activate
pip install -r requirements.txt
```

### 2. Add Your API Key

```bash
cp .env.example .env
```

Edit `.env` and add your Gemini API key:
```
GOOGLE_API_KEY=your-api-key-here
```

### 3. Run the Application

**Terminal 1 – Backend:**
```bash
source .venv/bin/activate
python -m uvicorn backend.main:app --reload --port 8001
```

**Terminal 2 – Frontend:**
```bash
npm run dev
```

### 4. Open in Browser

| Portal | URL |
|--------|-----|
| **HR Portal** | http://localhost:5173 (click "HR Dashboard") |
| **Applicant Portal** | http://localhost:5173 (default view) |
| **API Docs** | http://localhost:8001/docs |

---

## How to Test

1. **HR Portal**: Create a job posting → Add requirements → Save
2. **Applicant Portal**: Search for jobs → Apply with a PDF resume
3. **AI Scoring**: View applicant in HR Portal → See AI score, strengths, and gaps

## Tech Stack

- **Frontend**: React, TypeScript, Vite, Tailwind CSS, Radix UI
- **Backend**: FastAPI, Python, Pydantic
- **AI**: Google Gemini 2.0 Flash
- **Storage**: JSON files (no database required)
