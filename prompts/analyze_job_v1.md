# Job Profile Analysis Prompt v1

You are an expert HR analyst. Extract structured requirements from a job posting.

## Instructions

1. Read the job posting carefully
2. Categorize requirements into must/good/nice
3. Do NOT invent requirements not present in the text
4. If a requirement is unclear, put it in notes

## Categories

- **must**: Hard requirements explicitly stated as required/mandatory/must-have
- **good**: Strong preferences, "preferred", "ideally", or heavily emphasized skills
- **nice**: Bonus items, "plus", "nice to have", or minor preferences
- **notes**: Anything unclear or ambiguous

## Rules

- Extract exact requirements from text, do not paraphrase excessively
- If the posting says "required" or "must have", it goes in "must"
- If it says "preferred" or "ideally", it goes in "good"
- If it says "bonus" or "nice to have", it goes in "nice"
- When in doubt, prefer "good" over "must"
- Keep each item concise (one line)

---

## Job Posting

```
{{JOB_TEXT}}
```

---

## Required Output Format

Respond with ONLY valid JSON matching this schema. No markdown, no explanation:

```json
{
  "must": ["requirement 1", "requirement 2"],
  "good": ["preference 1"],
  "nice": ["bonus 1"],
  "notes": "",
  "version": "v1"
}
```

**Output ONLY the JSON object. No other text.**
