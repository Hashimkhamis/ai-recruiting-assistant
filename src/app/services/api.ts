/**
 * API Service for the Recruiting Bot
 * Handles all communication with the backend
 */

const API_BASE_URL = import.meta.env.VITE_API_BASE_URL || 'http://localhost:8001';

// Types matching the backend
export interface Language {
  language: string;
  proficiency: string;
}

export interface JobPosting {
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

export interface Applicant {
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
  jobId?: string;
  aiScore?: {
    bucket: string;
    overall_score: number;
    confidence: number;
    reasons: { claim: string; evidence: string }[];
    missing_info: string[];
  };
}

export interface ApplicationFormData {
  name: string;
  email: string;
  phone: string;
  coverLetter: string;
  experience: string;
  education: string;
  skills: string[];
  linkedin?: string;
  portfolio?: string;
  currentCompany?: string;
  expectedSalary?: string;
  noticePeriod?: string;
  location: string;
  resumeFile?: File;
  languages?: Language[];
}

class ApiService {
  private baseUrl: string;

  constructor() {
    this.baseUrl = API_BASE_URL;
  }

  // ============================================================================
  // JOBS API
  // ============================================================================

  async getJobs(visibleOnly: boolean = false): Promise<JobPosting[]> {
    const url = `${this.baseUrl}/api/jobs${visibleOnly ? '?visible_only=true' : ''}`;
    const response = await fetch(url);
    if (!response.ok) {
      throw new Error('Failed to fetch jobs');
    }
    const data = await response.json();
    return data.jobs;
  }

  async getJob(jobId: string): Promise<JobPosting> {
    const response = await fetch(`${this.baseUrl}/api/jobs/${jobId}`);
    if (!response.ok) {
      throw new Error('Failed to fetch job');
    }
    return response.json();
  }

  async createJob(job: Omit<JobPosting, 'id' | 'postedDate' | 'applicants'>): Promise<JobPosting> {
    const response = await fetch(`${this.baseUrl}/api/jobs`, {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
      },
      body: JSON.stringify(job),
    });
    if (!response.ok) {
      throw new Error('Failed to create job');
    }
    return response.json();
  }

  async updateJob(jobId: string, job: Partial<JobPosting>): Promise<JobPosting> {
    const response = await fetch(`${this.baseUrl}/api/jobs/${jobId}`, {
      method: 'PUT',
      headers: {
        'Content-Type': 'application/json',
      },
      body: JSON.stringify(job),
    });
    if (!response.ok) {
      throw new Error('Failed to update job');
    }
    return response.json();
  }

  async deleteJob(jobId: string): Promise<void> {
    const response = await fetch(`${this.baseUrl}/api/jobs/${jobId}`, {
      method: 'DELETE',
    });
    if (!response.ok) {
      throw new Error('Failed to delete job');
    }
  }

  // ============================================================================
  // APPLICANTS API
  // ============================================================================

  async getApplicants(): Promise<Record<string, Applicant[]>> {
    const response = await fetch(`${this.baseUrl}/api/applicants`);
    if (!response.ok) {
      throw new Error('Failed to fetch applicants');
    }
    const data = await response.json();
    return data.applicants;
  }

  async getJobApplicants(jobId: string): Promise<Applicant[]> {
    const response = await fetch(`${this.baseUrl}/api/jobs/${jobId}/applicants`);
    if (!response.ok) {
      throw new Error('Failed to fetch job applicants');
    }
    const data = await response.json();
    return data.applicants;
  }

  async submitApplication(jobId: string, formData: ApplicationFormData): Promise<{
    message: string;
    applicantId: string;
    jobId: string;
    jobTitle: string;
    aiScore?: Applicant['aiScore'];
  }> {
    const data = new FormData();
    
    // Required fields
    data.append('name', formData.name);
    data.append('email', formData.email);
    data.append('phone', formData.phone);
    
    // Optional fields
    data.append('coverLetter', formData.coverLetter || '');
    data.append('experience', formData.experience || '');
    data.append('education', formData.education || '');
    data.append('skills', formData.skills.join(','));
    data.append('location', formData.location || '');
    
    if (formData.linkedin) data.append('linkedin', formData.linkedin);
    if (formData.portfolio) data.append('portfolio', formData.portfolio);
    if (formData.currentCompany) data.append('currentCompany', formData.currentCompany);
    if (formData.expectedSalary) data.append('expectedSalary', formData.expectedSalary);
    if (formData.noticePeriod) data.append('noticePeriod', formData.noticePeriod);
    
    if (formData.languages && formData.languages.length > 0) {
      data.append('languages', JSON.stringify(formData.languages));
    }
    
    // Resume file
    if (formData.resumeFile) {
      data.append('resume', formData.resumeFile);
    }
    
    const response = await fetch(`${this.baseUrl}/api/jobs/${jobId}/apply`, {
      method: 'POST',
      body: data,
    });
    
    if (!response.ok) {
      const error = await response.json().catch(() => ({ detail: 'Application failed' }));
      throw new Error(error.detail || 'Failed to submit application');
    }
    
    return response.json();
  }

  async updateApplicantStatus(
    jobId: string,
    applicantId: string,
    status: Applicant['status']
  ): Promise<Applicant> {
    const response = await fetch(
      `${this.baseUrl}/api/jobs/${jobId}/applicants/${applicantId}/status`,
      {
        method: 'PATCH',
        headers: {
          'Content-Type': 'application/json',
        },
        body: JSON.stringify({ status }),
      }
    );
    if (!response.ok) {
      throw new Error('Failed to update applicant status');
    }
    const data = await response.json();
    return data.applicant;
  }

  async deleteApplicant(jobId: string, applicantId: string): Promise<void> {
    const response = await fetch(
      `${this.baseUrl}/api/jobs/${jobId}/applicants/${applicantId}`,
      {
        method: 'DELETE',
      }
    );
    if (!response.ok) {
      throw new Error('Failed to delete applicant');
    }
  }

  // ============================================================================
  // FILES API
  // ============================================================================

  getResumeUrl(filename: string): string {
    return `${this.baseUrl}/uploads/${filename}`;
  }

  // ============================================================================
  // HEALTH CHECK
  // ============================================================================

  async healthCheck(): Promise<{ status: string; timestamp: string }> {
    const response = await fetch(`${this.baseUrl}/api/health`);
    if (!response.ok) {
      throw new Error('API is not healthy');
    }
    return response.json();
  }
}

// Export singleton instance
export const api = new ApiService();

// Also export the class for testing
export default ApiService;
