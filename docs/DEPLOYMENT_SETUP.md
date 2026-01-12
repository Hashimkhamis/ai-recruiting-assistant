# Deployment & Setup Guide

## Overview

This guide covers everything needed to set up, configure, and run the Recruiting Bot application locally. It includes frontend and backend setup, environment configuration, and troubleshooting common issues.

---

## Table of Contents

1. [Prerequisites](#prerequisites)
2. [Quick Start](#quick-start)
3. [Detailed Setup](#detailed-setup)
4. [Environment Configuration](#environment-configuration)
5. [Running the Application](#running-the-application)
6. [Development Workflow](#development-workflow)
7. [Troubleshooting](#troubleshooting)
8. [Production Considerations](#production-considerations)

---

## Prerequisites

### Required Software

| Software | Version | Purpose |
|----------|---------|---------|
| **Node.js** | 18+ | Frontend runtime |
| **npm/pnpm** | Latest | Package management |
| **Python** | 3.10+ | Backend runtime |
| **pip** | Latest | Python package management |

### API Keys

| Service | Required | Purpose |
|---------|----------|---------|
| **Google Gemini API** | Yes (for AI features) | AI scoring & job analysis |

**Get a Gemini API Key:**
1. Visit [Google AI Studio](https://aistudio.google.com/)
2. Create or sign in to your Google account
3. Navigate to "Get API Key"
4. Create a new API key
5. Copy the key for use in `.env` file

---

## Quick Start

### Minimal Setup (Frontend Only)

Run the frontend with mock data (no backend required):

```bash
# Clone and enter project
cd recruiting-akquise-bot

# Install frontend dependencies
npm install

# Start development server
npm run dev
```

Open `http://localhost:5173` - frontend works standalone with demo data.

### Full Stack Setup (Frontend + Backend + AI)

```bash
# Terminal 1: Backend
cd recruiting-akquise-bot
python -m venv .venv
source .venv/bin/activate  # On Windows: .venv\Scripts\activate
pip install -r requirements.txt
export GOOGLE_API_KEY="your-gemini-api-key"  # Or add to .env file
python -m uvicorn backend.main:app --reload --port 8001

# Terminal 2: Frontend
cd recruiting-akquise-bot
npm install
npm run dev
```

---

## Detailed Setup

### Step 1: Clone the Repository

```bash
git clone <repository-url>
cd recruiting-akquise-bot
```

### Step 2: Frontend Setup

```bash
# Install Node.js dependencies
npm install

# Verify installation
npm list --depth=0
```

**Expected output:** List of installed packages including React, Vite, Tailwind, etc.

### Step 3: Backend Setup

```bash
# Create Python virtual environment
python -m venv .venv

# Activate virtual environment
# On macOS/Linux:
source .venv/bin/activate

# On Windows (PowerShell):
.venv\Scripts\Activate.ps1

# On Windows (CMD):
.venv\Scripts\activate.bat

# Verify activation (should show (.venv) in prompt)
which python  # Should point to .venv/bin/python
```

### Step 4: Install Python Dependencies

```bash
# Ensure virtual environment is activated
pip install -r requirements.txt

# Verify key packages
pip show fastapi uvicorn google-generativeai pdfplumber
```

**Expected packages:**
```
fastapi>=0.109.0
uvicorn[standard]>=0.27.0
python-multipart>=0.0.6
pydantic>=2.0.0
python-docx>=1.1.0
pdfplumber>=0.10.0
PyPDF2>=3.0.0
google-generativeai>=0.3.0
python-dotenv
```

### Step 5: Create Environment File

```bash
# Create .env file in project root
touch .env
```

Add the following content:

```env
# Gemini API Key (required for AI features)
GOOGLE_API_KEY=your-gemini-api-key-here

# Optional: Frontend API URL (defaults to localhost:8001)
VITE_API_BASE_URL=http://localhost:8001
```

---

## Environment Configuration

### Environment Variables

| Variable | Required | Default | Description |
|----------|----------|---------|-------------|
| `GOOGLE_API_KEY` | Yes (for AI) | None | Google Gemini API key |
| `VITE_API_BASE_URL` | No | `http://localhost:8001` | Backend API URL |

### .env File Location

The `.env` file should be in the project root:

```
recruiting-akquise-bot/
├── .env              ← Here
├── backend/
├── src/
├── package.json
└── requirements.txt
```

### Loading Environment Variables

**Backend:** Uses `python-dotenv` to load `.env` at startup:

```python
from dotenv import load_dotenv
load_dotenv()  # Loads .env file

api_key = os.environ.get("GOOGLE_API_KEY")
```

**Frontend:** Vite automatically loads `VITE_*` variables:

```typescript
const API_URL = import.meta.env.VITE_API_BASE_URL || 'http://localhost:8001';
```

---

## Running the Application

### Development Mode

#### Start Backend (Terminal 1)

```bash
cd recruiting-akquise-bot
source .venv/bin/activate
python -m uvicorn backend.main:app --reload --port 8001
```

**Expected output:**
```
INFO:     Uvicorn running on http://127.0.0.1:8001 (Press CTRL+C to quit)
INFO:     Started reloader process [12345]
INFO:     Started server process [12346]
INFO:     Waiting for application startup.
[startup] GOOGLE_API_KEY loaded: AIzaSyB...
INFO:     Application startup complete.
```

**Verify backend is running:**
```bash
curl http://localhost:8001/api/health
# Expected: {"status":"healthy","timestamp":"..."}
```

#### Start Frontend (Terminal 2)

```bash
cd recruiting-akquise-bot
npm run dev
```

**Expected output:**
```
  VITE v6.3.5  ready in 500 ms

  ➜  Local:   http://localhost:5173/
  ➜  Network: use --host to expose
  ➜  press h + enter to show help
```

#### Access the Application

| URL | Description |
|-----|-------------|
| `http://localhost:5173` | Frontend application |
| `http://localhost:8001` | Backend API |
| `http://localhost:8001/docs` | Swagger API documentation |
| `http://localhost:8001/redoc` | ReDoc API documentation |

### Production Build

#### Build Frontend

```bash
npm run build
```

Output is written to `dist/` directory.

#### Serve Production Build

```bash
# Using a static server
npx serve dist

# Or with Python
cd dist && python -m http.server 3000
```

---

## Development Workflow

### Common Tasks

#### Reset Data

Delete JSON files to start fresh:

```bash
rm data/jobs.json data/applicants.json
rm -rf data/scores/*
rm -rf uploads/*
```

Sample data is auto-generated on backend startup if `jobs.json` is missing.

#### Check API Status

```bash
# Health check
curl http://localhost:8001/api/health

# List jobs
curl http://localhost:8001/api/jobs

# List applicants
curl http://localhost:8001/api/applicants
```

#### Test AI Scoring

```bash
# Create a test job
curl -X POST http://localhost:8001/api/jobs \
  -H "Content-Type: application/json" \
  -d '{
    "title": "Test Developer",
    "department": "Engineering",
    "location": "Remote",
    "type": "Full-time",
    "status": "active",
    "description": "Test position",
    "requirements": ["Python experience"],
    "salary": "€50,000",
    "visibleToApplicants": true
  }'
```

#### Watch Backend Logs

```bash
# Live log streaming
tail -f backend.log

# Or check recent errors
grep ERROR backend.log | tail -20
```

### Code Structure for Development

| Area | Files to Edit |
|------|---------------|
| API endpoints | `backend/main.py` |
| AI scoring logic | `utils/ai_scoring.py` |
| Job analysis | `utils/job_analysis.py` |
| CV extraction | `utils/cv_extraction.py` |
| Data schemas | `utils/schemas.py` |
| AI prompts | `prompts/*.md` |
| Frontend components | `src/app/components/*.tsx` |
| State management | `src/app/context/JobsContext.tsx` |
| API client | `src/app/services/api.ts` |
| Styles | `src/styles/*.css` |

---

## Troubleshooting

### Backend Issues

#### "GOOGLE_API_KEY not found"

**Cause:** Environment variable not set

**Solution:**
```bash
# Option 1: Export directly
export GOOGLE_API_KEY="your-key"

# Option 2: Add to .env file
echo 'GOOGLE_API_KEY=your-key' >> .env

# Option 3: Pass inline
GOOGLE_API_KEY=your-key python -m uvicorn backend.main:app --reload --port 8001
```

#### "Module not found: utils.ai_scoring"

**Cause:** Running from wrong directory

**Solution:**
```bash
# Run from project root, not backend directory
cd recruiting-akquise-bot
python -m uvicorn backend.main:app --reload --port 8001
```

#### "Port 8001 already in use"

**Cause:** Another process using the port

**Solution:**
```bash
# Find process
lsof -i :8001

# Kill process
kill -9 <PID>

# Or use different port
python -m uvicorn backend.main:app --reload --port 8002
```

#### "pdfplumber/python-docx not found"

**Cause:** Dependencies not installed or wrong environment

**Solution:**
```bash
# Ensure virtual environment is activated
source .venv/bin/activate

# Reinstall dependencies
pip install -r requirements.txt

# Verify
pip show pdfplumber python-docx
```

### Frontend Issues

#### "Failed to fetch" API errors

**Cause:** Backend not running or CORS issue

**Solution:**
1. Verify backend is running on port 8001
2. Check browser console for detailed error
3. Verify `VITE_API_BASE_URL` if customized

#### Blank page or React errors

**Cause:** Build errors or missing dependencies

**Solution:**
```bash
# Clear node_modules and reinstall
rm -rf node_modules
npm install

# Clear Vite cache
rm -rf node_modules/.vite
npm run dev
```

#### Styles not loading

**Cause:** Tailwind not processing

**Solution:**
```bash
# Restart dev server
npm run dev

# Check for PostCSS errors in terminal
```

### AI Scoring Issues

#### "AI scoring failed" / Score is null

**Causes:**
- Invalid API key
- API quota exceeded
- Network issues
- Prompt/schema mismatch

**Debug steps:**
```bash
# Check backend logs
tail -f backend.log | grep -E "(ai_scoring|ERROR)"

# Test API key
python -c "
import os
import google.generativeai as genai
genai.configure(api_key=os.environ.get('GOOGLE_API_KEY'))
model = genai.GenerativeModel('gemini-2.0-flash')
print(model.generate_content('Hello').text)
"
```

#### "Cache not invalidating"

**Cause:** Old cached scores being returned

**Solution:**
```bash
# Delete specific cache
rm data/scores/{job_id}/{candidate_id}.json

# Or delete all caches
rm -rf data/scores/*

# Or use "Rescore" button in UI
```

### Data Issues

#### Jobs/Applicants not appearing

**Cause:** JSON file corrupted or empty

**Solution:**
```bash
# Check file contents
cat data/jobs.json
cat data/applicants.json

# If corrupted, delete and restart
rm data/jobs.json data/applicants.json
# Backend will create sample data on startup
```

#### Resume files not accessible

**Cause:** Wrong file path or permissions

**Solution:**
```bash
# Check uploads directory
ls -la uploads/

# Verify file exists
ls -la uploads/{filename}.pdf

# Fix permissions if needed
chmod 644 uploads/*
```

---

## Production Considerations

### Security Checklist

- [ ] Set strong `GOOGLE_API_KEY` and don't commit to git
- [ ] Add authentication (not implemented in demo)
- [ ] Configure proper CORS origins (not `*`)
- [ ] Use HTTPS in production
- [ ] Implement rate limiting
- [ ] Add input sanitization beyond Pydantic validation
- [ ] Encrypt sensitive applicant data

### Performance Checklist

- [ ] Replace JSON files with proper database
- [ ] Add Redis for caching
- [ ] Implement async AI calls with job queue
- [ ] Add CDN for static frontend assets
- [ ] Configure Uvicorn workers: `--workers 4`

### Deployment Options

| Option | Complexity | Notes |
|--------|------------|-------|
| **Local/Demo** | Low | Current setup |
| **VPS (DigitalOcean, etc.)** | Medium | Systemd services, Nginx reverse proxy |
| **Docker** | Medium | Containerize both services |
| **Cloud Platform** | High | AWS/GCP/Azure managed services |
| **Kubernetes** | High | For enterprise scale |

### Sample Docker Setup (Future)

```dockerfile
# Backend Dockerfile
FROM python:3.11-slim
WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY backend/ ./backend/
COPY utils/ ./utils/
COPY prompts/ ./prompts/
COPY data/ ./data/
CMD ["uvicorn", "backend.main:app", "--host", "0.0.0.0", "--port", "8001"]
```

---

## File Permissions & Directory Structure

### Required Directories

```bash
# These must exist and be writable
mkdir -p data/scores
mkdir -p uploads
```

### File Permissions

```bash
# Ensure data directories are writable
chmod 755 data data/scores uploads

# Ensure JSON files are readable/writable
chmod 644 data/*.json
```

### Gitignore Recommendations

```gitignore
# Environment
.env
.venv/

# Data (optional - keep for demos)
# data/
# uploads/

# Build outputs
dist/
node_modules/

# Logs
*.log

# OS files
.DS_Store
```

---

## Related Documentation

- [Architecture Overview](./ARCHITECTURE.md)
- [Backend API Reference](./BACKEND_API.md)
- [AI Scoring System](./AI_SCORING_SYSTEM.md)
- [User Guide](./USER_GUIDE.md)

---

*Last Updated: January 2026*
