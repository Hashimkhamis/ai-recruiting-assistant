# Demo Applicants for Junior Data Analyst Position

## Pre-Demo Setup

1. Go to **HR Portal** → Find **"Junior Data Analyst"** (Hamburg, Spaceteams)
2. Toggle **"Visible to Applicants"** to **ON**
3. Switch to **Job Seeker** view
4. Apply with the three profiles below

---

## APPLICANT 1: ✅ PASS Candidate - Lisa Hoffmann

**Expected Result:** 🟢 Green badge, score 75-90

| Field | Value |
|-------|-------|
| **Name** | Lisa Hoffmann |
| **Email** | lisa.hoffmann@example.com |
| **Phone** | +49 176 12345678 |
| **Location** | Hamburg |

### Experience
```
1.5 years as Working Student Data Analyst at Otto Group. Built dashboards in Looker, wrote SQL queries daily for marketing analytics, tracked KPIs for e-commerce campaigns. Also completed a 3-month data analytics internship at AboutYou analyzing user funnels and retention cohorts.
```

### Education
```
B.Sc. Business Informatics, HAW Hamburg (2024). Focus: Data Analysis, Statistics, Business Intelligence.
```

### Skills
```
SQL, Python, Pandas, Looker, Excel, Tableau, Statistics, Data Visualization, Agile
```

### Languages
- German: **C2**
- English: **C1**

### Cover Letter
```
I am excited about this Junior Data Analyst role at Spaceteams. With my hands-on experience at Otto Group writing SQL queries and building Looker dashboards, plus my internship analyzing user funnels at AboutYou, I have the analytical foundation you're looking for. I'm comfortable with statistics and love turning data into actionable insights. I have a valid EU work permit and look forward to joining your Hamburg team.
```

### Why PASS?
- ✅ Has hands-on data analysis experience (Otto Group + AboutYou)
- ✅ SQL confidence (daily use)
- ✅ Understands statistics
- ✅ German C2, English C1 (exceeds B2/C1 requirement)
- ✅ BI tool experience (Looker)
- ✅ Knows analytics concepts (funnels, cohorts, KPIs)

---

## APPLICANT 2: 🟡 REVIEW Candidate - Tim Becker

**Expected Result:** 🟡 Yellow badge, score 50-65

| Field | Value |
|-------|-------|
| **Name** | Tim Becker |
| **Email** | tim.becker@example.com |
| **Phone** | +49 151 98765432 |
| **Location** | Hamburg |

### Experience
```
6 months internship in Business Intelligence at a small startup. Helped create Excel reports and learned basics of SQL. Currently finishing my studies and looking for my first full-time role. Very eager to learn more about data analysis.
```

### Education
```
B.Sc. Economics, Universität Hamburg (expected 2026). Took courses in statistics and one introductory SQL course.
```

### Skills
```
Excel, SQL (basic), Statistics, PowerPoint
```

### Languages
- German: **C2**
- English: **B2**

### Cover Letter
```
I am very interested in starting my career in data analysis. While my experience is limited to a 6-month internship, I learned SQL basics and Excel reporting. I am a fast learner and eager to develop my skills with a team like Spaceteams. I understand statistical concepts from my university courses and am motivated to grow.
```

### Why REVIEW?
- ⚠️ Only 6 months internship (borderline "hands-on experience")
- ⚠️ SQL is "basic" not confident daily use
- ✅ Has statistics understanding
- ✅ German C2, English B2 (meets requirement)
- ❌ No BI tool experience
- ❌ Still a student (not graduated yet)

**AI will flag:** "Experience is limited; needs human review to assess potential"

---

## APPLICANT 3: 🔴 REJECT Candidate - Julia Krause

**Expected Result:** 🔴 Red badge, score 25-40

| Field | Value |
|-------|-------|
| **Name** | Julia Krause |
| **Email** | julia.krause@example.com |
| **Phone** | +49 170 55555555 |
| **Location** | Munich |

### Experience
```
2 years as Social Media Manager at a fashion brand. Created content calendars, managed Instagram campaigns, and tracked follower growth. Looking to transition into a more analytical role.
```

### Education
```
B.A. Media Studies, LMU Munich (2023).
```

### Skills
```
Social Media, Instagram, Canva, Content Creation, Hootsuite
```

### Languages
- German: **C2**
- English: **C1**

### Cover Letter
```
I want to transition from social media into data analytics. I tracked engagement metrics for our campaigns and enjoyed the numbers side of marketing. I am motivated to learn SQL and analytics tools.
```

### Why REJECT?
- ❌ No SQL experience
- ❌ No data analysis experience (social media ≠ data analysis)
- ❌ No statistics background
- ❌ No BI tools
- ❌ No structured problem-solving experience
- ✅ German C2, English C1 (language requirement met)

**AI will flag:** "Candidate lacks all technical requirements for data analyst role"

---

## Demo Flow Checklist

- [ ] 1. HR Portal → Toggle "Junior Data Analyst" **Visible to Applicants = ON**
- [ ] 2. Switch to **Job Seeker** view
- [ ] 3. Apply as **Lisa Hoffmann** (copy/paste from above)
- [ ] 4. **Upload a resume PDF** (any PDF will work, text will be extracted)
- [ ] 5. Submit → Wait for AI scoring (~5-10 seconds)
- [ ] 6. Note the **PASS** result with green badge
- [ ] 7. Apply as **Tim Becker**
- [ ] 8. Submit → Note the **REVIEW** result with yellow badge
- [ ] 9. Apply as **Julia Krause**
- [ ] 10. Submit → Note the **REJECT** result with red badge
- [ ] 11. Switch back to **HR Portal** → View applicants
- [ ] 12. Click each applicant to see detailed AI reasoning
- [ ] 13. Show **Rescore** button functionality
- [ ] 14. Change applicant **Status** to demonstrate HR control

---

## Key Demo Talking Points

### When showing Lisa (PASS):
- "The AI found clear evidence of SQL experience, BI tools, and analytics work"
- "Notice how every reason cites specific data from the form"
- "Score is 75-90 because she exceeds the requirements"

### When showing Tim (REVIEW):
- "AI flagged this as borderline - only 6 months vs 'hands-on experience'"
- "This is where human judgment is needed"
- "HR can see exactly why it's uncertain and make the call"

### When showing Julia (REJECT):
- "Clear mismatch - no SQL, no data analysis experience"
- "But notice: language skills are strong, just wrong role"
- "AI only rejects for definitive gaps in must-haves"

### HR Control:
- "The AI bucket is ADVISORY - HR has full control"
- "You can move Tim from REVIEW to INTERVIEW"
- "Or even move Lisa from PASS to REJECTED if you want"
- "Status field is the actual workflow state"

---

## Troubleshooting

**If AI score is missing:**
- Check backend console for errors
- Verify GOOGLE_API_KEY in `.env`
- Click "Rescore with AI" button

**If score seems wrong:**
- Remember: "generous" scoring philosophy
- AI looks for reasons to PASS, not REJECT
- Review the detailed reasoning to understand logic
