# Demo Guide: AI-Assisted Recruiting Bot

## Quick Start Commands

```bash
# Terminal 1 - Backend (from project root)
cd "/Users/hashim/VS Code/recruiting-akquise-bot"
source .venv/bin/activate
python -m uvicorn backend.main:app --reload --port 8001

# Terminal 2 - Frontend (from project root)
cd "/Users/hashim/VS Code/recruiting-akquise-bot"
npm run dev
```

**URLs:**
- Frontend: http://localhost:5173
- Backend API Docs: http://localhost:8001/docs

---

## Demo Overview (15-20 minutes)

### Story Arc
"We're demonstrating how a small-to-medium company (KMU) can use AI to streamline candidate screening while maintaining full HR control and transparency."

### Key Messages
1. **AI extracts structured requirements** from free-text job postings
2. **AI scores candidates with evidence** - every claim cites CV or form data
3. **Guardrails ensure quality** - bucket-score alignment, confidence caps
4. **HR decides** - AI advises, humans make final decisions

---

## Pre-Demo Setup Checklist

- [ ] Backend running on port 8001
- [ ] Frontend running on port 5173
- [ ] `.env` file has valid `GOOGLE_API_KEY`
- [ ] Clear old test data if needed: `rm -rf data/scores/*`
- [ ] Have sample PDFs ready (see Sample CVs section below)

---

## Demo Script

### Part 1: HR Creates a Job (3 min)

**Action:** Click "HR Portal" toggle → Click "+ New Job"

**Fill in the form:**
```
Title: Full Stack Developer
Department: Engineering
Location: Hamburg, Germany
Type: Full-time
Salary: €55,000 - €75,000
```

**Description:**
```
We are looking for a Full Stack Developer to join our agile engineering team. 
You will work on our core web platform, building features that impact thousands 
of users daily. We value clean code, collaboration, and continuous learning.
```

**Requirements:** (paste as multi-line)
```
3+ years of professional software development experience
Strong proficiency in JavaScript/TypeScript and React
Backend experience with Node.js or Python
Solid understanding of SQL databases
German language skills (B2 minimum for client communication)
Experience with Git and agile development practices
```

**Click "Create Job"**

**What to point out:**
- "Notice how the system immediately analyzes the job posting"
- "It extracts structured requirements: must-have, good-to-have, nice-to-have"
- "This ensures all applicants are scored against the same criteria"

---

### Part 2: Show Job Profile (1 min)

**Action:** Click on the job to view details

**Point out:**
- The AI extracted `must` requirements (hard requirements)
- The AI extracted `good` requirements (strong preferences)  
- Any `nice` requirements (bonus items)
- Suggested skills auto-generated

**Key message:** "This structured profile is created ONCE and used consistently for all applicants."

---

### Part 3: Switch to Applicant View (1 min)

**Action:** Toggle to "Job Seeker" view

**Point out:**
- Jobs marked "Visible to Applicants" appear here
- Toggle visibility on the job you created
- Show how applicants see the job listing

---

### Part 4: Submit First Application - PASS Candidate (4 min)

**Action:** Click "Apply" on the job

**Fill the form - Strong Candidate (Sarah):**
```
Name: Sarah Weber
Email: sarah.weber@example.com
Phone: +49 172 1234567
Location: Hamburg

Experience:
5 years as a Full Stack Developer at TechStartup GmbH. Led development of 
React/Node.js web applications. Implemented REST APIs, managed PostgreSQL 
databases, and conducted code reviews. Worked in agile sprints with Jira.

Education:
B.Sc. Computer Science, Universität Hamburg (2019)

Skills: JavaScript, TypeScript, React, Node.js, Python, PostgreSQL, Git, Docker, Agile

Languages: German (C1), English (C1)

Cover Letter:
I am excited to apply for this Full Stack Developer position. With 5 years 
of experience building React and Node.js applications, I am confident I can 
contribute immediately to your team. I have worked extensively with SQL databases 
and agile practices. I look forward to discussing how my experience aligns 
with your needs.
```

