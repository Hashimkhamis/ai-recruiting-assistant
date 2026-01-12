# Demo Quick Reference Card

## Start Commands
```bash
# Backend
source .venv/bin/activate && python -m uvicorn backend.main:app --reload --port 8001

# Frontend  
npm run dev
```

---

## Demo Job to Create

| Field | Value |
|-------|-------|
| **Title** | Full Stack Developer |
| **Department** | Engineering |
| **Location** | Hamburg, Germany |
| **Type** | Full-time |
| **Salary** | €55,000 - €75,000 |

**Requirements (copy/paste):**
```
3+ years of professional software development experience
Strong proficiency in JavaScript/TypeScript and React
Backend experience with Node.js or Python
Solid understanding of SQL databases
German language skills (B2 minimum for client communication)
Experience with Git and agile development practices
```

---

## Three Demo Applicants

### 1️⃣ PASS - Sarah Weber
**Expected:** Green badge, 70-85 score

| Field | Value |
|-------|-------|
| Name | Sarah Weber |
| Email | sarah.weber@example.com |
| Experience | 5 years Full Stack at TechStartup GmbH. React, Node.js, PostgreSQL, agile. |
| Skills | JavaScript, TypeScript, React, Node.js, Python, PostgreSQL, Git |
| Languages | German C1, English C1 |

---

### 2️⃣ REVIEW - Max Mueller  
**Expected:** Yellow badge, 50-65 score

| Field | Value |
|-------|-------|
| Name | Max Mueller |
| Email | max.mueller@example.com |
| Experience | 2 years Junior Frontend. React, CSS. Learning backend. |
| Skills | React, JavaScript, CSS, HTML, Git |
| Languages | German C2, English B2 |

---

### 3️⃣ REJECT - Anna Schmidt
**Expected:** Red badge, 20-35 score

| Field | Value |
|-------|-------|
| Name | Anna Schmidt |
| Email | anna.schmidt@example.com |
| Experience | 1 year Marketing Assistant. Social media, Mailchimp. |
| Skills | Social Media, Mailchimp, Canva, Excel |
| Languages | German C2, English C1 |

---

## Key Demo Points

1. **Job Profile Extraction** - AI structures requirements into must/good/nice
2. **Evidence Citations** - Every AI claim cites specific data
3. **Guardrails** - Score matches bucket (PASS=70-100, REVIEW=40-69, REJECT=0-39)
4. **Transparency** - HR sees exactly why each score was given
5. **Control** - AI advises, HR decides (can override any bucket)

---

## Quick Answers

| Question | Answer |
|----------|--------|
| How consistent? | Low temp (0.1) + caching = same input → similar output |
| What if AI wrong? | HR sees all evidence, can verify + override |
| Bias prevention? | "Generous" scoring philosophy - looks to pass, not reject |
| What's sent to AI? | Job + form data + CV text (no PII stored by Google) |
| Replace HR? | No - decision support tool, not decision maker |
