import { createContext, useContext, useState, useEffect, ReactNode } from "react";

// API Base URL - use environment variable or default to localhost
const API_BASE_URL = import.meta.env.VITE_API_BASE_URL || "http://localhost:8001";

export type LanguageProficiency = "A1" | "A2" | "B1" | "B2" | "C1" | "C2";

export interface Language {
  language: string;
  proficiency: LanguageProficiency;
}

interface JobPosting {
  id: string;
  title: string;
  department: string;
  location: string;
  type: string;
  status: string;
  postedDate: string;
  applicants: number;
  description: string;
  requirements: string[];
  salary: string;
  visibleToApplicants: boolean;
  suggestedSkills?: string[];
  requiredLanguages?: Language[];
}

// AI Score can be a number (legacy) or a rich object with reasoning
interface ScoringReason {
  claim: string;
  evidence: string;
}

interface AIScoreObject {
  overall_score: number;
  bucket: "PASS" | "REVIEW" | "REJECT";
  confidence?: number;
  reasons: ScoringReason[];
  missing_info: string[];
  red_flags?: string[];
  improvement_areas?: string[];
}

type AIScore = number | AIScoreObject;

interface Applicant {
  id: string;
  name: string;
  email: string;
  phone: string;
  status: "new" | "reviewing" | "interview" | "offer" | "hired" | "rejected";
  appliedDate: string;
  resume: string;
  coverLetter: string;
  experience: string;
  education: string;
  skills: string[];
  location: string;
  linkedin?: string;
  portfolio?: string;
  currentCompany?: string;
  expectedSalary?: string;
  noticePeriod?: string;
  languages?: Language[];
  aiScore?: AIScore;
}

interface JobsContextType {
  jobs: JobPosting[];
  applicants: Record<string, Applicant[]>;
  addJob: (job: JobPosting) => Promise<void>;
  updateJob: (jobId: string, updates: Partial<JobPosting>) => Promise<void>;
  deleteJob: (jobId: string) => Promise<void>;
  addApplication: (jobId: string, applicant: Applicant) => void;
  updateApplicantStatus: (jobId: string, applicantId: string, status: Applicant["status"]) => void;
  updateApplicant: (jobId: string, applicantId: string, updates: Partial<Applicant>) => void;
  deleteApplicant: (jobId: string, applicantId: string) => void;
}

/**
 * Normalize a job object to ensure all required fields exist with safe defaults.
 * Prevents React crashes when backend returns incomplete data.
 */
function normalizeJob(job: Partial<JobPosting>): JobPosting {
  return {
    id: job.id || String(Date.now()),
    title: job.title || "",
    department: job.department || "",
    location: job.location || "",
    type: job.type || "Full-time",
    status: job.status || "active",
    postedDate: job.postedDate || new Date().toISOString().split('T')[0],
    applicants: typeof job.applicants === 'number' ? job.applicants : 0,
    description: job.description || "",
    requirements: Array.isArray(job.requirements) ? job.requirements : [],
    salary: job.salary || "",
    visibleToApplicants: typeof job.visibleToApplicants === 'boolean' ? job.visibleToApplicants : true,
    suggestedSkills: Array.isArray(job.suggestedSkills) ? job.suggestedSkills : undefined,
    requiredLanguages: Array.isArray(job.requiredLanguages) ? job.requiredLanguages : undefined,
  };
}

const JobsContext = createContext<JobsContextType | undefined>(undefined);