**Upload CV:** Use a real PDF or the sample provided below

**Click "Submit Application"**

**What happens:**
1. CV text is extracted from the PDF
2. Evidence snippets are selected (key lines)
3. AI scores the candidate against the job profile
4. Score is displayed immediately

**Point out the result:**
- "PASS" bucket (green badge)
- Score in 70-100 range
- Detailed reasons with evidence citations
- Each reason connects to specific job requirements

---

### Part 5: Submit Second Application - REVIEW Candidate (3 min)

**Action:** Apply again with a different profile

**Fill the form - Partial Match (Max):**
```
Name: Max Mueller  
Email: max.mueller@example.com
Phone: +49 176 9876543
Location: Berlin

Experience:
2 years as a Junior Frontend Developer. Worked mainly with React and CSS.
Some exposure to backend through small Python scripts.

Education:
Bootcamp Certificate, Web Development (2023)

Skills: React, JavaScript, CSS, HTML, Git

Languages: German (native), English (B2)

Cover Letter:
I am looking to grow my career in full stack development. While my experience 
is primarily frontend, I am eager to expand into backend technologies and 
have started learning Node.js.
```

**Point out the result:**
- "REVIEW" bucket (yellow badge)
- Score in 50-69 range
- Reasons explain: meets some requirements, gaps in others
- Missing info section shows what couldn't be verified
- "AI recommends human review because experience is below requirement"

---

### Part 6: Submit Third Application - REJECT Candidate (2 min)

**Action:** Apply with a mismatched profile

**Fill the form - Poor Match (Anna):**
```
Name: Anna Schmidt
Email: anna.schmidt@example.com
Phone: +49 151 5555555
Location: Munich

Experience:
1 year as Marketing Assistant. Created social media content and managed 
email campaigns using Mailchimp.

Education:
B.A. Communications, LMU Munich (2024)

Skills: Social Media, Mailchimp, Canva, Excel

Languages: German (native), English (C1)

Cover Letter:
Looking for a career change into tech. Very motivated to learn programming.
```

**Point out the result:**
- "REJECT" bucket (red badge)
- Score below 40
- Clear reasons: no development experience, missing technical skills
- But note: "REJECT only for clear mismatches, not uncertainty"

---

### Part 7: HR Reviews Candidates (3 min)

**Action:** Switch back to HR Portal → Select the job → View applicants

**Point out:**
- Candidates sorted by AI score (PASS first)
- Badge colors give instant visual triage
- Click each candidate to see full details

**For Sarah (PASS):**
- Show the detailed reasoning
- Show evidence snippets from CV
- Show confidence level

**For Max (REVIEW):**
- "AI flagged for review because experience is borderline"
- "HR can see exactly why - 2 years vs 3 years required"
- "This is where human judgment comes in"

**Key message:** "The AI doesn't make decisions - it organizes and explains."

---

### Part 8: Show Rescore Feature (1 min)

**Action:** Click "Rescore with AI" on any candidate

**Point out:**
- Fresh evaluation, bypasses cache
- Useful after editing job requirements
- Shows AI consistency (should get similar result)

---

### Part 9: HR Workflow (1 min)

**Action:** Change candidate status

**Point out:**
- Status dropdown: new → reviewing → interview → offer → hired/rejected
- AI bucket is ADVISORY
- HR status is the ACTUAL workflow state
- "HR can advance a REVIEW candidate or reject a PASS candidate"

---

## Key Talking Points

### For Technical Audience

1. **Gemini 2.0 Flash** with temperature 0.1 for consistency
2. **Structured prompts** with explicit rubrics (PASS/REVIEW/REJECT criteria)
3. **Pydantic validation** ensures AI output matches schema
4. **Guardrails:**
   - Bucket-score clamping (PASS must be 70-100)
   - Confidence caps (≤0.6 if 5+ missing items)
   - Fallback reasons if AI returns empty
5. **Hash-based cache invalidation** when job requirements change
6. **Evidence verification** checks cited text exists in input

