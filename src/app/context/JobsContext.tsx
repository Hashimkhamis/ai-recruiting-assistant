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
}

const JobsContext = createContext<JobsContextType | undefined>(undefined);

// Initial mock data
const initialJobs: JobPosting[] = [
  {
    id: "1",
    title: "Senior Frontend Developer",
    department: "Engineering",
    location: "San Francisco, CA, USA",
    type: "Full-time",
    status: "active",
    postedDate: "2026-01-05",
    applicants: 3,
    description: "We're looking for an experienced Frontend Developer to join our engineering team. You'll be working on cutting-edge web applications using React and TypeScript, collaborating with designers and backend engineers to create exceptional user experiences.\n\nAs a Senior Frontend Developer, you'll lead the development of new features, mentor junior developers, and help shape our technical direction. You'll work in a fast-paced, collaborative environment where your ideas and expertise will directly impact millions of users.\n\nResponsibilities:\n• Design and implement new user-facing features\n• Build reusable code and libraries for future use\n• Ensure the technical feasibility of UI/UX designs\n• Optimize application for maximum speed and scalability\n• Collaborate with other team members and stakeholders\n• Mentor junior developers and conduct code reviews",
    requirements: [
      "5+ years of professional React experience",
      "Strong proficiency in TypeScript and modern JavaScript",
      "Expert knowledge of HTML5, CSS3, and responsive design",
      "Experience with modern build tools (Webpack, Vite, etc.)",
      "Deep understanding of web performance optimization",
      "Familiarity with testing frameworks (Jest, React Testing Library)",
      "Strong problem-solving and communication skills"
    ],
    salary: "$120,000 - $160,000",
    visibleToApplicants: true,
    suggestedSkills: ["React", "TypeScript", "JavaScript", "CSS", "HTML", "Redux", "Next.js", "Webpack", "Git"]
  },
  {
    id: "2",
    title: "Product Manager",
    department: "Product",
    location: "Remote",
    type: "Full-time",
    status: "active",
    postedDate: "2026-01-03",
    applicants: 5,
    description: "Lead product strategy and development for our core platform. Work closely with engineering, design, and business teams to define product vision and roadmap.\n\nYou'll be responsible for understanding customer needs, defining product requirements, and working with cross-functional teams to deliver innovative solutions that drive business growth.\n\nKey Responsibilities:\n• Define and communicate product vision and strategy\n• Gather and prioritize product requirements\n• Work closely with engineering and design teams\n• Analyze market trends and competitive landscape\n• Define and track key product metrics\n• Conduct user research and testing",
    requirements: [
      "3+ years of product management experience",
      "Technical background with understanding of software development",
      "Strong analytical and data-driven decision making skills",
      "Excellent communication and stakeholder management",
      "Experience with agile development methodologies",
      "Proven track record of shipping successful products"
    ],
    salary: "$110,000 - $145,000",
    visibleToApplicants: true,
    suggestedSkills: ["Product Strategy", "Agile", "Data Analysis", "User Research", "Roadmapping", "Stakeholder Management"]
  },
  {
    id: "3",
    title: "UX Designer",
    department: "Design",
    location: "New York, NY, USA",
    type: "Full-time",
    status: "active",
    postedDate: "2026-01-08",
    applicants: 2,
    description: "Create beautiful and intuitive user experiences for our products. You'll work closely with product managers and engineers to design interfaces that delight users and solve real problems.\n\nAs a UX Designer, you'll be involved in all aspects of the design process, from user research and wireframing to high-fidelity mockups and prototyping.\n\nWhat You'll Do:\n• Conduct user research and usability testing\n• Create wireframes, prototypes, and high-fidelity designs\n• Collaborate with product and engineering teams\n• Maintain and evolve our design system\n• Present designs and gather feedback from stakeholders",
    requirements: [
      "3+ years of UX design experience",
      "Strong portfolio demonstrating design process and thinking",
      "Proficiency in Figma or similar design tools",
      "Experience with user research methodologies",
      "Understanding of accessibility standards",
      "Excellent communication and presentation skills"
    ],
    salary: "$90,000 - $120,000",
    visibleToApplicants: true,
    suggestedSkills: ["Figma", "User Research", "Wireframing", "Prototyping", "Design Systems", "Accessibility"]
  },
  {
    id: "4",
    title: "Data Analyst",
    department: "Analytics",
    location: "Chicago, IL, USA",
    type: "Full-time",
    status: "active",
    postedDate: "2026-01-07",
    applicants: 0,
    description: "Analyze data to drive business insights and decision-making. Create dashboards, reports, and data visualizations to help stakeholders understand key metrics and trends.\n\nYou'll work with large datasets to identify patterns, trends, and opportunities for improvement. Your insights will directly influence product strategy and business decisions.",
    requirements: [
      "SQL proficiency and experience with large datasets",
      "Python or R experience for data analysis",
      "Data visualization skills (Tableau, Power BI, etc.)",
      "Statistical analysis knowledge",
      "Strong business acumen",
      "Excellent communication skills to present findings"
    ],
    salary: "$75,000 - $100,000",
    visibleToApplicants: true,
    suggestedSkills: ["SQL", "Python", "Tableau", "Excel", "Statistics", "Data Visualization"]
  },
  {
    id: "5",
    title: "Marketing Specialist",
    department: "Marketing",
    location: "London, UK",
    type: "Contract",
    status: "active",
    postedDate: "2026-01-02",
    applicants: 1,
    description: "Drive marketing campaigns and brand awareness. Develop and execute marketing strategies across multiple channels to grow our customer base and increase engagement.\n\nYou'll be responsible for planning and executing digital marketing campaigns, creating content, and analyzing performance metrics.",
    requirements: [
      "2+ years of digital marketing experience",
      "SEO and content marketing knowledge",
      "Social media marketing expertise",
      "Experience with Google Analytics and marketing tools",
      "Strong copywriting skills",
      "Data-driven approach to marketing"
    ],
    salary: "$60,000 - $80,000",
    visibleToApplicants: true,
    suggestedSkills: ["SEO", "Content Marketing", "Social Media", "Google Analytics", "Email Marketing", "Copywriting"],
    requiredLanguages: [
      { language: "English", proficiency: "C1" }
    ]
  }
];

