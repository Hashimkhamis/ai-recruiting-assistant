# User Guide

## Overview

This guide explains how to use the Recruiting Bot application from both the **HR Manager** and **Job Seeker** perspectives. The application provides AI-powered candidate screening to help streamline the hiring process.

---

## Table of Contents

1. [Getting Started](#getting-started)
2. [Job Seeker Portal](#job-seeker-portal)
3. [HR Manager Portal](#hr-manager-portal)
4. [Understanding AI Scores](#understanding-ai-scores)
5. [Workflow Best Practices](#workflow-best-practices)
6. [Frequently Asked Questions](#frequently-asked-questions)

---

## Getting Started

### Accessing the Application

Open your browser and navigate to the application URL:
- **Development:** `http://localhost:5173`
- **Production:** Your deployed URL

### Switching Between Portals

The application has two views accessible via the toggle buttons in the top-right corner:

| Button | View | Description |
|--------|------|-------------|
| 📋 **Job Seeker** | Applicant Portal | Browse jobs and submit applications |
| 👥 **HR Portal** | HR Management | Manage jobs and review applicants |

---

## Job Seeker Portal

### Finding Jobs

#### Initial Search Screen

When you first open the application, you'll see a search interface:

1. **Position Field:** Enter the job title or keywords you're looking for
   - Example: "Frontend Developer", "Product Manager"
   
2. **Location Field:** Enter your preferred location
   - Example: "Berlin", "Remote", "Munich"

3. Click **Search Jobs** or press Enter

4. Alternatively, click **View All Open Positions** to browse everything

#### Job Listings

After searching, you'll see matching job cards displaying:

- **Job Title** - Position name
- **Department** - Team/department
- **Location** - Work location
- **Job Type** - Full-time, Part-time, Contract
- **Salary Range** - Compensation
- **Posted Date** - When the job was listed

#### Filtering Jobs

Use the filter options to narrow results:

- **Search Bar:** Filter by keywords in title/description
- **Location Filter:** Filter by location
- **Department Filter:** Filter by department

### Viewing Job Details

Click on a job card to see full details:

- Complete job description
- All requirements (displayed as bullet points)
- Required languages (if specified)
- Suggested skills

### Applying for a Job

#### Step 1: Open Application Form

Click the **Apply Now** button on any job listing.

#### Step 2: Fill Required Fields

| Field | Required | Description |
|-------|----------|-------------|
| **Full Name** | ✅ Yes | Your legal name |
| **Email** | ✅ Yes | Contact email address |
| **Phone** | ✅ Yes | Phone number with country code |
| **Resume** | ✅ Yes | PDF or DOCX file (max 10MB) |

#### Step 3: Fill Optional Fields

| Field | Description |
|-------|-------------|
| **Cover Letter** | Why you're interested in this role |
| **Experience** | Summary of your work experience |
| **Education** | Degrees, certifications, training |
| **Skills** | Type skill and press Enter to add |
| **Location** | Your current city/region |
| **LinkedIn** | Your LinkedIn profile URL |
| **Portfolio** | Website or portfolio URL |
| **Current Company** | Where you currently work |
| **Expected Salary** | Your salary expectation |
| **Notice Period** | How soon you can start |
| **Languages** | Languages you speak with proficiency level |

#### Step 4: Add Skills

1. Type a skill in the "Add a skill" field
2. Press **Enter** or click **+**
3. Click the **×** on any skill tag to remove it

**Tip:** Add skills that match the job requirements for better AI scoring.

#### Step 5: Add Languages

1. Click **Add Language**
2. Select the language from the dropdown
3. Select your proficiency level (A1-C2)
4. Click **Add**

**Proficiency Levels:**
| Level | Description |
|-------|-------------|
| A1-A2 | Basic/Elementary |
| B1-B2 | Intermediate/Upper-Intermediate |
| C1-C2 | Advanced/Proficient (Native-like) |

#### Step 6: Upload Resume

1. Click **Choose File** or drag and drop
2. Select your resume (PDF or DOCX format)
3. File size must be under 10MB

**Important:** The AI will extract text from your resume to evaluate your qualifications. Ensure your resume is text-readable (not a scanned image).

#### Step 7: Submit Application

Click **Submit Application**

You'll see a confirmation message with your application status.

---

## HR Manager Portal

### Overview Dashboard

The HR Portal displays:

- **Active Jobs Count** - Number of open positions
- **Total Applicants** - Applications across all jobs
- **Jobs Table** - List of all job postings

### Managing Job Postings

#### Creating a New Job

1. Click **+ New Job** button
2. Fill in the job details form:

| Field | Description |
|-------|-------------|
| **Job Title** | Position name |
| **Department** | Engineering, Product, Design, etc. |
| **Location** | Office location or "Remote" |
| **Employment Type** | Full-time, Part-time, Contract |
| **Salary Range** | Compensation (e.g., "€60,000 - €80,000") |
| **Description** | Full job description |
| **Requirements** | One requirement per line |
| **Visible to Applicants** | Toggle to show/hide from job seekers |

3. Click **Create Job**

**AI Processing:** When you save the job, the system automatically:
- Analyzes the description and requirements
- Extracts structured criteria (must-have, good-to-have, nice-to-have)
- Creates a job profile used for consistent candidate scoring

#### Editing a Job

1. Find the job in the list
2. Click the **✏️ Edit** button
3. Modify any fields
4. Click **Save Changes**

**Note:** Editing requirements will re-analyze the job profile and may change how candidates are scored.

#### Toggling Job Visibility

1. Find the job in the list
2. Click the **👁️ Eye** icon to toggle visibility
3. Hidden jobs won't appear in the Job Seeker portal

#### Deleting a Job

1. Find the job in the list
2. Click the **🗑️ Delete** button
3. Confirm the deletion

**Warning:** Deleting a job also removes all associated applications.

### Reviewing Applicants

#### Accessing Applicant List

1. Find a job in the jobs table
2. Click the row or **View Applicants** button
3. See all applications for that job

#### Applicant List View

Each applicant card shows:

- **Name** - Applicant's full name
- **Email** - Contact email
- **Applied Date** - When they applied
- **Status Badge** - Current workflow status
- **AI Match Score** - AI-generated score with bucket indicator

#### AI Score Badges

| Badge Color | Bucket | Score Range | Meaning |
|-------------|--------|-------------|---------|
| 🟢 Green | PASS | 70-100 | Meets all must-have requirements |
| 🟡 Yellow | REVIEW | 40-69 | Needs human review |
| 🔴 Red | REJECT | 0-39 | Does not meet requirements |

#### Viewing Applicant Details

Click on an applicant to see their full profile:

**Personal Information:**
- Contact details
- Current company
- Location
- LinkedIn/Portfolio links

**Application Content:**
- Cover letter
- Experience summary
- Education
- Skills
- Languages

**AI Scoring Analysis:**
- Overall score (0-100)
- Confidence level
- Bucket classification
- Detailed reasons with evidence
- Missing information
- Improvement areas

**CV Data:**
- Evidence snippets (key lines from resume)
- Resume text excerpt
- Download resume button

#### Understanding AI Reasons

Each AI reason includes:

```
Claim: "Candidate has 5+ years React experience"
Evidence: 
  - "CV: 'Senior React Developer at TechCorp (2019-2024)'"
  - "Form: Skills include React, TypeScript"
```

**Source Prefixes:**
- **CV:** Evidence from uploaded resume
- **Form:** Evidence from application form
- **Job:** Reference to job requirements

#### Updating Applicant Status

1. Open applicant details
2. Use the **Status** dropdown
3. Select new status

**Available Statuses:**

| Status | Description |
|--------|-------------|
| `New` | Just received, not reviewed |
| `Reviewing` | Under HR evaluation |
| `Interview` | Scheduled for interview |
| `Offer` | Offer extended |
| `Hired` | Accepted and hired |
| `Rejected` | Not proceeding |

**Important:** The AI bucket (PASS/REVIEW/REJECT) is advisory. The HR status is your actual workflow state.

#### Rescoring an Applicant

If you want a fresh AI evaluation:

1. Open applicant details
2. Click **🔄 Rescore with AI**
3. Wait for new score to generate

**When to Rescore:**
- After updating job requirements
- If you suspect the initial score was inaccurate
- When reviewing borderline candidates

#### Downloading Resumes

1. Open applicant details
2. Click **📄 Download Resume** button
3. Resume downloads in original format (PDF/DOCX)

### Sorting and Filtering Applicants

#### Sort Options

Click column headers to sort by:
- Name (alphabetical)
- Applied Date (newest/oldest)
- AI Score (highest/lowest)
- Status

#### Filter Options

- **Search:** Filter by name or email
- **Status:** Filter by workflow status
- **AI Bucket:** Filter by PASS/REVIEW/REJECT

---

## Understanding AI Scores

### How Scoring Works

1. **Job Profile Extraction**
   - When you create/edit a job, AI analyzes requirements
   - Categorizes into: Must-Have, Good-to-Have, Nice-to-Have

2. **Candidate Evaluation**
   - AI reads application form data
   - AI extracts text from uploaded resume
   - Compares candidate qualifications against job profile

3. **Score Generation**
   - Assigns bucket: PASS, REVIEW, or REJECT
   - Calculates numeric score (0-100)
   - Provides evidence-backed reasoning
   - Notes missing information

### Score Components

| Component | Description |
|-----------|-------------|
| **Bucket** | Classification (PASS/REVIEW/REJECT) |
| **Score** | Numeric value 0-100 |
| **Confidence** | AI's certainty level (0-100%) |
| **Reasons** | Evidence-backed findings |
| **Missing Info** | What couldn't be verified |

### Bucket Criteria

**PASS (70-100):**
- Candidate clearly meets ALL must-have requirements
- Strong evidence in resume/application
- High confidence score

**REVIEW (40-69):**
- Some must-have requirements unclear
- Partial evidence available
- Needs human judgment

**REJECT (0-39):**
- Candidate definitively fails a must-have requirement
- Clear gap in required qualifications

### Interpreting Confidence Levels

| Confidence | Meaning |
|------------|---------|
| 80-100% | High certainty, clear evidence |
| 50-79% | Medium certainty, some inference |
| 0-49% | Low certainty, significant gaps |

### AI Limitations

The AI scoring system:

✅ **Does:**
- Extract facts from resumes and forms
- Compare against structured job requirements
- Provide traceable evidence for claims
- Flag missing or unclear information

❌ **Does NOT:**
- Make final hiring decisions
- Evaluate soft skills or cultural fit
- Consider factors not in job profile
- Replace human judgment

---

## Workflow Best Practices

### For HR Managers

#### Job Posting Tips

1. **Be Specific with Requirements**
   - Clearly state "required" vs "preferred" qualifications
   - Use specific terms (e.g., "5+ years" not "extensive experience")
   - List concrete skills and tools

2. **Review AI-Generated Profile**
   - After creating a job, check the extracted must/good/nice requirements
   - Edit the job if categorization seems wrong

3. **Use AI Scores as a Starting Point**
   - Sort applicants by AI score to prioritize review
   - Don't automatically reject low scores without review
   - Always read reasoning and evidence

4. **Rescore When Needed**
   - After editing job requirements
   - For borderline candidates
   - If initial score seems off

#### Applicant Review Process

1. **Triage by AI Bucket**
   - Start with PASS candidates for quick wins
   - Review REVIEW candidates carefully
   - Don't ignore REJECT automatically—check reasoning

2. **Verify AI Evidence**
   - Read the cited CV snippets
   - Check if claims match actual resume content
   - Note if evidence is missing for key requirements

3. **Document Decisions**
   - Use status updates to track progress
   - Consider adding notes for future reference

### For Job Seekers

#### Application Tips

1. **Tailor Your Resume**
   - Include keywords from the job description
   - Clearly state years of experience
   - List specific tools and technologies

2. **Complete All Fields**
   - More information = better AI evaluation
   - Don't skip optional fields
   - Add all relevant skills

3. **Use Readable Resume Format**
   - PDF with searchable text (not scanned images)
   - Clear section headers
   - Bullet points for experience items

4. **Match Job Requirements**
   - Read requirements carefully
   - Highlight matching qualifications in cover letter
   - Add relevant certifications and training

---

## Frequently Asked Questions

### General

**Q: Is my data secure?**
A: This is a demo application. In production, proper security measures would be implemented.

**Q: Can I delete my application?**
A: Currently, only HR managers can delete applications. Contact the hiring team for removal requests.

### For Job Seekers

**Q: Why didn't I get a high AI score?**
A: The AI scores based on explicit matches to job requirements. Ensure your resume clearly states relevant experience and skills.

**Q: Can I update my application?**
A: Currently, you would need to reapply. Future versions may support application updates.

**Q: What file formats are accepted for resumes?**
A: PDF and DOCX files up to 10MB.

### For HR Managers

**Q: How do I see why an applicant got a certain score?**
A: Click on the applicant to view detailed AI reasoning with evidence citations.

**Q: Can I override AI scores?**
A: The AI bucket is advisory only. Use the status field to make actual hiring decisions regardless of AI recommendation.

**Q: Why are some applicants showing "No AI Score"?**
A: This can happen if:
- The API key is not configured
- CV extraction failed
- AI scoring encountered an error
Use the "Rescore" button to retry.

**Q: How do I ensure consistent scoring across applicants?**
A: All applicants for the same job are scored against the same extracted job profile. Avoid editing job requirements mid-hiring cycle if possible.

**Q: What happens when I edit a job's requirements?**
A: The job profile is re-analyzed. Existing cached scores may be invalidated, meaning applicants may get new scores on their next view or rescore.

---

## Keyboard Shortcuts

| Shortcut | Action |
|----------|--------|
| `Enter` | Submit search / Add skill |
| `Escape` | Close modal dialogs |

---

## Getting Help

### Application Issues

1. Check browser console for errors (F12 → Console)
2. Verify backend is running
3. See [Troubleshooting Guide](./DEPLOYMENT_SETUP.md#troubleshooting)

### Feature Requests

This is a demo application for educational purposes. For production use, additional features would be needed.

---

## Related Documentation

- [Architecture Overview](./ARCHITECTURE.md)
- [AI Scoring System](./AI_SCORING_SYSTEM.md)
- [Deployment & Setup](./DEPLOYMENT_SETUP.md)

---

*Last Updated: January 2026*
