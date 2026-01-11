# Recruiting Bot - Job Postings Management System

A modern job postings management system with HR and applicant portals, featuring AI-powered candidate scoring.

Original Figma design: https://www.figma.com/design/4wklxainkRy5hZfAYNuvSI/Job-Postings-Management-Page

## Features

- **HR Portal**: Manage job postings, view/filter applicants, update application status
- **Applicant Portal**: Browse jobs, search by keyword/location, submit applications
- **AI Scoring**: Automatic candidate evaluation using Google Gemini

## Quick Start

### Frontend Only (Demo Mode)

```bash
npm install
npm run dev
```

The frontend works standalone with mock data at `http://localhost:5173`

### Full Stack (with Backend)

```bash
# Terminal 1: Frontend
npm install
npm run dev

# Terminal 2: Backend
python -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
export GOOGLE_API_KEY="your-gemini-api-key"  # Optional, for AI scoring
python -m uvicorn backend.main:app --reload --port 8001
```

## API Documentation

Backend API docs available at `http://localhost:8001/docs` when running.

## Environment Variables

Copy `.env.example` to `.env` and configure:

```env
VITE_API_BASE_URL=http://localhost:8001
GOOGLE_API_KEY=your-gemini-api-key  # For AI scoring
```