const initialApplicants: Record<string, Applicant[]> = {
  "1": [
    {
      id: "a1",
      name: "Sarah Johnson",
      email: "sarah.j@email.com",
      phone: "+1 (555) 123-4567",
      status: "reviewing",
      appliedDate: "2026-01-08",
      resume: "sarah_johnson_resume.pdf",
      coverLetter: "I am excited about this opportunity because I have been following your company for years...",
      experience: "6 years",
      education: "BS Computer Science, MIT",
      skills: ["React", "TypeScript", "Node.js", "CSS", "JavaScript"],
      location: "San Francisco, CA",
      linkedin: "linkedin.com/in/sarahjohnson",
      portfolio: "sarahjohnson.dev",
      currentCompany: "Tech Corp",
      expectedSalary: "$140,000",
      noticePeriod: "2 weeks",
      languages: [
        { language: "English", proficiency: "C2" },
        { language: "Spanish", proficiency: "B2" }
      ]
    },
    {
      id: "a2",
      name: "Michael Chen",
      email: "mchen@email.com",
      phone: "+1 (555) 234-5678",
      status: "new",
      appliedDate: "2026-01-09",
      resume: "michael_chen_resume.pdf",
      coverLetter: "With over 7 years of frontend development experience...",
      experience: "7 years",
      education: "MS Software Engineering, Stanford",
      skills: ["React", "Vue", "Angular", "TypeScript", "Redux"],
      location: "Oakland, CA",
      linkedin: "linkedin.com/in/michaelchen",
      currentCompany: "StartupXYZ",
      languages: [
        { language: "English", proficiency: "C1" },
        { language: "Mandarin", proficiency: "C2" }
      ]
    },
    {
      id: "a3",
      name: "Emily Davis",
      email: "emily.davis@email.com",
      phone: "+1 (555) 345-6789",
      status: "interview",
      appliedDate: "2026-01-06",
      resume: "emily_davis_resume.pdf",
      coverLetter: "I'm passionate about creating accessible and performant web applications...",
      experience: "5 years",
      education: "BS Computer Science, UC Berkeley",
      skills: ["React", "TypeScript", "GraphQL", "Next.js", "Testing"],
      location: "San Francisco, CA",
      portfolio: "emilydavis.com",
      languages: [
        { language: "English", proficiency: "C2" },
        { language: "French", proficiency: "B1" }
      ]
    }
  ],
  "2": [
    {
      id: "a4",
      name: "David Wilson",
      email: "dwilson@email.com",
      phone: "+1 (555) 456-7890",
      status: "new",
      appliedDate: "2026-01-08",
      resume: "david_wilson_resume.pdf",
      coverLetter: "I have successfully launched multiple products in my career...",
      experience: "4 years",
      education: "MBA, Harvard Business School",
      skills: ["Product Strategy", "Agile", "Analytics", "User Research"],
      location: "Remote",
      linkedin: "linkedin.com/in/davidwilson"
    },
    {
      id: "a5",
      name: "Jessica Martinez",
      email: "jmartinez@email.com",
      phone: "+1 (555) 567-8901",
      status: "reviewing",
      appliedDate: "2026-01-07",
      resume: "jessica_martinez_resume.pdf",
      coverLetter: "As a product manager with a technical background...",
      experience: "5 years",
      education: "BS Computer Science, Stanford",
      skills: ["Product Management", "Data Analysis", "SQL", "Roadmapping"],
      location: "Austin, TX"
    },
    {
      id: "a6",
      name: "Robert Taylor",
      email: "rtaylor@email.com",
      phone: "+1 (555) 678-9012",
      status: "offer",
      appliedDate: "2026-01-05",
      resume: "robert_taylor_resume.pdf",
      coverLetter: "I'm excited about the opportunity to lead product strategy...",
      experience: "6 years",
      education: "BS Engineering, MIT",
      skills: ["Product Strategy", "Engineering", "Analytics", "Leadership"],
      location: "Remote",
      linkedin: "linkedin.com/in/roberttaylor"
    },
    {
      id: "a7",
      name: "Amanda Lee",
      email: "alee@email.com",
      phone: "+1 (555) 789-0123",
      status: "rejected",
      appliedDate: "2026-01-04",
      resume: "amanda_lee_resume.pdf",
      coverLetter: "I would love to bring my product management experience...",
      experience: "2 years",
      education: "BA Business, UCLA",
      skills: ["Product Management", "Marketing"],
      location: "Los Angeles, CA"
    },
    {
      id: "a8",
      name: "Christopher Brown",
      email: "cbrown@email.com",
      phone: "+1 (555) 890-1234",
      status: "interview",
      appliedDate: "2026-01-06",
      resume: "christopher_brown_resume.pdf",
      coverLetter: "With my background in both engineering and product...",
      experience: "4 years",
      education: "MS Computer Science, Carnegie Mellon",
      skills: ["Product Management", "Engineering", "Agile", "Data Analysis"],
      location: "Seattle, WA"
    }
  ],
  "3": [
    {
      id: "a9",
      name: "Rachel Green",
      email: "rgreen@email.com",
      phone: "+1 (555) 901-2345",
      status: "new",
      appliedDate: "2026-01-09",
      resume: "rachel_green_resume.pdf",
      coverLetter: "I'm passionate about creating user-centered designs...",
      experience: "4 years",
      education: "BFA Design, Parsons",
      skills: ["Figma", "User Research", "Prototyping", "Design Systems"],
      location: "New York, NY",
      portfolio: "rachelgreen.design"
    },
    {
      id: "a10",
      name: "Kevin Nguyen",
      email: "knguyen@email.com",
      phone: "+1 (555) 012-3456",
      status: "reviewing",
      appliedDate: "2026-01-08",
      resume: "kevin_nguyen_resume.pdf",
      coverLetter: "My design philosophy centers around accessibility and usability...",
      experience: "5 years",
      education: "BA Interaction Design, RISD",
      skills: ["Figma", "Sketch", "User Research", "Accessibility", "Prototyping"],
      location: "Brooklyn, NY",
      portfolio: "kevinnguyen.com"
    }
  ],
  "5": [
    {
      id: "a11",
      name: "Sophie Anderson",
      email: "sanderson@email.com",
      phone: "+44 20 1234 5678",
      status: "new",
      appliedDate: "2026-01-08",
      resume: "sophie_anderson_resume.pdf",
      coverLetter: "I have successfully led marketing campaigns that increased engagement by 200%...",
      experience: "3 years",
      education: "BA Marketing, University of London",
      skills: ["SEO", "Content Marketing", "Social Media", "Analytics"],
      location: "London, UK"
    }
  ]
};

