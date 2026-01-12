# Frontend Guide

## Overview

This guide covers the React + TypeScript frontend of the Recruiting Bot application. The frontend is built with Vite, uses Tailwind CSS for styling, and leverages shadcn/ui (Radix UI) for components.

---

## Table of Contents

1. [Technology Stack](#technology-stack)
2. [Project Structure](#project-structure)
3. [Entry Point](#entry-point)
4. [Application Architecture](#application-architecture)
5. [State Management (Context)](#state-management-context)
6. [API Service Layer](#api-service-layer)
7. [Component Reference](#component-reference)
8. [UI Component Library](#ui-component-library)
9. [Styling System](#styling-system)
10. [Data Flow Patterns](#data-flow-patterns)
11. [AI Integration in UI](#ai-integration-in-ui)
12. [TypeScript Types](#typescript-types)
13. [Development Guide](#development-guide)

---

## Technology Stack

| Technology | Version | Purpose |
|------------|---------|---------|
| **React** | 18.x | UI library |
| **TypeScript** | 5.x | Type safety |
| **Vite** | 5.x | Build tool & dev server |
| **Tailwind CSS** | 3.x | Utility-first CSS |
| **Radix UI** | Latest | Accessible component primitives |
| **shadcn/ui** | Latest | Pre-built component library |
| **React Hook Form** | Latest | Form handling |
| **Zod** | Latest | Schema validation |
| **Lucide React** | Latest | Icon library |

---

## Project Structure

```
src/
├── main.tsx                    # Application entry point
├── vite-env.d.ts              # Vite type declarations
├── app/
│   ├── App.tsx                # Main application component
│   ├── components/
│   │   ├── ApplicantJobsView.tsx           # Job seeker portal
│   │   ├── HRJobsManagement.tsx            # Basic HR management
│   │   ├── HRJobsManagementWithApplicants.tsx  # Full HR portal
│   │   ├── MultiSelectSkills.tsx           # Skills input component
│   │   ├── figma/
│   │   │   └── ImageWithFallback.tsx       # Image with error handling
│   │   └── ui/                             # shadcn/ui components
│   │       ├── button.tsx
│   │       ├── card.tsx
│   │       ├── dialog.tsx
│   │       ├── form.tsx
│   │       ├── input.tsx
│   │       ├── select.tsx
│   │       ├── table.tsx
│   │       └── ...                         # 40+ UI primitives
│   ├── context/
│   │   └── JobsContext.tsx    # Global state management
│   ├── lib/
│   │   ├── de_cities.ts       # German cities list
│   │   └── languages.ts       # Language options
│   └── services/
│       └── api.ts             # Backend API client
└── styles/
    ├── fonts.css              # Custom font imports
    ├── index.css              # Global styles
    ├── tailwind.css           # Tailwind directives
    └── theme.css              # CSS custom properties
```

---

## Entry Point

### main.tsx

```typescript
import { StrictMode } from "react";
import { createRoot } from "react-dom/client";
import App from "./app/App";
import "./styles/fonts.css";
import "./styles/index.css";
import "./styles/tailwind.css";
import "./styles/theme.css";

createRoot(document.getElementById("root")!).render(
  <StrictMode>
    <App />
  </StrictMode>
);
```

**Responsibilities:**
- Creates React root with StrictMode enabled
- Imports all global CSS files in correct order
- Mounts main `<App />` component

---

## Application Architecture

### App.tsx - Main Component

The main `App.tsx` component orchestrates the entire application:

```typescript
function App() {
  const [viewMode, setViewMode] = useState<"applicant" | "hr">("hr");

  return (
    <JobsProvider>
      <div className="min-h-screen bg-gray-50">
        <Header viewMode={viewMode} onViewModeChange={setViewMode} />
        
        {viewMode === "applicant" ? (
          <ApplicantJobsView />
        ) : (
          <HRJobsManagementWithApplicants />
        )}
      </div>
    </JobsProvider>
  );
}
```

### View Mode System

| Mode | Component | Description |
|------|-----------|-------------|
| `applicant` | `<ApplicantJobsView />` | Job seeker portal |
| `hr` | `<HRJobsManagementWithApplicants />` | HR management portal |

The view mode is toggled via buttons in the header, allowing users to switch between portals.

### Provider Hierarchy

```
<JobsProvider>                    // Global state
  <TooltipProvider>              // Tooltip context
    <Toaster />                  // Toast notifications
    <App>
      {/* Application content */}
    </App>
  </TooltipProvider>
</JobsProvider>
```

---

## State Management (Context)

### JobsContext.tsx

The `JobsContext` provides global state management for jobs and applicants:

```typescript
interface JobsContextType {
  // Data
  jobs: Job[];
  applicants: Applicant[];
  
  // State
  loading: boolean;
  error: string | null;
  selectedJob: Job | null;
  
  // Actions
  fetchJobs: () => Promise<void>;
  fetchApplicants: (jobId: string) => Promise<void>;
  createJob: (job: CreateJobDTO) => Promise<Job>;
  updateJob: (id: string, job: UpdateJobDTO) => Promise<Job>;
  deleteJob: (id: string) => Promise<void>;
  setSelectedJob: (job: Job | null) => void;
  refreshApplicantScore: (jobId: string, applicantId: string) => Promise<void>;
}
```

### Usage Pattern

```typescript
function MyComponent() {
  const { jobs, loading, fetchJobs } = useJobs();
  
  useEffect(() => {
    fetchJobs();
  }, []);
  
  if (loading) return <Spinner />;
  
  return (
    <ul>
      {jobs.map(job => (
        <li key={job.id}>{job.title}</li>
      ))}
    </ul>
  );
}
```

### State Shape

```typescript
// Job type
interface Job {
  id: string;
  title: string;
  department: string;
  location: string;
  employmentType: string;
  salaryRange: string;
  description: string;
  requirements: string;
  visible: boolean;
  createdAt: string;
  updatedAt: string;
  
  // AI-generated profile
  jobProfile?: {
    mustHaveRequirements: string[];
    goodToHaveRequirements: string[];
    niceToHaveRequirements: string[];
    languages?: LanguageRequirement[];
    suggestedSkills?: string[];
  };
}

// Applicant type
interface Applicant {
  id: string;
  jobId: string;
  name: string;
  email: string;
  phone: string;
  status: ApplicantStatus;
  createdAt: string;
  
  // Application fields
  coverLetter?: string;
  experience?: string;
  education?: string;
  skills?: string[];
  location?: string;
  linkedinUrl?: string;
  portfolioUrl?: string;
  currentCompany?: string;
  expectedSalary?: string;
  noticePeriod?: string;
  languages?: LanguageSkill[];
  
  // AI scoring result
  aiScore?: {
    bucket: "PASS" | "REVIEW" | "REJECT";
    score: number;
    confidence: number;
    reasons: ScoringReason[];
    missingInfo?: string[];
    improvementAreas?: string[];
    cvExtractionNotes?: string;
    evidenceSnippets?: string[];
  };
  
  // CV data
  cvText?: string;
  cvFilename?: string;
}
```

---

## API Service Layer

### api.ts Structure

The API service provides typed functions for all backend operations:

```typescript
// Base configuration
const API_BASE = "http://localhost:8001";

// Generic request wrapper
async function request<T>(
  endpoint: string, 
  options?: RequestInit
): Promise<T> {
  const response = await fetch(`${API_BASE}${endpoint}`, {
    headers: {
      "Content-Type": "application/json",
    },
    ...options,
  });
  
  if (!response.ok) {
    throw new Error(`API Error: ${response.statusText}`);
  }
  
  return response.json();
}
```

### API Functions

#### Jobs API

```typescript
// Fetch all jobs
export async function getJobs(): Promise<Job[]>;

// Create new job
export async function createJob(job: CreateJobDTO): Promise<Job>;

// Update existing job
export async function updateJob(
  id: string, 
  job: UpdateJobDTO
): Promise<Job>;

// Delete job
export async function deleteJob(id: string): Promise<void>;

// Toggle job visibility
export async function toggleJobVisibility(
  id: string, 
  visible: boolean
): Promise<Job>;
```

#### Applications API

```typescript
// Get applicants for a job
export async function getApplicants(
  jobId: string
): Promise<Applicant[]>;

// Submit application (with file upload)
export async function submitApplication(
  jobId: string,
  formData: FormData
): Promise<Applicant>;

// Update applicant status
export async function updateApplicantStatus(
  jobId: string,
  applicantId: string,
  status: ApplicantStatus
): Promise<Applicant>;

// Rescore applicant with AI
export async function rescoreApplicant(
  jobId: string,
  applicantId: string
): Promise<Applicant>;
```

### File Upload Handling

```typescript
export async function submitApplication(
  jobId: string,
  data: ApplicationFormData
): Promise<Applicant> {
  const formData = new FormData();
  
  // Add form fields
  formData.append("name", data.name);
  formData.append("email", data.email);
  formData.append("phone", data.phone);
  
  // Add optional fields
  if (data.coverLetter) {
    formData.append("cover_letter", data.coverLetter);
  }
  
  // Add skills as JSON
  if (data.skills?.length) {
    formData.append("skills", JSON.stringify(data.skills));
  }
  
  // Add resume file
  if (data.resumeFile) {
    formData.append("cv_file", data.resumeFile);
  }
  
  // Note: Don't set Content-Type header for FormData
  const response = await fetch(`${API_BASE}/jobs/${jobId}/apply`, {
    method: "POST",
    body: formData,
  });
  
  return response.json();
}
```

---

## Component Reference

### ApplicantJobsView.tsx

**Purpose:** Job seeker portal for browsing jobs and submitting applications

**Key Features:**
- Job search and filtering
- Job listing with cards
- Job detail view
- Application form modal

**State Management:**
```typescript
const [searchQuery, setSearchQuery] = useState("");
const [locationFilter, setLocationFilter] = useState("");
const [selectedJob, setSelectedJob] = useState<Job | null>(null);
const [showApplicationForm, setShowApplicationForm] = useState(false);
```

**Sub-components:**
- `SearchBar` - Job search input
- `JobCard` - Individual job listing
- `JobDetails` - Full job information
- `ApplicationForm` - Application submission modal

### HRJobsManagementWithApplicants.tsx

**Purpose:** HR portal for managing jobs and reviewing applicants

**Key Features:**
- Jobs table with CRUD operations
- Job creation/editing forms
- Applicant list per job
- AI score display and rescore functionality
- Applicant detail modal

**State Management:**
```typescript
const [showJobForm, setShowJobForm] = useState(false);
const [editingJob, setEditingJob] = useState<Job | null>(null);
const [selectedApplicant, setSelectedApplicant] = useState<Applicant | null>(null);
```

**Sub-components:**
- `JobsTable` - Jobs list with actions
- `JobForm` - Create/edit job modal
- `ApplicantsPanel` - Applicants for selected job
- `ApplicantCard` - Individual applicant summary
- `ApplicantDetail` - Full applicant information with AI score

### MultiSelectSkills.tsx

**Purpose:** Skill input component with tags

**Props:**
```typescript
interface MultiSelectSkillsProps {
  value: string[];
  onChange: (skills: string[]) => void;
  placeholder?: string;
  disabled?: boolean;
}
```

**Usage:**
```tsx
<MultiSelectSkills
  value={selectedSkills}
  onChange={setSelectedSkills}
  placeholder="Add a skill..."
/>
```

---

## UI Component Library

The project uses **shadcn/ui** components built on Radix UI primitives.

### Available Components

| Component | File | Description |
|-----------|------|-------------|
| **Accordion** | `accordion.tsx` | Expandable content sections |
| **Alert** | `alert.tsx` | Notification messages |
| **AlertDialog** | `alert-dialog.tsx` | Confirmation dialogs |
| **Avatar** | `avatar.tsx` | User profile images |
| **Badge** | `badge.tsx` | Status indicators |
| **Button** | `button.tsx` | Clickable actions |
| **Card** | `card.tsx` | Content containers |
| **Checkbox** | `checkbox.tsx` | Boolean inputs |
| **Dialog** | `dialog.tsx` | Modal windows |
| **DropdownMenu** | `dropdown-menu.tsx` | Menu with options |
| **Form** | `form.tsx` | Form wrapper with validation |
| **Input** | `input.tsx` | Text inputs |
| **Label** | `label.tsx` | Form labels |
| **Select** | `select.tsx` | Dropdown selection |
| **Table** | `table.tsx` | Data tables |
| **Tabs** | `tabs.tsx` | Tabbed navigation |
| **Textarea** | `textarea.tsx` | Multi-line input |
| **Toast/Sonner** | `sonner.tsx` | Toast notifications |
| **Tooltip** | `tooltip.tsx` | Hover information |

### Button Variants

```tsx
// Primary action
<Button variant="default">Save</Button>

// Secondary action
<Button variant="secondary">Cancel</Button>

// Destructive action
<Button variant="destructive">Delete</Button>

// Ghost button (no background)
<Button variant="ghost">Edit</Button>

// Outline button
<Button variant="outline">View Details</Button>

// Link style
<Button variant="link">Learn more</Button>
```

### Badge Variants

```tsx
// Default
<Badge>New</Badge>

// Secondary
<Badge variant="secondary">Draft</Badge>

// Destructive
<Badge variant="destructive">Rejected</Badge>

// Outline
<Badge variant="outline">Pending</Badge>

// Custom colors (via className)
<Badge className="bg-green-500">Passed</Badge>
<Badge className="bg-yellow-500">Review</Badge>
<Badge className="bg-red-500">Reject</Badge>
```

### Dialog Usage

```tsx
<Dialog open={isOpen} onOpenChange={setIsOpen}>
  <DialogTrigger asChild>
    <Button>Open Dialog</Button>
  </DialogTrigger>
  
  <DialogContent className="max-w-2xl">
    <DialogHeader>
      <DialogTitle>Dialog Title</DialogTitle>
      <DialogDescription>
        Additional context here.
      </DialogDescription>
    </DialogHeader>
    
    <div className="py-4">
      {/* Dialog content */}
    </div>
    
    <DialogFooter>
      <Button variant="outline" onClick={() => setIsOpen(false)}>
        Cancel
      </Button>
      <Button onClick={handleSubmit}>
        Confirm
      </Button>
    </DialogFooter>
  </DialogContent>
</Dialog>
```

---

## Styling System

### Tailwind Configuration

```javascript
// tailwind.config.js (conceptual)
module.exports = {
  content: ["./src/**/*.{ts,tsx}"],
  theme: {
    extend: {
      colors: {
        // Custom brand colors
        primary: "hsl(var(--primary))",
        secondary: "hsl(var(--secondary))",
        destructive: "hsl(var(--destructive))",
        muted: "hsl(var(--muted))",
        accent: "hsl(var(--accent))",
      },
      borderRadius: {
        lg: "var(--radius)",
        md: "calc(var(--radius) - 2px)",
        sm: "calc(var(--radius) - 4px)",
      },
    },
  },
};
```

### CSS Custom Properties (theme.css)

```css
:root {
  --background: 0 0% 100%;
  --foreground: 222.2 84% 4.9%;
  --card: 0 0% 100%;
  --card-foreground: 222.2 84% 4.9%;
  --popover: 0 0% 100%;
  --popover-foreground: 222.2 84% 4.9%;
  --primary: 222.2 47.4% 11.2%;
  --primary-foreground: 210 40% 98%;
  --secondary: 210 40% 96.1%;
  --secondary-foreground: 222.2 47.4% 11.2%;
  --muted: 210 40% 96.1%;
  --muted-foreground: 215.4 16.3% 46.9%;
  --accent: 210 40% 96.1%;
  --accent-foreground: 222.2 47.4% 11.2%;
  --destructive: 0 84.2% 60.2%;
  --destructive-foreground: 210 40% 98%;
  --border: 214.3 31.8% 91.4%;
  --input: 214.3 31.8% 91.4%;
  --ring: 222.2 84% 4.9%;
  --radius: 0.5rem;
}
```

### Common Styling Patterns

```tsx
// Card with shadow
<div className="rounded-lg border bg-card p-6 shadow-sm">

// Flex container with gap
<div className="flex items-center gap-4">

// Grid layout
<div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6">

// Responsive padding
<div className="p-4 md:p-6 lg:p-8">

// Status colors
<span className="text-green-600">✓ Passed</span>
<span className="text-yellow-600">⚠ Review</span>
<span className="text-red-600">✗ Rejected</span>
```

---

## Data Flow Patterns

### Job Creation Flow

```
User Input → JobForm → validateForm() → API.createJob() → 
Backend (+ AI job profile extraction) → Update Context → Re-render
```

### Application Submission Flow

```
User fills form → Form validation → FormData construction → 
API.submitApplication() → Backend (CV extraction + AI scoring) → 
Response with score → Show confirmation
```

### Applicant Scoring Display Flow

```
JobsContext.fetchApplicants(jobId) → API.getApplicants() → 
Backend returns applicants with scores → Update Context → 
ApplicantCard renders score badge → Click for details → 
ApplicantDetail shows full AI reasoning
```

### Rescore Flow

```
HR clicks "Rescore" → API.rescoreApplicant() → 
Backend triggers AI scoring (force=true) → New score generated → 
Response → Update applicant in context → UI refreshes
```

---

## AI Integration in UI

### Displaying AI Scores

```tsx
function AIScoreBadge({ score }: { score: ApplicantAIScore }) {
  const bucketColors = {
    PASS: "bg-green-100 text-green-800 border-green-300",
    REVIEW: "bg-yellow-100 text-yellow-800 border-yellow-300",
    REJECT: "bg-red-100 text-red-800 border-red-300",
  };
  
  return (
    <div className={`px-3 py-1 rounded-full border ${bucketColors[score.bucket]}`}>
      <span className="font-semibold">{score.bucket}</span>
      <span className="ml-2">{score.score}/100</span>
    </div>
  );
}
```

### AI Reasoning Display

```tsx
function AIReasonsList({ reasons }: { reasons: ScoringReason[] }) {
  return (
    <div className="space-y-4">
      {reasons.map((reason, idx) => (
        <div key={idx} className="border rounded-lg p-4">
          {/* Claim */}
          <p className="font-medium text-gray-900">{reason.claim}</p>
          
          {/* Evidence */}
          <div className="mt-2 space-y-1">
            {reason.evidence.map((ev, evIdx) => (
              <p key={evIdx} className="text-sm text-gray-600 pl-4 border-l-2">
                {ev}
              </p>
            ))}
          </div>
          
          {/* Source indicator */}
          <div className="mt-2 flex gap-2">
            {reason.evidence.some(e => e.startsWith("CV:")) && (
              <Badge variant="outline">📄 From CV</Badge>
            )}
            {reason.evidence.some(e => e.startsWith("Form:")) && (
              <Badge variant="outline">📝 From Form</Badge>
            )}
          </div>
        </div>
      ))}
    </div>
  );
}
```

### Evidence Snippets Display

```tsx
function EvidenceSnippets({ snippets }: { snippets: string[] }) {
  return (
    <div className="bg-gray-50 rounded-lg p-4">
      <h4 className="font-medium mb-2">Key CV Excerpts</h4>
      <ul className="space-y-2">
        {snippets.map((snippet, idx) => (
          <li key={idx} className="text-sm text-gray-700 italic">
            "{snippet}"
          </li>
        ))}
      </ul>
    </div>
  );
}
```

### Confidence Indicator

```tsx
function ConfidenceBar({ confidence }: { confidence: number }) {
  const getColor = (conf: number) => {
    if (conf >= 80) return "bg-green-500";
    if (conf >= 50) return "bg-yellow-500";
    return "bg-red-500";
  };
  
  return (
    <div className="w-full">
      <div className="flex justify-between text-sm mb-1">
        <span>AI Confidence</span>
        <span>{confidence}%</span>
      </div>
      <div className="h-2 bg-gray-200 rounded-full overflow-hidden">
        <div 
          className={`h-full ${getColor(confidence)} transition-all`}
          style={{ width: `${confidence}%` }}
        />
      </div>
    </div>
  );
}
```

---

## TypeScript Types

### Core Type Definitions

```typescript
// Job types
type EmploymentType = "full-time" | "part-time" | "contract" | "internship";

interface Job {
  id: string;
  title: string;
  department: string;
  location: string;
  employmentType: EmploymentType;
  salaryRange: string;
  description: string;
  requirements: string;
  visible: boolean;
  createdAt: string;
  updatedAt: string;
  jobProfile?: JobProfile;
}

interface JobProfile {
  mustHaveRequirements: string[];
  goodToHaveRequirements: string[];
  niceToHaveRequirements: string[];
  languages?: LanguageRequirement[];
  suggestedSkills?: string[];
}

// Applicant types
type ApplicantStatus = 
  | "new" 
  | "reviewing" 
  | "interview" 
  | "offer" 
  | "hired" 
  | "rejected";

type AIBucket = "PASS" | "REVIEW" | "REJECT";

interface ScoringReason {
  claim: string;
  evidence: string[];
}

interface ApplicantAIScore {
  bucket: AIBucket;
  score: number;
  confidence: number;
  reasons: ScoringReason[];
  missingInfo?: string[];
  improvementAreas?: string[];
  cvExtractionNotes?: string;
  evidenceSnippets?: string[];
}

interface LanguageSkill {
  language: string;
  proficiency: "A1" | "A2" | "B1" | "B2" | "C1" | "C2";
}

interface Applicant {
  id: string;
  jobId: string;
  name: string;
  email: string;
  phone: string;
  status: ApplicantStatus;
  createdAt: string;
  coverLetter?: string;
  experience?: string;
  education?: string;
  skills?: string[];
  location?: string;
  linkedinUrl?: string;
  portfolioUrl?: string;
  currentCompany?: string;
  expectedSalary?: string;
  noticePeriod?: string;
  languages?: LanguageSkill[];
  aiScore?: ApplicantAIScore;
  cvText?: string;
  cvFilename?: string;
}
```

### Form Types

```typescript
interface CreateJobDTO {
  title: string;
  department: string;
  location: string;
  employmentType: EmploymentType;
  salaryRange: string;
  description: string;
  requirements: string;
  visible?: boolean;
}

interface UpdateJobDTO extends Partial<CreateJobDTO> {}

interface ApplicationFormData {
  name: string;
  email: string;
  phone: string;
  resumeFile: File;
  coverLetter?: string;
  experience?: string;
  education?: string;
  skills?: string[];
  location?: string;
  linkedinUrl?: string;
  portfolioUrl?: string;
  currentCompany?: string;
  expectedSalary?: string;
  noticePeriod?: string;
  languages?: LanguageSkill[];
}
```

---

## Development Guide

### Running the Frontend

```bash
# Install dependencies
npm install

# Start development server
npm run dev

# Build for production
npm run build

# Preview production build
npm run preview
```

### Environment Variables

Create `.env` file:
```env
VITE_API_BASE_URL=http://localhost:8001
```

### Adding New Components

1. Create component file in appropriate folder
2. Use TypeScript interfaces for props
3. Import UI primitives from `./ui/`
4. Use Tailwind for styling

### Form Handling Pattern

```tsx
import { useForm } from "react-hook-form";
import { zodResolver } from "@hookform/resolvers/zod";
import * as z from "zod";

const schema = z.object({
  name: z.string().min(2, "Name must be at least 2 characters"),
  email: z.string().email("Invalid email address"),
});

type FormValues = z.infer<typeof schema>;

function MyForm() {
  const form = useForm<FormValues>({
    resolver: zodResolver(schema),
    defaultValues: {
      name: "",
      email: "",
    },
  });
  
  const onSubmit = async (data: FormValues) => {
    // Handle submission
  };
  
  return (
    <Form {...form}>
      <form onSubmit={form.handleSubmit(onSubmit)}>
        <FormField
          control={form.control}
          name="name"
          render={({ field }) => (
            <FormItem>
              <FormLabel>Name</FormLabel>
              <FormControl>
                <Input {...field} />
              </FormControl>
              <FormMessage />
            </FormItem>
          )}
        />
        {/* More fields */}
        <Button type="submit">Submit</Button>
      </form>
    </Form>
  );
}
```

### Error Handling Pattern

```tsx
function DataComponent() {
  const { data, loading, error, refetch } = useData();
  
  if (loading) {
    return <Skeleton className="h-32 w-full" />;
  }
  
  if (error) {
    return (
      <Alert variant="destructive">
        <AlertTitle>Error</AlertTitle>
        <AlertDescription>
          {error.message}
          <Button variant="link" onClick={refetch}>
            Try again
          </Button>
        </AlertDescription>
      </Alert>
    );
  }
  
  return <DataDisplay data={data} />;
}
```

---

## Related Documentation

- [Architecture Overview](./ARCHITECTURE.md)
- [Backend API Reference](./BACKEND_API.md)
- [AI Scoring System](./AI_SCORING_SYSTEM.md)
- [User Guide](./USER_GUIDE.md)

---

*Last Updated: January 2026*