export function JobsProvider({ children }: { children: ReactNode }) {
  // Start with empty state - backend is the only source of truth
  const [jobs, setJobs] = useState<JobPosting[]>([]);
  const [applicants, setApplicants] = useState<Record<string, Applicant[]>>({});
  const [isLoading, setIsLoading] = useState(true);

  // Fetch jobs and applicants from backend on mount - backend is the ONLY source of truth
  useEffect(() => {
    const fetchData = async () => {
      try {
        // Fetch jobs - always set to backend response (even if empty)
        const jobsRes = await fetch(`${API_BASE_URL}/api/jobs`);
        if (jobsRes.ok) {
          const jobsData = await jobsRes.json();
          // Normalize all jobs to ensure required fields exist
          const normalizedJobs = (jobsData.jobs || []).map(normalizeJob);
          setJobs(normalizedJobs);
        } else {
          console.error("Failed to fetch jobs:", jobsRes.status);
          setJobs([]);
        }

        // Fetch applicants - always set to backend response (even if empty)
        const applicantsRes = await fetch(`${API_BASE_URL}/api/applicants`);
        if (applicantsRes.ok) {
          const applicantsData = await applicantsRes.json();
          setApplicants(applicantsData.applicants || {});
        } else {
          console.error("Failed to fetch applicants:", applicantsRes.status);
          setApplicants({});
        }
      } catch (error) {
        console.error("Failed to fetch data from backend:", error);
        // On error, set empty state (no fallback to mock data)
        setJobs([]);
        setApplicants({});
      } finally {
        setIsLoading(false);
      }
    };

    fetchData();
  }, []);

  const addJob = async (job: JobPosting) => {
    try {
      // Call backend API to create job
      const response = await fetch(`${API_BASE_URL}/api/jobs`, {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
        },
        body: JSON.stringify({
          title: job.title,
          department: job.department,
          location: job.location,
          type: job.type,
          status: job.status,
          description: job.description,
          requirements: job.requirements,
          salary: job.salary,
          visibleToApplicants: job.visibleToApplicants,
          suggestedSkills: job.suggestedSkills,
          requiredLanguages: job.requiredLanguages,
        }),
      });
      
      if (response.ok) {
        const data = await response.json();
        // Use the job returned from backend (has correct ID), normalized for safety
        const createdJob = normalizeJob(data.job || data);
        setJobs(prev => [...prev, createdJob]);
      } else {
        console.error("Failed to create job on backend");
        // Fallback: still add locally for demo purposes
        setJobs(prev => [...prev, normalizeJob(job)]);
      }
    } catch (error) {
      console.error("Failed to create job:", error);
      // Fallback: still add locally for demo purposes
      setJobs(prev => [...prev, normalizeJob(job)]);
    }
  };

  const updateJob = async (jobId: string, updates: Partial<JobPosting>) => {
    // Find the current job to merge with updates
    const currentJob = jobs.find(job => job.id === jobId);
    if (!currentJob) {
      console.error("Job not found:", jobId);
      return;
    }
    
    // Merge updates with current job data
    const updatedJob = { ...currentJob, ...updates };
    
    // Optimistically update local state
    setJobs(prev => prev.map(job => 
      job.id === jobId ? updatedJob : job
    ));
    
    try {
      // Call backend API to update job - send FULL job object
      const response = await fetch(`${API_BASE_URL}/api/jobs/${jobId}`, {
        method: 'PUT',
        headers: {
          'Content-Type': 'application/json',
        },
        body: JSON.stringify(updatedJob),
      });
      
      if (!response.ok) {
        // Revert on failure
        setJobs(prev => prev.map(job => 
          job.id === jobId ? currentJob : job
        ));
        console.error("Failed to update job on backend");
      }
    } catch (error) {
      // Revert on error
      setJobs(prev => prev.map(job => 
        job.id === jobId ? currentJob : job
      ));
      console.error("Failed to update job:", error);
    }
  };

  const deleteJob = async (jobId: string) => {
    // Optimistically update local state
    setJobs(prev => prev.filter(job => job.id !== jobId));
    setApplicants(prev => {
      const { [jobId]: _, ...rest } = prev;
      return rest;
    });
    
    try {
      // Call backend API to delete job
      const response = await fetch(`${API_BASE_URL}/api/jobs/${jobId}`, {
        method: 'DELETE',
      });
      
      if (!response.ok) {
        console.error("Failed to delete job on backend");
      }
    } catch (error) {
      console.error("Failed to delete job:", error);
    }
  };

  const addApplication = (jobId: string, applicant: Applicant) => {
    setApplicants(prev => ({
      ...prev,
      [jobId]: [...(prev[jobId] || []), applicant]
    }));
    
    // Update applicant count for the job
    setJobs(prev => prev.map(job => 
      job.id === jobId ? { ...job, applicants: (job.applicants || 0) + 1 } : job
    ));
  };

  const updateApplicantStatus = (jobId: string, applicantId: string, status: Applicant["status"]) => {
    setApplicants(prev => ({
      ...prev,
      [jobId]: prev[jobId]?.map(app => 
        app.id === applicantId ? { ...app, status } : app
      ) || []
    }));
  };

  const updateApplicant = (jobId: string, applicantId: string, updates: Partial<Applicant>) => {
    setApplicants(prev => ({
      ...prev,
      [jobId]: prev[jobId]?.map(app => 
        app.id === applicantId ? { ...app, ...updates } : app
      ) || []
    }));
  };

  const deleteApplicant = (jobId: string, applicantId: string) => {
    setApplicants(prev => ({
      ...prev,
      [jobId]: prev[jobId]?.filter(app => app.id !== applicantId) || []
    }));
    
    // Update applicant count for the job
    setJobs(prev => prev.map(job => 
      job.id === jobId ? { ...job, applicants: Math.max(0, (job.applicants || 0) - 1) } : job
    ));
  };

  return (
    <JobsContext.Provider value={{
      jobs,
      applicants,
      addJob,
      updateJob,
      deleteJob,
      addApplication,
      updateApplicantStatus,
      updateApplicant,
      deleteApplicant
    }}>
      {children}
    </JobsContext.Provider>
  );
}

export function useJobs() {
  const context = useContext(JobsContext);
  if (!context) {
    throw new Error("useJobs must be used within JobsProvider");
  }
  return context;
}