export function JobsProvider({ children }: { children: ReactNode }) {
  const [jobs, setJobs] = useState<JobPosting[]>(initialJobs);
  const [applicants, setApplicants] = useState<Record<string, Applicant[]>>(initialApplicants);
  const [isLoading, setIsLoading] = useState(true);

  // Fetch jobs and applicants from backend on mount
  useEffect(() => {
    const fetchData = async () => {
      try {
        // Fetch jobs
        const jobsRes = await fetch(`${API_BASE_URL}/api/jobs`);
        if (jobsRes.ok) {
          const jobsData = await jobsRes.json();
          if (jobsData.jobs && jobsData.jobs.length > 0) {
            setJobs(jobsData.jobs);
          }
        }

        // Fetch applicants (grouped by job)
        const applicantsRes = await fetch(`${API_BASE_URL}/api/applicants`);
        if (applicantsRes.ok) {
          const applicantsData = await applicantsRes.json();
          if (applicantsData.applicants && Object.keys(applicantsData.applicants).length > 0) {
            // For jobs with backend applicants, replace entirely (backend has correct data)
            // For jobs without backend applicants, keep mock data for demo
            setApplicants(prev => {
              const merged = { ...prev };
              for (const jobId of Object.keys(applicantsData.applicants)) {
                // Backend data replaces mock data for this job
                merged[jobId] = applicantsData.applicants[jobId];
              }
              return merged;
            });
          }
        }
      } catch (error) {
        console.error("Failed to fetch data from backend:", error);
        // Keep using mock data on error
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
        // Use the job returned from backend (has correct ID)
        setJobs(prev => [...prev, data.job]);
      } else {
        console.error("Failed to create job on backend");
        // Fallback: still add locally for demo purposes
        setJobs(prev => [...prev, job]);
      }
    } catch (error) {
      console.error("Failed to create job:", error);
      // Fallback: still add locally for demo purposes
      setJobs(prev => [...prev, job]);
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

  return (
    <JobsContext.Provider value={{
      jobs,
      applicants,
      addJob,
      updateJob,
      deleteJob,
      addApplication,
      updateApplicantStatus,
      updateApplicant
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