### For Business Audience

1. **Time savings:** Initial screening reduced from hours to minutes
2. **Consistency:** Same criteria applied to every candidate
3. **Transparency:** HR sees exactly why AI scored each candidate
4. **Control:** AI advises, HR decides - full override capability
5. **Fairness:** Generous scoring philosophy reduces false rejections

### For Academic Audience

1. **Prompt engineering:** How rubrics guide AI behavior
2. **Output constraints:** Schema validation + guardrails
3. **Caching strategy:** Avoid redundant API calls
4. **Explainability:** Evidence-based reasoning
5. **Human-in-the-loop:** AI as decision support, not decision maker

---

## Sample CV Text (for PDF creation)

### Sarah Weber (PASS candidate)

```
SARAH WEBER
Full Stack Developer
sarah.weber@example.com | +49 172 1234567 | Hamburg

PROFESSIONAL EXPERIENCE

Full Stack Developer | TechStartup GmbH | 2020 - Present (5 years)
• Led development of customer-facing React applications
• Built REST APIs with Node.js and Express
• Managed PostgreSQL databases, wrote complex queries
• Conducted code reviews and mentored junior developers
• Worked in agile sprints using Jira and Git

Junior Developer | WebAgency Hamburg | 2019 - 2020 (1 year)
• Developed responsive websites with JavaScript and React
• Collaborated with designers to implement UI/UX designs

EDUCATION

B.Sc. Computer Science | Universität Hamburg | 2019
• Focus: Web Technologies, Database Systems

TECHNICAL SKILLS

Languages: JavaScript, TypeScript, Python, SQL
Frontend: React, Redux, HTML5, CSS3, Tailwind
Backend: Node.js, Express, FastAPI
Database: PostgreSQL, MongoDB
Tools: Git, Docker, Jira, VS Code

LANGUAGES

German: C1 (fluent)
English: C1 (professional working proficiency)

CERTIFICATIONS

• AWS Certified Developer Associate (2023)
• Agile Scrum Master Certification (2022)
```

---

## Troubleshooting

### "AI scoring failed"
- Check `GOOGLE_API_KEY` in `.env`
- Verify backend console for errors
- Check API quota limits

### Slow scoring
- First request after backend restart is slower (Gemini client init)
- Subsequent requests use caching

### CV not extracted
- Ensure PDF is text-based, not scanned image
- Check file size < 10MB
- Supported formats: PDF, DOCX

### Low scores for good candidates
- Check if job requirements are too strict
- AI follows the rubric - adjust requirements if needed

---

## Demo Variations

### Quick Demo (5 min)
1. Show existing job with applicants
2. Open one PASS, one REVIEW candidate
3. Compare reasoning and evidence
4. Show HR status change

### Deep Technical Demo (25 min)
- Add: Show prompt template in `prompts/score_candidate_v1.md`
- Add: Show Swagger API docs
- Add: Explain caching in `data/scores/`
- Add: Show guardrails code in `utils/ai_scoring.py`

### Interactive Demo
- Have audience member submit an application
- Score live, discuss results together

---

## Q&A Preparation

**Q: How do you prevent AI bias?**
A: The AI uses a "generous" scoring philosophy - looking for reasons to pass candidates rather than reject. It only rejects for clear mismatches on must-have requirements.

**Q: What if the AI makes a mistake?**
A: HR sees all reasoning with evidence citations. They can verify claims, use rescore, or override the AI bucket entirely with their own status.

**Q: How consistent is the scoring?**
A: We use low temperature (0.1) and structured prompts. The same candidate against the same job should get similar scores. We also cache results per job+candidate.

**Q: What data is sent to Google?**
A: Job requirements + candidate form data + CV text excerpt. No personally identifiable data is stored by Google (using Gemini's data usage policies).

**Q: Can this replace HR?**
A: No - and it's not designed to. It's a screening assistant. The AI organizes applications and explains its reasoning. HR makes all actual hiring decisions.
