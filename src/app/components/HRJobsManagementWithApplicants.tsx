import { useState } from "react";
import { useJobs } from "../context/JobsContext";
import { 
  Eye, 
  EyeOff, 
  Pencil, 
  Trash2, 
  Plus, 
  Search, 
  Filter,
  Users,
  Calendar,
  MapPin,
  Briefcase,
  Mail,
  Phone,
  FileText,
  Download,
  ExternalLink,
  ArrowLeft,
  GraduationCap,
  Building,
  X,
  Sparkles,
  Send,
  Clock,
  XCircle,
  MoreVertical,
  StickyNote,
  ArrowUpDown,
  ArrowUp,
  ArrowDown,
  ChevronDown,
  ChevronUp,
  RefreshCw
} from "lucide-react";
import { Button } from "./ui/button";
import { Input } from "./ui/input";
import { Badge } from "./ui/badge";
import {
  Table,
  TableBody,
  TableCell,
  TableHead,
  TableHeader,
  TableRow,
} from "./ui/table";
import {
  Dialog,
  DialogContent,
  DialogDescription,
  DialogFooter,
  DialogHeader,
  DialogTitle,
} from "./ui/dialog";
import {
  AlertDialog,
  AlertDialogAction,
  AlertDialogCancel,
  AlertDialogContent,
  AlertDialogDescription,
  AlertDialogFooter,
  AlertDialogHeader,
  AlertDialogTitle,
} from "./ui/alert-dialog";
import {
  Select,
  SelectContent,
  SelectItem,
  SelectTrigger,
  SelectValue,
} from "./ui/select";
import {
  DropdownMenu,
  DropdownMenuContent,
  DropdownMenuItem,
  DropdownMenuLabel,
  DropdownMenuSeparator,
  DropdownMenuTrigger,
} from "./ui/dropdown-menu";
import { Label } from "./ui/label";
import { Textarea } from "./ui/textarea";
import { Switch } from "./ui/switch";
import { Separator } from "./ui/separator";
import { Collapsible, CollapsibleContent, CollapsibleTrigger } from "./ui/collapsible";
import { toast } from "sonner";
import { MultiSelectSkills } from "./MultiSelectSkills";
import type { Language, LanguageProficiency } from "../context/JobsContext";
import { getLanguageLabel } from "../lib/languages";

// API base URL for file downloads
const API_BASE_URL = import.meta.env.VITE_API_BASE_URL || 'http://localhost:8001';

// Helper to get resume download URL
const getResumeUrl = (resume: string): string => {
  if (!resume || resume === '#') return '';
  // If it's already a full URL, return as-is
  if (resume.startsWith('http')) return resume;
  // Otherwise, construct URL from backend
  return `${API_BASE_URL}/uploads/${resume}`;
};

interface Applicant {
  id: string;
  name: string;
  email: string;
  phone: string;
  appliedDate: string;
  status: "new" | "reviewing" | "interview" | "offer" | "rejected" | "hired";
  resume: string; // filename stored in uploads folder
  coverLetter: string;
  experience: string;
  education: string;
  skills: string[];
  linkedin: string;
  portfolio: string;
  currentCompany: string;
  expectedSalary: string;
  noticePeriod: string;
  location: string;
  aiScore?: AIScore; // AI-generated score - can be number (legacy) or rich object
  notes?: string; // HR notes about the applicant
  languages?: Language[];
  aiReasoning?: string; // AI-generated reasoning for the candidate match
  cvEvidenceSnippets?: string[]; // Extracted evidence snippets from CV
  resumeTextExcerpt?: string; // Full extracted CV text (truncated)
}

// AI Score types - supports both legacy number and new rich object format
type Bucket = "PASS" | "REVIEW" | "REJECT";

type AIScoreObject = {
  bucket: Bucket;
  overall_score: number;
  confidence: number;
  reasons: Array<{ claim: string; evidence: string[] | string }>;
  missing_info: string[];
  red_flags?: string[];
  improvement_areas?: string[];
};

type AIScore = number | AIScoreObject;

// Helper functions to safely access AI score data regardless of format
function getOverallScore(aiScore?: AIScore): number {
  if (aiScore === undefined || aiScore === null) return 0;
  if (typeof aiScore === "number") return aiScore;
  return aiScore?.overall_score ?? 0;
}

function getBucket(aiScore?: AIScore): Bucket {
  if (aiScore === undefined || aiScore === null) return "REVIEW";
  if (typeof aiScore === "number") {
    return aiScore >= 70 ? "PASS" : aiScore >= 40 ? "REVIEW" : "REJECT";
  }
  return aiScore?.bucket ?? "REVIEW";
}

interface JobPosting {
  id: string;
  title: string;
  department: string;
  location: string;
  type: string;
  status: "active" | "hidden" | "closed";
  postedDate: string;
  applicants: number;
  description: string;
  requirements: string[];
  salary: string;
  visibleToApplicants: boolean;
  suggestedSkills?: string[]; // AI-generated skills based on job description
  requiredLanguages?: Language[];
}

// Helper function to format salary with commas (e.g., 60000 -> 60,000)
const formatSalaryInput = (value: string): string => {
  // Remove all non-digit characters except dash and space (for ranges)
  const cleaned = value.replace(/[^\d\s-]/g, '');
  // Split by dash to handle ranges like "60000 - 80000"
  const parts = cleaned.split(/\s*-\s*/);
  const formatted = parts.map(part => {
    const digits = part.replace(/\D/g, '');
    if (!digits) return '';
    return Number(digits).toLocaleString('en-US');
  }).join(' - ');
  return formatted;
};

// Mock function to generate AI skills based on job description and requirements
const generateAISkills = (title: string, description: string, requirements: string[]): string[] => {
  const skillsMap: Record<string, string[]> = {
    frontend: ["React", "TypeScript", "JavaScript", "HTML", "CSS", "Next.js", "Tailwind CSS", "Vue.js", "Angular", "Webpack"],
    product: ["Product Strategy", "Agile", "Scrum", "User Research", "Roadmapping", "Stakeholder Management", "Data Analysis", "A/B Testing"],
    design: ["Figma", "Sketch", "Adobe XD", "Prototyping", "User Research", "Design Systems", "Usability Testing", "Wireframing"],
    data: ["Python", "SQL", "R", "Tableau", "Power BI", "Excel", "Data Visualization", "Statistics", "Machine Learning"],
    marketing: ["SEO", "SEM", "Google Analytics", "Content Marketing", "Social Media", "Email Marketing", "Copywriting", "Marketing Automation"],
    devops: ["AWS", "GCP", "Azure", "Docker", "Kubernetes", "CI/CD", "Terraform", "Jenkins", "Monitoring"]
  };

  const lowerTitle = title.toLowerCase();
  const lowerDesc = description.toLowerCase();
  
  let relevantSkills: string[] = [];
  
  if (lowerTitle.includes("frontend") || lowerTitle.includes("react")) {
    relevantSkills = skillsMap.frontend;
  } else if (lowerTitle.includes("product")) {
    relevantSkills = skillsMap.product;
  } else if (lowerTitle.includes("design") || lowerTitle.includes("ux")) {
    relevantSkills = skillsMap.design;
  } else if (lowerTitle.includes("data") || lowerTitle.includes("analyst")) {
    relevantSkills = skillsMap.data;
  } else if (lowerTitle.includes("marketing")) {
    relevantSkills = skillsMap.marketing;
  } else if (lowerTitle.includes("devops")) {
    relevantSkills = skillsMap.devops;
  }

  // Add skills from requirements
  requirements.forEach(req => {
    const reqLower = req.toLowerCase();
    Object.values(skillsMap).flat().forEach(skill => {
      if (reqLower.includes(skill.toLowerCase()) && !relevantSkills.includes(skill)) {
        relevantSkills.push(skill);
      }
    });
  });

  return relevantSkills.slice(0, 12); // Return top 12 skills
};

const applicantsData: Record<string, Applicant[]> = {
  "1": [ // Senior Frontend Developer
    {
      id: "a1",
      name: "Sarah Chen",
      email: "sarah.chen@email.com",
      phone: "+1 (555) 123-4567",
      appliedDate: "2026-01-08",
      status: "interview",
      resume: "sarah_chen_resume.pdf",
      coverLetter: "I am excited to apply for the Senior Frontend Developer position. With over 6 years of experience in React and TypeScript, I've led multiple projects that improved user experience and performance. My passion for clean code and modern web technologies aligns perfectly with your team's goals.",
      experience: "6 years",
      education: "BS Computer Science, Stanford University",
      skills: ["React", "TypeScript", "Next.js", "Tailwind CSS", "GraphQL", "Jest"],
      linkedin: "linkedin.com/in/sarahchen",
      portfolio: "sarahchen.dev",
      currentCompany: "Tech Innovations Inc.",
      expectedSalary: "145,000",
      noticePeriod: "2 weeks",
      location: "San Francisco, CA",
      aiScore: 92,
      notes: "Strong technical background. Interview scheduled for Jan 15th. Very impressed with portfolio projects.",
      aiReasoning: "Sarah demonstrates exceptional alignment with the Senior Frontend Developer role. Her 6 years of experience with React and TypeScript directly matches our core requirements. The portfolio showcases advanced proficiency in Next.js and modern web development practices. Strong academic background from Stanford and current role at a tech-focused company indicate cultural fit and ability to work in fast-paced environments."
    },
    {
      id: "a2",
      name: "Michael Rodriguez",
      email: "m.rodriguez@email.com",
      phone: "+1 (555) 234-5678",
      appliedDate: "2026-01-07",
      status: "reviewing",
      resume: "sarah_chen_resume.pdf",
      coverLetter: "As a frontend developer with a strong focus on performance optimization and accessibility, I believe I would be a great fit for this role. I've consistently delivered high-quality applications that users love.",
      experience: "5 years",
      education: "MS Software Engineering, MIT",
      skills: ["React", "Vue.js", "TypeScript", "CSS", "WebGL", "Node.js"],
      linkedin: "linkedin.com/in/mrodriguez",
      portfolio: "michaelr.io",
      currentCompany: "Digital Solutions",
      expectedSalary: "140,000",
      noticePeriod: "1 month",
      location: "Remote",
      aiScore: 88,
      aiReasoning: "Michael brings solid frontend development experience with a focus on performance optimization and accessibility. His MS in Software Engineering from MIT demonstrates strong theoretical foundations. Experience with both React and Vue.js shows adaptability. However, the 1-month notice period is longer than ideal."
    },
    {
      id: "a3",
      name: "Emily Watson",
      email: "emily.w@email.com",
      phone: "+1 (555) 345-6789",
      appliedDate: "2026-01-06",
      status: "new",
      resume: "sarah_chen_resume.pdf",
      coverLetter: "I'm passionate about creating beautiful, accessible user interfaces. My experience with modern frontend frameworks and design systems would allow me to contribute immediately to your team.",
      experience: "7 years",
      education: "BA Computer Science, UC Berkeley",
      skills: ["React", "TypeScript", "Redux", "Styled Components", "Figma", "Storybook"],
      linkedin: "linkedin.com/in/emilywatson",
      portfolio: "emilywatson.com",
      currentCompany: "Creative Tech",
      expectedSalary: "150,000",
      noticePeriod: "3 weeks",
      location: "San Francisco, CA",
      aiScore: 95,
      aiReasoning: "Emily is an outstanding candidate with 7 years of comprehensive frontend experience. Her expertise in React, TypeScript, and design systems (Figma, Storybook) is particularly valuable for our needs. Local to San Francisco eliminates relocation concerns. Strong salary expectations are justified by experience level and local market rates."
    }
  ],
  "2": [ // Product Manager
    {
      id: "a4",
      name: "David Kim",
      email: "david.kim@email.com",
      phone: "+1 (555) 456-7890",
      appliedDate: "2026-01-07",
      status: "interview",
      resume: "sarah_chen_resume.pdf",
      coverLetter: "With 4 years of product management experience at leading tech companies, I've successfully launched products that have impacted millions of users. I'm excited about the opportunity to drive product strategy at your company.",
      experience: "4 years",
      education: "MBA, Harvard Business School",
      skills: ["Product Strategy", "Agile", "Data Analysis", "User Research", "Roadmapping", "Stakeholder Management"],
      linkedin: "linkedin.com/in/davidkim",
      portfolio: "davidkim.pm",
      currentCompany: "Global Tech Corp",
      expectedSalary: "135,000",
      noticePeriod: "1 month",
      location: "Remote",
      aiScore: 85
    },
    {
      id: "a5",
      name: "Jessica Martinez",
      email: "j.martinez@email.com",
      phone: "+1 (555) 567-8901",
      appliedDate: "2026-01-05",
      status: "offer",
      resume: "sarah_chen_resume.pdf",
      coverLetter: "I bring a unique combination of technical background and product thinking. Having worked as an engineer before transitioning to product management, I can effectively bridge the gap between technical teams and business stakeholders.",
      experience: "5 years",
      education: "BS Computer Engineering, Georgia Tech",
      skills: ["Product Development", "Technical Strategy", "SQL", "A/B Testing", "Customer Development"],
      linkedin: "linkedin.com/in/jessicamartinez",
      portfolio: "",
      currentCompany: "Innovation Labs",
      expectedSalary: "140,000",
      noticePeriod: "2 weeks",
      location: "Remote",
      aiScore: 90
    }
  ],
  "3": [ // UX Designer
    {
      id: "a6",
      name: "Alex Thompson",
      email: "alex.t@email.com",
      phone: "+1 (555) 678-9012",
      appliedDate: "2026-01-04",
      status: "reviewing",
      resume: "sarah_chen_resume.pdf",
      coverLetter: "I'm a UX designer with a passion for creating intuitive, user-centered experiences. My background in psychology helps me understand user behavior and design solutions that truly meet their needs.",
      experience: "5 years",
      education: "MFA Interaction Design, Parsons",
      skills: ["Figma", "User Research", "Prototyping", "Design Systems", "Usability Testing", "Adobe Creative Suite"],
      linkedin: "linkedin.com/in/alexthompson",
      portfolio: "alexthompson.design",
      currentCompany: "Design Studio",
      expectedSalary: "110,000",
      noticePeriod: "2 weeks",
      location: "New York, NY",
      aiScore: 87
    },
    {
      id: "a7",
      name: "Hashim Al-Farsi",
      email: "hashim.alfarsi@email.com",
      phone: "+1 (555) 789-1234",
      appliedDate: "2026-01-09",
      status: "new",
      resume: "sarah_chen_resume.pdf",
      coverLetter: "With extensive experience in user-centered design and a strong portfolio of successful projects, I'm excited about the opportunity to contribute to your design team. My approach combines data-driven insights with creative problem-solving.",
      experience: "6 years",
      education: "MA Human-Computer Interaction, Carnegie Mellon",
      skills: ["Figma", "Sketch", "User Research", "Design Systems", "Prototyping", "Wireframing"],
      linkedin: "linkedin.com/in/hashimalfarsi",
      portfolio: "https://hashimdesigns.com",
      currentCompany: "Innovation Studio",
      expectedSalary: "115,000",
      noticePeriod: "3 weeks",
      location: "New York, NY",
      aiScore: 93
    }
  ],
  "4": [], // Data Analyst
  "5": [], // Marketing Specialist
  "6": [] // DevOps Engineer
};

const initialJobs: JobPosting[] = [
  {
    id: "1",
    title: "Senior Frontend Developer",
    department: "Engineering",
    location: "San Francisco, CA",
    type: "Full-time",
    status: "active",
    postedDate: "2026-01-05",
    applicants: 3,
    description: "We're looking for an experienced Frontend Developer to join our engineering team.",
    requirements: ["5+ years React experience", "TypeScript proficiency", "Strong CSS skills"],
    salary: "120,000 - 160,000",
    visibleToApplicants: true,
    suggestedSkills: generateAISkills("Senior Frontend Developer", "We're looking for an experienced Frontend Developer to join our engineering team.", ["5+ years React experience", "TypeScript proficiency", "Strong CSS skills"])
  },
  {
    id: "2",
    title: "Product Manager",
    department: "Product",
    location: "Remote",
    type: "Full-time",
    status: "active",
    postedDate: "2026-01-03",
    applicants: 2,
    description: "Lead product strategy and development for our core platform.",
    requirements: ["3+ years PM experience", "Technical background", "Strong communication skills"],
    salary: "110,000 - 145,000",
    visibleToApplicants: true,
    suggestedSkills: generateAISkills("Product Manager", "Lead product strategy and development for our core platform.", ["3+ years PM experience", "Technical background", "Strong communication skills"])
  },
  {
    id: "3",
    title: "UX Designer",
    department: "Design",
    location: "New York, NY",
    type: "Full-time",
    status: "hidden",
    postedDate: "2025-12-28",
    applicants: 1,
    description: "Create exceptional user experiences for our products.",
    requirements: ["Portfolio required", "Figma expertise", "User research experience"],
    salary: "90,000 - 125,000",
    visibleToApplicants: false,
    suggestedSkills: generateAISkills("UX Designer", "Create exceptional user experiences for our products.", ["Portfolio required", "Figma expertise", "User research experience"])
  },
  {
    id: "4",
    title: "Data Analyst",
    department: "Analytics",
    location: "Chicago, IL",
    type: "Full-time",
    status: "active",
    postedDate: "2026-01-07",
    applicants: 0,
    description: "Analyze data to drive business insights and decision-making.",
    requirements: ["SQL proficiency", "Python/R experience", "Data visualization skills"],
    salary: "75,000 - 100,000",
    visibleToApplicants: true,
    suggestedSkills: generateAISkills("Data Analyst", "Analyze data to drive business insights and decision-making.", ["SQL proficiency", "Python/R experience", "Data visualization skills"])
  },
  {
    id: "5",
    title: "Marketing Specialist",
    department: "Marketing",
    location: "Remote",
    type: "Contract",
    status: "active",
    postedDate: "2026-01-02",
    applicants: 0,
    description: "Drive marketing campaigns and brand awareness.",
    requirements: ["Digital marketing experience", "SEO knowledge", "Content creation skills"],
    salary: "60,000 - 80,000",
    visibleToApplicants: true,
    suggestedSkills: generateAISkills("Marketing Specialist", "Drive marketing campaigns and brand awareness.", ["Digital marketing experience", "SEO knowledge", "Content creation skills"])
  },
  {
    id: "6",
    title: "DevOps Engineer",
    department: "Engineering",
    location: "Austin, TX",
    type: "Full-time",
    status: "closed",
    postedDate: "2025-12-15",
    applicants: 0,
    description: "Manage infrastructure and deployment pipelines.",
    requirements: ["AWS/GCP experience", "Kubernetes knowledge", "CI/CD expertise"],
    salary: "115,000 - 150,000",
    visibleToApplicants: false,
    suggestedSkills: generateAISkills("DevOps Engineer", "Manage infrastructure and deployment pipelines.", ["AWS/GCP experience", "Kubernetes knowledge", "CI/CD expertise"])
  },
];

const statusColors = {
  new: "bg-blue-100 text-blue-800",
  reviewing: "bg-yellow-100 text-yellow-800",
  interview: "bg-purple-100 text-purple-800",
  offer: "bg-green-100 text-green-800",
  rejected: "bg-red-100 text-red-800",
  hired: "bg-emerald-100 text-emerald-800"
};

export function HRJobsManagementWithApplicants() {
  const { jobs, applicants, addJob, updateJob, deleteJob: deleteJobFromContext, updateApplicantStatus: updateApplicantStatusInContext, updateApplicant, deleteApplicant: deleteApplicantFromContext } = useJobs();
  const [searchTerm, setSearchTerm] = useState("");
  const [filterDepartment, setFilterDepartment] = useState("all");
  const [filterStatus, setFilterStatus] = useState("all");
  const [editingJob, setEditingJob] = useState<JobPosting | null>(null);
  const [deletingJobId, setDeletingJobId] = useState<string | null>(null);
  const [isEditDialogOpen, setIsEditDialogOpen] = useState(false);
  const [isDeleteDialogOpen, setIsDeleteDialogOpen] = useState(false);
  const [isNewJobDialogOpen, setIsNewJobDialogOpen] = useState(false);
  const [newJob, setNewJob] = useState<Partial<JobPosting>>({
    title: "",
    department: "",
    location: "",
    type: "Full-time",
    status: "active",
    description: "",
    requirements: [],
    salary: "",
    visibleToApplicants: true,
  });
  
  // Applicant view states
  const [selectedJob, setSelectedJob] = useState<JobPosting | null>(null);
  const [selectedApplicant, setSelectedApplicant] = useState<Applicant | null>(null);
  const [applicantSearchTerm, setApplicantSearchTerm] = useState("");
  const [applicantStatusFilter, setApplicantStatusFilter] = useState("all");
  const [selectedSkillsFilter, setSelectedSkillsFilter] = useState<string[]>([]);
  
  // Sorting states
  const [sortBy, setSortBy] = useState<"aiScore" | "experience" | "location" | "date" | null>(null);
  const [sortOrder, setSortOrder] = useState<"asc" | "desc">("desc");
  const [locationSortInput, setLocationSortInput] = useState("");
  const [locationSuggestions, setLocationSuggestions] = useState<string[]>([]);
  
  // CV viewing and notes states
  const [isViewCVDialogOpen, setIsViewCVDialogOpen] = useState(false);
  const [isNotesDialogOpen, setIsNotesDialogOpen] = useState(false);
  const [currentNotes, setCurrentNotes] = useState("");
  const [deletingApplicantId, setDeletingApplicantId] = useState<string | null>(null);
  const [isDeleteApplicantDialogOpen, setIsDeleteApplicantDialogOpen] = useState(false);
  const [isRescoring, setIsRescoring] = useState(false);

  // Get unique departments for filter
  const departments = Array.from(new Set(jobs.map(job => job.department)));

  // Filter jobs
  const filteredJobs = jobs.filter(job => {
    const matchesSearch = 
      job.title.toLowerCase().includes(searchTerm.toLowerCase()) ||
      job.department.toLowerCase().includes(searchTerm.toLowerCase()) ||
      job.location.toLowerCase().includes(searchTerm.toLowerCase());
    
    const matchesDepartment = filterDepartment === "all" || job.department === filterDepartment;
    const matchesStatus = filterStatus === "all" || job.status === filterStatus;

    return matchesSearch && matchesDepartment && matchesStatus;
  });

  // Get applicants for selected job
  const getApplicantsForJob = (jobId: string): Applicant[] => {
    return applicants[jobId] || [];
  };

  // Parse experience years from string (e.g., "6 years" -> 6)
  const parseExperienceYears = (experience: string): number => {
    const match = experience.match(/(\d+)/);
    return match ? parseInt(match[1], 10) : 0;
  };

  // Handle location input for autocomplete
  const handleLocationInputChange = (value: string) => {
    setLocationSortInput(value);
    
    if (value.length > 0 && selectedJob) {
      // Get unique locations from applicants
      const allLocations = getApplicantsForJob(selectedJob.id).map(a => a.location);
      const uniqueLocations = Array.from(new Set(allLocations));
      
      // Filter locations that match the input
      const suggestions = uniqueLocations.filter(loc => 
        loc.toLowerCase().includes(value.toLowerCase())
      ).slice(0, 5);
      
      setLocationSuggestions(suggestions);
    } else {
      setLocationSuggestions([]);
    }
  };

  // Handle sort toggle
  const handleSortToggle = (field: "aiScore" | "experience" | "date") => {
    if (sortBy === field) {
      // Toggle order
      setSortOrder(sortOrder === "asc" ? "desc" : "asc");
    } else {
      // New sort field
      setSortBy(field);
      setSortOrder(field === "date" ? "desc" : "asc"); // Default to desc for date (latest first)
    }
  };

  // Handle location sort
  const handleLocationSort = (location: string) => {
    setLocationSortInput(location);
    setSortBy("location");
    setLocationSuggestions([]);
  };

  // Filter and sort applicants
  const filteredApplicants = selectedJob 
    ? (() => {
        // First, filter
        let result = getApplicantsForJob(selectedJob.id).filter(applicant => {
          const matchesSearch = 
            applicant.name.toLowerCase().includes(applicantSearchTerm.toLowerCase()) ||
            applicant.email.toLowerCase().includes(applicantSearchTerm.toLowerCase());
          
          const matchesStatus = applicantStatusFilter === "all" || applicant.status === applicantStatusFilter;
          
          // Skills filter: ALL selected skills must match (AND logic)
          const matchesSkills = selectedSkillsFilter.length === 0 || 
            selectedSkillsFilter.every(skill => 
              applicant.skills.some(appSkill => 
                appSkill.toLowerCase().includes(skill.toLowerCase())
              )
            );

          return matchesSearch && matchesStatus && matchesSkills;
        });

        // Then, sort
        if (sortBy) {
          result = [...result].sort((a, b) => {
            let comparison = 0;

            switch (sortBy) {
              case "aiScore":
                // Bucket-first sorting: PASS > REVIEW > REJECT, then by score descending
                const bucketOrder = { PASS: 0, REVIEW: 1, REJECT: 2 } as const;
                const bucketA = getBucket(a.aiScore);
                const bucketB = getBucket(b.aiScore);
                if (bucketA !== bucketB) {
                  comparison = bucketOrder[bucketA] - bucketOrder[bucketB];
                } else {
                  // Within same bucket: higher score first (descending)
                  comparison = getOverallScore(b.aiScore) - getOverallScore(a.aiScore);
                }
                break;
              case "experience":
                comparison = parseExperienceYears(a.experience) - parseExperienceYears(b.experience);
                break;
              case "location":
                if (locationSortInput) {
                  // Sort by proximity to input location (exact match first, then contains)
                  const aExact = a.location.toLowerCase() === locationSortInput.toLowerCase() ? 2 : 0;
                  const bExact = b.location.toLowerCase() === locationSortInput.toLowerCase() ? 2 : 0;
                  const aContains = a.location.toLowerCase().includes(locationSortInput.toLowerCase()) ? 1 : 0;
                  const bContains = b.location.toLowerCase().includes(locationSortInput.toLowerCase()) ? 1 : 0;
                  comparison = (bExact + bContains) - (aExact + aContains);
                } else {
                  comparison = a.location.localeCompare(b.location);
                }
                break;
              case "date":
                comparison = new Date(a.appliedDate).getTime() - new Date(b.appliedDate).getTime();
                break;
            }

            return sortOrder === "asc" ? comparison : -comparison;
          });
        }

        return result;
      })()
    : [];

  // Match all skills handler
  const handleMatchAll = () => {
    if (selectedJob?.suggestedSkills) {
      setSelectedSkillsFilter(selectedJob.suggestedSkills);
    }
  };

  // Remove all skills handler
  const handleRemoveAll = () => {
    setSelectedSkillsFilter([]);
  };

  // View CV handler
  const handleViewCV = (applicant: Applicant) => {
    setSelectedApplicant(applicant);
    setIsViewCVDialogOpen(true);
  };

  // Handle notes
  const handleOpenNotes = (applicant: Applicant) => {
    setSelectedApplicant(applicant);
    setCurrentNotes(applicant.notes || "");
    setIsNotesDialogOpen(true);
  };

  const handleSaveNotes = () => {
    if (selectedApplicant && selectedJob) {
      // Update notes in the applicant data
      const updatedApplicant = { ...selectedApplicant, notes: currentNotes };
      setSelectedApplicant(updatedApplicant);
      
      // Update in mock data (in a real app, this would update the backend)
      const jobApplicants = applicantsData[selectedJob.id];
      if (jobApplicants) {
        const applicantIndex = jobApplicants.findIndex(a => a.id === selectedApplicant.id);
        if (applicantIndex !== -1) {
          jobApplicants[applicantIndex] = updatedApplicant;
        }
      }
      
      toast.success("Notes saved successfully");
      setIsNotesDialogOpen(false);
    }
  };

  const handleDeleteNotes = () => {
    if (selectedApplicant && selectedJob) {
      // Clear notes
      const updatedApplicant = { ...selectedApplicant, notes: "" };
      setSelectedApplicant(updatedApplicant);
      setCurrentNotes("");
      
      // Update in mock data (in a real app, this would update the backend)
      const jobApplicants = applicantsData[selectedJob.id];
      if (jobApplicants) {
        const applicantIndex = jobApplicants.findIndex(a => a.id === selectedApplicant.id);
        if (applicantIndex !== -1) {
          jobApplicants[applicantIndex] = updatedApplicant;
        }
      }
      
      toast.success("Notes deleted successfully");
      setIsNotesDialogOpen(false);
    }
  };

  const handleDownloadCV = () => {
    if (selectedApplicant && selectedApplicant.resume) {
      const url = getResumeUrl(selectedApplicant.resume);
      if (url) {
        // Create a temporary link and trigger download
        const link = document.createElement('a');
        link.href = url;
        link.download = selectedApplicant.resume;
        link.target = '_blank';
        document.body.appendChild(link);
        link.click();
        document.body.removeChild(link);
        toast.success(`Downloading CV for ${selectedApplicant.name}`);
      } else {
        toast.error('Resume file not available');
      }
    }
  };

  // Delete applicant handler
  const handleDeleteApplicant = async () => {
    if (selectedJob && deletingApplicantId) {
      try {
        const { api } = await import("../services/api");
        await api.deleteApplicant(selectedJob.id, deletingApplicantId);
        
        // Update context to remove applicant and decrement count
        deleteApplicantFromContext(selectedJob.id, deletingApplicantId);
        
        toast.success("Applicant deleted successfully");
        setIsDeleteApplicantDialogOpen(false);
        setDeletingApplicantId(null);
      } catch (error) {
        console.error("Failed to delete applicant:", error);
        toast.error("Failed to delete applicant");
        setIsDeleteApplicantDialogOpen(false);
        setDeletingApplicantId(null);
      }
    }
  };
  
  // Open delete applicant dialog
  const openDeleteApplicantDialog = (applicantId: string) => {
    setDeletingApplicantId(applicantId);
    setIsDeleteApplicantDialogOpen(true);
  };

  // Email templates
  const sendInterviewEmail = (applicant: Applicant) => {
    const subject = `Interview Invitation - ${selectedJob?.title}`;
    const body = `Dear ${applicant.name},

We were impressed with your application for the ${selectedJob?.title} position at our company. We would like to invite you for an interview to discuss this opportunity further.

Please let us know your availability for the upcoming week, and we will schedule a convenient time.

We look forward to speaking with you.

Best regards,
HR Team`;
    
    window.location.href = `mailto:${applicant.email}?subject=${encodeURIComponent(subject)}&body=${encodeURIComponent(body)}`;
  };

  const sendUnderReviewEmail = (applicant: Applicant) => {
    const subject = `Application Update - ${selectedJob?.title}`;
    const body = `Dear ${applicant.name},

Thank you for your application for the ${selectedJob?.title} position. We wanted to update you that your application is currently under review.

We have received a large number of applications and are carefully evaluating each candidate. We will get back to you within the next few weeks with an update on your application status.

We appreciate your patience and interest in joining our team.

Best regards,
HR Team`;
    
    window.location.href = `mailto:${applicant.email}?subject=${encodeURIComponent(subject)}&body=${encodeURIComponent(body)}`;
  };

  const sendRejectionEmail = (applicant: Applicant) => {
    const subject = `Application Status - ${selectedJob?.title}`;
    const body = `Dear ${applicant.name},

Thank you for taking the time to apply for the ${selectedJob?.title} position and for your interest in our company.

After careful consideration, we have decided to move forward with other candidates whose qualifications more closely match our current needs. This was a difficult decision as we received many strong applications.

We encourage you to apply for future opportunities that match your skills and experience. We will keep your resume on file for consideration.

We wish you the best in your job search and future endeavors.

Best regards,
HR Team`;
    
    window.location.href = `mailto:${applicant.email}?subject=${encodeURIComponent(subject)}&body=${encodeURIComponent(body)}`;
  };

  // Toggle visibility
  const toggleVisibility = (jobId: string) => {
    const job = jobs.find(j => j.id === jobId);
    if (job) {
      const newVisibility = !job.visibleToApplicants;
      updateJob(jobId, {
        visibleToApplicants: newVisibility,
        status: newVisibility ? "active" : "hidden"
      });
      toast.success(
        newVisibility 
          ? `${job.title} is now visible to applicants` 
          : `${job.title} is now hidden from applicants`
      );
    }
  };

  // Delete job
  const deleteJob = async () => {
    if (deletingJobId) {
      const job = jobs.find(j => j.id === deletingJobId);
      await deleteJobFromContext(deletingJobId);
      toast.success(`${job?.title} has been deleted`);
      setIsDeleteDialogOpen(false);
      setDeletingJobId(null);
    }
  };

  // Save edited job
  const saveEditedJob = async () => {
    if (editingJob) {
      await updateJob(editingJob.id, editingJob);
      toast.success(`${editingJob.title} has been updated`);
      setIsEditDialogOpen(false);
      setEditingJob(null);
    }
  };

  // Create new job
  const createNewJob = async () => {
    if (!newJob.title || !newJob.department || !newJob.location) {
      toast.error("Please fill in all required fields");
      return;
    }

    const jobToCreate: JobPosting = {
      id: String(Date.now()), // Temporary ID, backend will assign real one
      title: newJob.title,
      department: newJob.department,
      location: newJob.location,
      type: newJob.type || "Full-time",
      status: newJob.status || "active",
      postedDate: new Date().toISOString().split('T')[0],
      applicants: 0,
      description: newJob.description || "",
      requirements: newJob.requirements || [],
      salary: newJob.salary || "",
      visibleToApplicants: newJob.visibleToApplicants ?? true,
      suggestedSkills: generateAISkills(
        newJob.title, 
        newJob.description || "", 
        newJob.requirements || []
      )
    };

    await addJob(jobToCreate);
    toast.success(`${jobToCreate.title} has been created`);
    setIsNewJobDialogOpen(false);
    setNewJob({
      title: "",
      department: "",
      location: "",
      type: "Full-time",
      status: "active",
      description: "",
      requirements: [],
      salary: "",
      visibleToApplicants: true,
    });
  };

  // Open edit dialog
  const openEditDialog = (job: JobPosting) => {
    setEditingJob({ ...job });
    setIsEditDialogOpen(true);
  };

  // Open delete dialog
  const openDeleteDialog = (jobId: string) => {
    setDeletingJobId(jobId);
    setIsDeleteDialogOpen(true);
  };

  // View applicants for a job
  const viewApplicants = (job: JobPosting) => {
    setSelectedJob(job);
    setSelectedApplicant(null);
    setApplicantSearchTerm("");
    setApplicantStatusFilter("all");
    setSelectedSkillsFilter([]);
  };

  // Back to jobs list
  const backToJobsList = () => {
    setSelectedJob(null);
    setSelectedApplicant(null);
  };

  // Back to applicants list
  const backToApplicantsList = () => {
    setSelectedApplicant(null);
  };

  // Update applicant status
  const updateApplicantStatus = (applicantId: string, newStatus: Applicant["status"]) => {
    if (selectedJob) {
      updateApplicantStatusInContext(selectedJob.id, applicantId, newStatus);
      if (selectedApplicant && selectedApplicant.id === applicantId) {
        setSelectedApplicant({ ...selectedApplicant, status: newStatus });
      }
      toast.success("Applicant status updated");
    }
  };

  // Render applicant detail view
  if (selectedApplicant) {
    return (
      <div className="min-h-screen bg-gray-50 p-8">
        <div className="max-w-5xl mx-auto">
          <Button 
            variant="ghost" 
            onClick={backToApplicantsList}
            className="mb-6"
          >
            <ArrowLeft size={20} className="mr-2" />
            Back to Applicants
          </Button>

          <div className="bg-white rounded-lg border border-gray-200 p-8">
            {/* Header */}
            <div className="flex items-start justify-between mb-6">
              <div>
                <h1 className="text-3xl mb-2">{selectedApplicant.name}</h1>
                <p className="text-gray-600">Applied for: {selectedJob?.title}</p>
                {/* AI Score Summary */}
                {selectedApplicant.aiScore !== undefined && (
                  <div className="flex items-center gap-3 mt-2">
                    <Badge 
                      variant="outline" 
                      className={
                        getBucket(selectedApplicant.aiScore) === "PASS" ? "bg-green-100 text-green-800 border-green-400 font-semibold" :
                        getBucket(selectedApplicant.aiScore) === "REVIEW" ? "bg-yellow-100 text-yellow-800 border-yellow-400 font-semibold" :
                        "bg-red-100 text-red-800 border-red-400 font-semibold"
                      }
                    >
                      AI: {getBucket(selectedApplicant.aiScore)}
                    </Badge>
                    <span className="text-sm text-gray-600">
                      Score: <span className="font-semibold">{getOverallScore(selectedApplicant.aiScore)}</span>/100
                      {typeof selectedApplicant.aiScore === "object" && selectedApplicant.aiScore?.confidence !== undefined && (
                        <span className="ml-2 text-gray-400">
                          (Confidence: {(selectedApplicant.aiScore.confidence * 100).toFixed(0)}%)
                        </span>
                      )}
                    </span>
                  </div>
                )}
                <div className="flex items-center gap-4 mt-3">
                  <div className="flex items-center gap-2 text-gray-600">
                    <Mail size={16} />
                    <a href={`mailto:${selectedApplicant.email}`} className="hover:text-blue-600">
                      {selectedApplicant.email}
                    </a>
                  </div>
                  <div className="flex items-center gap-2 text-gray-600">
                    <Phone size={16} />
                    <span>{selectedApplicant.phone}</span>
                  </div>
                </div>
              </div>
              <div className="flex flex-col items-end gap-3">
                <Badge className={statusColors[selectedApplicant.status]}>
                  {selectedApplicant.status}
                </Badge>
                <Select
                  value={selectedApplicant.status}
                  onValueChange={(value) => updateApplicantStatus(selectedApplicant.id, value as Applicant["status"])}
                >
                  <SelectTrigger className="w-48">
                    <SelectValue />
                  </SelectTrigger>
                  <SelectContent>
                    <SelectItem value="new">New</SelectItem>
                    <SelectItem value="reviewing">Reviewing</SelectItem>
                    <SelectItem value="interview">Interview</SelectItem>
                    <SelectItem value="offer">Offer</SelectItem>
                    <SelectItem value="hired">Hired</SelectItem>
                    <SelectItem value="rejected">Rejected</SelectItem>
                  </SelectContent>
                </Select>
                
                {/* Email Actions Dropdown */}
                <DropdownMenu>
                  <DropdownMenuTrigger asChild>
                    <Button className="w-48">
                      <Mail size={16} className="mr-2" />
                      Send Email
                    </Button>
                  </DropdownMenuTrigger>
                  <DropdownMenuContent className="w-56">
                    <DropdownMenuLabel>Email Templates</DropdownMenuLabel>
                    <DropdownMenuSeparator />
                    <DropdownMenuItem onClick={() => sendInterviewEmail(selectedApplicant)}>
                      <Send size={16} className="mr-2" />
                      Interview Invitation
                    </DropdownMenuItem>
                    <DropdownMenuItem onClick={() => sendUnderReviewEmail(selectedApplicant)}>
                      <Clock size={16} className="mr-2" />
                      Under Review Update
                    </DropdownMenuItem>
                    <DropdownMenuItem onClick={() => sendRejectionEmail(selectedApplicant)}>
                      <XCircle size={16} className="mr-2" />
                      Rejection Notice
                    </DropdownMenuItem>
                  </DropdownMenuContent>
                </DropdownMenu>

                {/* View CV Button */}
                <Button 
                  variant="outline" 
                  className="w-48"
                  onClick={() => handleViewCV(selectedApplicant)}
                >
                  <FileText size={16} className="mr-2" />
                  View CV
                </Button>

                {/* Notes Button */}
                <Button 
                  variant="outline" 
                  className="w-48"
                  onClick={() => handleOpenNotes(selectedApplicant)}
                >
                  <StickyNote size={16} className="mr-2" />
                  {selectedApplicant.notes ? "Edit Notes" : "Create Note"}
                </Button>
              </div>
            </div>

            <Separator className="my-6" />

            {/* Quick Info Grid */}
            <div className="grid grid-cols-1 md:grid-cols-3 gap-4 mb-6">
              <div className="flex items-start gap-3 p-4 border rounded-lg">
                <Calendar className="text-gray-400 mt-1" size={20} />
                <div>
                  <p className="text-sm text-gray-600">Applied On</p>
                  <p className="font-medium">{new Date(selectedApplicant.appliedDate).toLocaleDateString()}</p>
                </div>
              </div>
              <div className="flex items-start gap-3 p-4 border rounded-lg">
                <Briefcase className="text-gray-400 mt-1" size={20} />
                <div>
                  <p className="text-sm text-gray-600">Experience</p>
                  <p className="font-medium">{selectedApplicant.experience}</p>
                </div>
              </div>
              <div className="flex items-start gap-3 p-4 border rounded-lg">
                <MapPin className="text-gray-400 mt-1" size={20} />
                <div>
                  <p className="text-sm text-gray-600">Location</p>
                  <p className="font-medium">{selectedApplicant.location}</p>
                </div>
              </div>
            </div>

            {/* Details Sections */}
            <div className="space-y-6">
              {/* AI Match Score */}
              {selectedApplicant.aiScore !== undefined && (
                <div>
                  <div className="flex items-center justify-between mb-3">
                    <h3 className="text-lg flex items-center gap-2">
                      <Sparkles size={20} className="text-purple-500" />
                      AI Match Score
                    </h3>
                    <Button
                      variant="outline"
                      size="sm"
                      disabled={isRescoring}
                      onClick={async () => {
                        if (!selectedJob || !selectedApplicant) return;
                        setIsRescoring(true);
                        try {
                          const response = await fetch(
                            `${API_BASE_URL}/api/jobs/${selectedJob.id}/applicants/${selectedApplicant.id}/rescore`,
                            { method: 'POST' }
                          );
                          if (!response.ok) {
                            const error = await response.json().catch(() => ({ detail: 'Unknown error' }));
                            throw new Error(error.detail || 'Rescore failed');
                          }
                          const data = await response.json();
                          // Update selectedApplicant state
                          setSelectedApplicant({ ...selectedApplicant, aiScore: data.aiScore });
                          // Update applicant in context so list updates
                          updateApplicant(selectedJob.id, selectedApplicant.id, { aiScore: data.aiScore });
                          toast.success(`Rescored: ${data.aiScore.bucket} ${data.aiScore.overall_score}/100`);
                        } catch (error) {
                          toast.error(error instanceof Error ? error.message : 'Rescore failed');
                        } finally {
                          setIsRescoring(false);
                        }
                      }}
                    >
                      {isRescoring ? (
                        <>
                          <RefreshCw size={14} className="mr-1 animate-spin" />
                          Rescoring...
                        </>
                      ) : (
                        <>
                          <RefreshCw size={14} className="mr-1" />
                          Rescore with AI
                        </>
                      )}
                    </Button>
                  </div>
                  <div className="p-4 border rounded-lg bg-gradient-to-r from-purple-50 to-blue-50">
                    <div className="flex items-center justify-between">
                      <div>
                        <p className="text-sm text-gray-600 mb-1">Compatibility Score</p>
                        <p className="text-3xl font-bold text-purple-600">{getOverallScore(selectedApplicant.aiScore)}/100</p>
                      </div>
                      <div className="text-right">
                        <Badge 
                          variant="outline" 
                          className={
                            getBucket(selectedApplicant.aiScore) === "PASS" ? "bg-green-100 text-green-800 border-green-400 font-semibold text-lg px-4 py-1" :
                            getBucket(selectedApplicant.aiScore) === "REVIEW" ? "bg-yellow-100 text-yellow-800 border-yellow-400 font-semibold text-lg px-4 py-1" :
                            "bg-red-100 text-red-800 border-red-400 font-semibold text-lg px-4 py-1"
                          }
                        >
                          {getBucket(selectedApplicant.aiScore)}
                        </Badge>
                        {typeof selectedApplicant.aiScore === "object" && selectedApplicant.aiScore?.confidence !== undefined && (
                          <p className="text-sm text-gray-500 mt-1" title="How confident the AI model is in its assessment based on the available information">
                            AI Certainty: {(selectedApplicant.aiScore.confidence * 100).toFixed(0)}%
                          </p>
                        )}
                      </div>
                    </div>
                  </div>
                </div>
              )}

              {/* AI Explanation - directly below AI Match Score */}
              {selectedApplicant.aiScore !== undefined && (
                <div>
                  <h3 className="text-lg mb-3 flex items-center gap-2">
                    <Sparkles size={20} className="text-purple-500" />
                    AI Explanation
                  </h3>
                  <div className="p-4 border rounded-lg bg-gray-50 space-y-4">
                    {typeof selectedApplicant.aiScore !== "object" ? (
                      <p className="text-sm text-gray-500 italic">
                        AI reasons are not available for legacy scores.
                      </p>
                    ) : (
                      <>
                        {/* Reasons */}
                        {(!selectedApplicant.aiScore.reasons || selectedApplicant.aiScore.reasons.length === 0) ? (
                          <p className="text-sm text-gray-500 italic">No detailed reasons provided.</p>
                        ) : (
                          <div className="space-y-3">
                            <h4 className="text-sm font-semibold text-gray-700 uppercase tracking-wide">Reasons</h4>
                            {selectedApplicant.aiScore.reasons.map((reason, idx) => (
                              <div key={idx} className="pl-3 border-l-2 border-purple-300">
                                <p className="font-medium text-gray-800">{reason.claim}</p>
                                {reason.evidence && (
                                  <div className="mt-1 text-sm text-gray-500">
                                    {Array.isArray(reason.evidence) ? (
                                      <ul className="list-disc list-inside space-y-0.5">
                                        {reason.evidence.map((ev, evIdx) => (
                                          <li key={evIdx}>{ev}</li>
                                        ))}
                                      </ul>
                                    ) : (
                                      <p>"{reason.evidence}"</p>
                                    )}
                                  </div>
                                )}
                              </div>
                            ))}
                          </div>
                        )}

                        {/* Missing Info */}
                        {selectedApplicant.aiScore.missing_info && selectedApplicant.aiScore.missing_info.length > 0 && (
                          <div className="pt-3 border-t border-gray-200">
                            <h4 className="text-sm font-semibold text-yellow-700 uppercase tracking-wide mb-2">
                              Missing / Unclear Info
                            </h4>
                            <ul className="list-disc list-inside text-sm text-gray-600 space-y-1">
                              {selectedApplicant.aiScore.missing_info.map((info, idx) => (
                                <li key={idx}>{info}</li>
                              ))}
                            </ul>
                          </div>
                        )}

                        {/* What's Missing - explains the score gap */}
                        {selectedApplicant.aiScore.improvement_areas && selectedApplicant.aiScore.improvement_areas.length > 0 && (
                          <div className="pt-3 border-t border-gray-200">
                            <h4 className="text-sm font-semibold text-amber-700 uppercase tracking-wide mb-2">
                              What's Missing
                            </h4>
                            <ul className="list-disc list-inside text-sm text-gray-600 space-y-1">
                              {selectedApplicant.aiScore.improvement_areas.map((area, idx) => (
                                <li key={idx}>{area}</li>
                              ))}
                            </ul>
                          </div>
                        )}
                      </>
                    )}
                  </div>
                </div>
              )}

              {/* Extracted CV Evidence (transparency) */}
              <Collapsible className="w-full">
                <CollapsibleTrigger asChild>
                  <Button variant="ghost" className="w-full justify-between p-0 h-auto hover:bg-transparent">
                    <h3 className="text-lg flex items-center gap-2">
                      <FileText size={20} className="text-gray-500" />
                      Extracted CV Evidence (transparency)
                    </h3>
                    <ChevronDown className="h-5 w-5 text-gray-500 transition-transform duration-200 data-[state=open]:rotate-180" />
                  </Button>
                </CollapsibleTrigger>
                <CollapsibleContent className="mt-3">
                  <div className="p-4 border rounded-lg bg-gray-100 text-sm">
                    {selectedApplicant.cvEvidenceSnippets && selectedApplicant.cvEvidenceSnippets.length > 0 ? (
                      <ul className="list-disc list-inside space-y-1 text-gray-700">
                        {selectedApplicant.cvEvidenceSnippets.slice(0, 12).map((snippet, idx) => (
                          <li key={idx}>{snippet}</li>
                        ))}
                      </ul>
                    ) : (
                      <p className="text-gray-500 italic">No CV evidence snippets available.</p>
                    )}
                  </div>
                </CollapsibleContent>
              </Collapsible>

              {/* Resume Text Excerpt */}
              {selectedApplicant.resumeTextExcerpt && selectedApplicant.resumeTextExcerpt.length > 0 && (
                <Collapsible className="w-full">
                  <CollapsibleTrigger asChild>
                    <Button variant="ghost" className="w-full justify-between p-0 h-auto hover:bg-transparent">
                      <h3 className="text-lg flex items-center gap-2">
                        <FileText size={20} className="text-gray-500" />
                        Resume Text Excerpt
                      </h3>
                      <ChevronDown className="h-5 w-5 text-gray-500 transition-transform duration-200 data-[state=open]:rotate-180" />
                    </Button>
                  </CollapsibleTrigger>
                  <CollapsibleContent className="mt-3">
                    <div className="p-4 border rounded-lg bg-gray-100 max-h-64 overflow-auto">
                      <div className="whitespace-pre-wrap text-xs text-gray-700 font-mono">
                        {selectedApplicant.resumeTextExcerpt}
                      </div>
                    </div>
                  </CollapsibleContent>
                </Collapsible>
              )}

              {/* Cover Letter */}
              <div>
                <h3 className="text-lg mb-3 flex items-center gap-2">
                  <FileText size={20} />
                  Cover Letter
                </h3>
                <div className="bg-gray-50 p-4 rounded-lg">
                  <p className="text-gray-700 leading-relaxed">{selectedApplicant.coverLetter}</p>
                </div>
              </div>

              {/* Education */}
              <div>
                <h3 className="text-lg mb-3 flex items-center gap-2">
                  <GraduationCap size={20} />
                  Education
                </h3>
                <div className="bg-gray-50 p-4 rounded-lg">
                  <p className="text-gray-700">{selectedApplicant.education}</p>
                </div>
              </div>

              {/* Current Company */}
              <div>
                <h3 className="text-lg mb-3 flex items-center gap-2">
                  <Building size={20} />
                  Current Company
                </h3>
                <div className="bg-gray-50 p-4 rounded-lg">
                  <p className="text-gray-700">{selectedApplicant.currentCompany}</p>
                </div>
              </div>

              {/* Skills */}
              <div>
                <h3 className="text-lg mb-3">Skills</h3>
                <div className="flex flex-wrap gap-2">
                  {selectedApplicant.skills.map((skill, index) => (
                    <Badge key={index} variant="secondary">
                      {skill}
                    </Badge>
                  ))}
                </div>
              </div>

              {/* Languages */}
              {selectedApplicant.languages && selectedApplicant.languages.length > 0 && (
                <div>
                  <h3 className="text-lg mb-3">Languages</h3>
                  <div className="flex flex-wrap gap-2">
                    {selectedApplicant.languages.map((lang, index) => (
                      <Badge key={index} variant="outline" className="px-3 py-1.5">
                        {getLanguageLabel(lang.language)} — {lang.proficiency}
                      </Badge>
                    ))}
                  </div>
                </div>
              )}

              {/* Additional Info */}
              <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
                <div className="p-4 border rounded-lg">
                  <p className="text-sm text-gray-600 mb-1">Expected Salary</p>
                  <p className="font-medium">{selectedApplicant.expectedSalary ? `€${selectedApplicant.expectedSalary.replace(/[^0-9.,]/g, '')}` : 'Not specified'}</p>
                </div>
                <div className="p-4 border rounded-lg">
                  <p className="text-sm text-gray-600 mb-1">Notice Period</p>
                  <p className="font-medium">{selectedApplicant.noticePeriod}</p>
                </div>
              </div>

              {/* Links and Resume */}
              <div>
                <h3 className="text-lg mb-3">Links & Documents</h3>
                <div className="flex flex-wrap gap-3">
                  {selectedApplicant.linkedin && (
                    <Button variant="outline" asChild>
                      <a 
                        href={selectedApplicant.linkedin.startsWith('http') ? selectedApplicant.linkedin : `https://${selectedApplicant.linkedin}`} 
                        target="_blank" 
                        rel="noopener noreferrer"
                      >
                        <ExternalLink size={16} className="mr-2" />
                        LinkedIn
                      </a>
                    </Button>
                  )}
                  {selectedApplicant.portfolio && (
                    <Button variant="outline" asChild>
                      <a 
                        href={selectedApplicant.portfolio.startsWith('http') ? selectedApplicant.portfolio : `https://${selectedApplicant.portfolio}`} 
                        target="_blank" 
                        rel="noopener noreferrer"
                      >
                        <ExternalLink size={16} className="mr-2" />
                        Portfolio
                      </a>
                    </Button>
                  )}
                </div>
              </div>
              
              {/* HR Notes */}
              <div>
                <div className="flex items-center justify-between mb-3">
                  <h3 className="text-lg flex items-center gap-2">
                    <StickyNote size={20} />
                    HR Notes
                  </h3>
                  <Button variant="outline" size="sm" onClick={() => handleOpenNotes(selectedApplicant)}>
                    {selectedApplicant.notes ? "Edit Notes" : "Add Notes"}
                  </Button>
                </div>
                {selectedApplicant.notes && (
                  <div className="bg-yellow-50 p-4 rounded-lg border border-yellow-200">
                    <p className="text-gray-700 whitespace-pre-line">{selectedApplicant.notes}</p>
                  </div>
                )}
              </div>
            </div>
          </div>
        </div>

        {/* CV Viewing Dialog */}
        <Dialog open={isViewCVDialogOpen} onOpenChange={setIsViewCVDialogOpen}>
          <DialogContent className="sm:max-w-[90vw] max-w-[95vw] w-[90vw] h-[90vh] max-h-[90vh] flex flex-col">
            <DialogHeader className="flex-shrink-0">
              <DialogTitle>Resume - {selectedApplicant?.name}</DialogTitle>
              <DialogDescription>
                Viewing resume for {selectedJob?.title} application
              </DialogDescription>
            </DialogHeader>
            <div className="flex-1 min-h-0 py-2">
              <div className="border rounded-lg bg-gray-100 h-full w-full overflow-hidden">
                {selectedApplicant?.resume && selectedApplicant.resume !== '#' ? (
                  <iframe
                    src={getResumeUrl(selectedApplicant.resume)}
                    className="w-full h-full"
                    title={`Resume - ${selectedApplicant.name}`}
                    style={{ border: 'none' }}
                  />
                ) : (
                  <div className="text-center text-gray-500 py-12">
                    <FileText size={64} className="mx-auto mb-4 opacity-50" />
                    <p className="text-lg mb-2">No Resume Available</p>
                    <p className="text-sm">Resume file has not been uploaded for this applicant.</p>
                  </div>
                )}
              </div>
            </div>
            <DialogFooter className="flex-shrink-0">
              <Button variant="outline" onClick={() => setIsViewCVDialogOpen(false)}>
                Close
              </Button>
              <Button onClick={handleDownloadCV} disabled={!selectedApplicant?.resume || selectedApplicant.resume === '#'}>
                <Download size={16} className="mr-2" />
                Download Resume
              </Button>
            </DialogFooter>
          </DialogContent>
        </Dialog>

        {/* Notes Dialog */}
        <Dialog open={isNotesDialogOpen} onOpenChange={setIsNotesDialogOpen}>
          <DialogContent className="max-w-2xl">
            <DialogHeader>
              <DialogTitle>HR Notes - {selectedApplicant?.name}</DialogTitle>
              <DialogDescription>
                Add or edit notes about this applicant for internal reference
              </DialogDescription>
            </DialogHeader>
            <div className="py-4">
              <Label htmlFor="notes" className="mb-2">Notes</Label>
              <Textarea
                id="notes"
                value={currentNotes}
                onChange={(e) => setCurrentNotes(e.target.value)}
                placeholder="Add notes about the candidate, interview feedback, concerns, or next steps..."
                rows={10}
                className="resize-none"
              />
            </div>
            <DialogFooter>
              <div className="flex justify-between w-full">
                <Button 
                  variant="destructive" 
                  onClick={handleDeleteNotes}
                  disabled={!currentNotes || currentNotes.trim() === ""}
                >
                  <Trash2 size={16} className="mr-2" />
                  Delete Notes
                </Button>
                <div className="flex gap-2">
                  <Button variant="outline" onClick={() => setIsNotesDialogOpen(false)}>
                    Cancel
                  </Button>
                  <Button onClick={handleSaveNotes}>
                    Save Notes
                  </Button>
                </div>
              </div>
            </DialogFooter>
          </DialogContent>
        </Dialog>
      </div>
    );
  }

  // Render applicants list for selected job
  if (selectedJob) {
    return (
      <div className="min-h-screen bg-gray-50 p-8">
        <div className="max-w-[1800px] mx-auto">
          <Button 
            variant="ghost" 
            onClick={backToJobsList}
            className="mb-6"
          >
            <ArrowLeft size={20} className="mr-2" />
            Back to Jobs
          </Button>

          {/* Split Layout: Job Description (Left) | Applicants (Right) */}
          <div className="grid grid-cols-1 lg:grid-cols-3 gap-6">
            {/* Left Side: Job Description */}
            <div className="lg:col-span-1">
              <div className="bg-white p-6 rounded-lg border border-gray-200 sticky top-8">
                <div className="mb-4">
                  <h2 className="text-2xl mb-2">{selectedJob.title}</h2>
                  <Badge 
                    variant={
                      selectedJob.status === "active" ? "default" : 
                      selectedJob.status === "hidden" ? "secondary" : 
                      "outline"
                    }
                    className="mb-4"
                  >
                    {selectedJob.status}
                  </Badge>
                </div>

                <div className="space-y-4">
                  <div className="flex items-center gap-2 text-sm text-gray-600">
                    <Building size={16} className="flex-shrink-0" />
                    <span>{selectedJob.department}</span>
                  </div>
                  <div className="flex items-center gap-2 text-sm text-gray-600">
                    <MapPin size={16} className="flex-shrink-0" />
                    <span>{selectedJob.location}</span>
                  </div>
                  <div className="flex items-center gap-2 text-sm text-gray-600">
                    <Briefcase size={16} className="flex-shrink-0" />
                    <span>{selectedJob.type}</span>
                  </div>
                  <div className="flex items-center gap-2 text-sm text-gray-600">
                    <Users size={16} className="flex-shrink-0" />
                    <span>{getApplicantsForJob(selectedJob.id).length} Applicants</span>
                  </div>
                  <div className="flex items-center gap-2 text-sm text-gray-600">
                    <Calendar size={16} className="flex-shrink-0" />
                    <span>Posted {new Date(selectedJob.postedDate).toLocaleDateString()}</span>
                  </div>
                </div>

                <Separator className="my-4" />

                <div className="space-y-4">
                  <div>
                    <h3 className="font-semibold mb-2 text-sm">Description</h3>
                    <p className="text-sm text-gray-700">{selectedJob.description}</p>
                  </div>

                  <div>
                    <h3 className="font-semibold mb-2 text-sm">Salary Range</h3>
                    <p className="text-sm text-gray-700">€{selectedJob.salary.replace(/[$€£]/g, '').trim()}</p>
                  </div>

                  {selectedJob.requirements.length > 0 && (
                    <div>
                      <h3 className="font-semibold mb-2 text-sm">Requirements</h3>
                      <ul className="list-disc list-inside space-y-1 text-sm text-gray-700">
                        {selectedJob.requirements.map((req, idx) => (
                          <li key={idx}>{req}</li>
                        ))}
                      </ul>
                    </div>
                  )}
                </div>
              </div>
            </div>

            {/* Right Side: Applicants List */}
            <div className="lg:col-span-2 space-y-6">
              {/* Filters and Search */}
              <div className="bg-white p-6 rounded-lg border border-gray-200">
                <div className="flex flex-col gap-4">
                  {/* Search and Status Filter */}
                  <div className="flex flex-col md:flex-row gap-4">
                    <div className="flex-1 relative">
                      <Search className="absolute left-3 top-1/2 transform -translate-y-1/2 text-gray-400" size={20} />
                      <Input
                        placeholder="Search applicants by name or email..."
                        value={applicantSearchTerm}
                        onChange={(e) => setApplicantSearchTerm(e.target.value)}
                        className="pl-10"
                      />
                    </div>
                    <Select value={applicantStatusFilter} onValueChange={setApplicantStatusFilter}>
                      <SelectTrigger className="w-full md:w-48">
                        <SelectValue placeholder="Filter by status" />
                      </SelectTrigger>
                      <SelectContent>
                        <SelectItem value="all">All Status</SelectItem>
                        <SelectItem value="new">New</SelectItem>
                        <SelectItem value="reviewing">Reviewing</SelectItem>
                        <SelectItem value="interview">Interview</SelectItem>
                        <SelectItem value="offer">Offer</SelectItem>
                        <SelectItem value="hired">Hired</SelectItem>
                        <SelectItem value="rejected">Rejected</SelectItem>
                      </SelectContent>
                    </Select>
                  </div>

                  <Separator />

                  {/* Sorting Controls */}
                  <div>
                    <Label className="text-sm mb-3 block">Sort Applicants</Label>
                    <div className="grid grid-cols-2 md:grid-cols-4 gap-3">
                      {/* AI Score Sort */}
                      <Button
                        variant={sortBy === "aiScore" ? "default" : "outline"}
                        size="sm"
                        onClick={() => handleSortToggle("aiScore")}
                        className="justify-between"
                      >
                        <span className="flex items-center gap-1">
                          <Sparkles size={14} />
                          AI Score
                        </span>
                        {sortBy === "aiScore" && (
                          sortOrder === "asc" ? <ArrowUp size={14} /> : <ArrowDown size={14} />
                        )}
                      </Button>

                      {/* Experience Sort */}
                      <Button
                        variant={sortBy === "experience" ? "default" : "outline"}
                        size="sm"
                        onClick={() => handleSortToggle("experience")}
                        className="justify-between"
                      >
                        <span className="flex items-center gap-1">
                          <Briefcase size={14} />
                          Experience
                        </span>
                        {sortBy === "experience" && (
                          sortOrder === "asc" ? <ArrowUp size={14} /> : <ArrowDown size={14} />
                        )}
                      </Button>

                      {/* Date Sort */}
                      <Button
                        variant={sortBy === "date" ? "default" : "outline"}
                        size="sm"
                        onClick={() => handleSortToggle("date")}
                        className="justify-between"
                      >
                        <span className="flex items-center gap-1">
                          <Calendar size={14} />
                          {sortBy === "date" && sortOrder === "desc" ? "Latest" : "Oldest"}
                        </span>
                        {sortBy === "date" && (
                          sortOrder === "asc" ? <ArrowUp size={14} /> : <ArrowDown size={14} />
                        )}
                      </Button>

                      {/* Clear Sort */}
                      {sortBy && (
                        <Button
                          variant="ghost"
                          size="sm"
                          onClick={() => {
                            setSortBy(null);
                            setLocationSortInput("");
                            setLocationSuggestions([]);
                          }}
                        >
                          <X size={14} className="mr-1" />
                          Clear
                        </Button>
                      )}
                    </div>

                    {/* Location Sort with Autocomplete */}
                    <div className="mt-3 relative">
                      <div className="flex gap-2">
                        <div className="flex-1 relative">
                          <MapPin className="absolute left-3 top-1/2 transform -translate-y-1/2 text-gray-400" size={16} />
                          <Input
                            placeholder="Type location to sort..."
                            value={locationSortInput}
                            onChange={(e) => handleLocationInputChange(e.target.value)}
                            className="pl-9 text-sm"
                          />
                        </div>
                        {locationSortInput && (
                          <Button
                            variant="ghost"
                            size="sm"
                            onClick={() => {
                              setLocationSortInput("");
                              setLocationSuggestions([]);
                              if (sortBy === "location") setSortBy(null);
                            }}
                          >
                            <X size={16} />
                          </Button>
                        )}
                      </div>
                      {/* Autocomplete Suggestions */}
                      {locationSuggestions.length > 0 && (
                        <div className="absolute z-10 w-full mt-1 bg-white border border-gray-200 rounded-lg shadow-lg">
                          {locationSuggestions.map((location, idx) => (
                            <button
                              key={idx}
                              onClick={() => handleLocationSort(location)}
                              className="w-full text-left px-4 py-2 text-sm hover:bg-gray-50 first:rounded-t-lg last:rounded-b-lg"
                            >
                              <MapPin size={14} className="inline mr-2 text-gray-400" />
                              {location}
                            </button>
                          ))}
                        </div>
                      )}
                    </div>
                  </div>

                  <Separator />
                  
                  {/* Skills Filter */}
                  <div>
                    <div className="flex items-center justify-between mb-2">
                      <div className="flex items-center gap-2">
                        <Sparkles size={16} className="text-purple-500" />
                        <Label className="text-sm">Filter by Skills</Label>
                      </div>
                      <div className="flex gap-2">
                        {selectedJob.suggestedSkills && selectedJob.suggestedSkills.length > 0 && (
                          <Button
                            variant="outline"
                            size="sm"
                            onClick={handleMatchAll}
                          >
                            Match all
                          </Button>
                        )}
                        {selectedSkillsFilter.length > 0 && (
                          <Button
                            variant="outline"
                            size="sm"
                            onClick={handleRemoveAll}
                          >
                            Remove all
                          </Button>
                        )}
                      </div>
                    </div>
                    <p className="text-sm text-gray-600 mb-3">
                      All selected skills must appear in candidates' applications.
                    </p>
                    <MultiSelectSkills
                      selectedSkills={selectedSkillsFilter}
                      onSkillsChange={setSelectedSkillsFilter}
                      suggestions={selectedJob.suggestedSkills || []}
                      placeholder="Type a skill and press Enter..."
                    />
                  </div>
                </div>
              </div>

              {/* Applicants Table */}
              <div className="bg-white rounded-lg border border-gray-200 overflow-hidden">
            <Table>
              <TableHeader>
                <TableRow>
                  <TableHead>Name</TableHead>
                  <TableHead>Email</TableHead>
                  <TableHead>Phone</TableHead>
                  <TableHead>Applied Date</TableHead>
                  <TableHead>Experience</TableHead>
                  <TableHead>Skills</TableHead>
                  <TableHead>Location</TableHead>
                  <TableHead>Status</TableHead>
                  <TableHead className="text-center">
                    <div className="flex items-center justify-center gap-1">
                      <Sparkles size={14} className="text-purple-500" />
                      AI Score
                    </div>
                  </TableHead>
                  <TableHead className="text-right">Actions</TableHead>
                </TableRow>
              </TableHeader>
              <TableBody>
                {filteredApplicants.length === 0 ? (
                  <TableRow>
                    <TableCell colSpan={10} className="text-center py-8 text-gray-500">
                      {getApplicantsForJob(selectedJob.id).length === 0 
                        ? "No applicants yet for this position"
                        : "No applicants found matching your filters"}
                    </TableCell>
                  </TableRow>
                ) : (
                  filteredApplicants.map((applicant) => (
                    <TableRow 
                      key={applicant.id}
                      className="cursor-pointer hover:bg-gray-50"
                      onClick={() => setSelectedApplicant(applicant)}
                    >
                      <TableCell className="font-medium">{applicant.name}</TableCell>
                      <TableCell>
                        <div className="flex items-center gap-1">
                          <Mail size={14} className="text-gray-400" />
                          {applicant.email}
                        </div>
                      </TableCell>
                      <TableCell>
                        <div className="flex items-center gap-1">
                          <Phone size={14} className="text-gray-400" />
                          {applicant.phone}
                        </div>
                      </TableCell>
                      <TableCell>
                        <div className="flex items-center gap-1">
                          <Calendar size={14} className="text-gray-400" />
                          {new Date(applicant.appliedDate).toLocaleDateString()}
                        </div>
                      </TableCell>
                      <TableCell>{applicant.experience}</TableCell>
                      <TableCell>
                        <div className="flex flex-wrap gap-1 max-w-xs">
                          {applicant.skills.slice(0, 3).map((skill, idx) => (
                            <Badge key={idx} variant="secondary" className="text-xs">
                              {skill}
                            </Badge>
                          ))}
                          {applicant.skills.length > 3 && (
                            <Badge variant="outline" className="text-xs">
                              +{applicant.skills.length - 3}
                            </Badge>
                          )}
                        </div>
                      </TableCell>
                      <TableCell>
                        <div className="flex items-center gap-1">
                          <MapPin size={14} className="text-gray-400" />
                          {applicant.location}
                        </div>
                      </TableCell>
                      <TableCell>
                        <Badge className={statusColors[applicant.status]}>
                          {applicant.status}
                        </Badge>
                      </TableCell>
                      <TableCell className="text-center">
                        {applicant.aiScore !== undefined ? (
                          <div className="flex items-center justify-center gap-1">
                            <Badge 
                              variant="outline" 
                              className={
                                getBucket(applicant.aiScore) === "PASS" ? "bg-green-50 text-green-700 border-green-300" :
                                getBucket(applicant.aiScore) === "REVIEW" ? "bg-yellow-50 text-yellow-700 border-yellow-300" :
                                "bg-red-50 text-red-700 border-red-300"
                              }
                            >
                              {getBucket(applicant.aiScore)}
                            </Badge>
                            <span className="text-sm font-medium text-gray-600">
                              {getOverallScore(applicant.aiScore)}
                            </span>
                          </div>
                        ) : (
                          <span className="text-gray-400 text-sm">-</span>
                        )}
                      </TableCell>
                      <TableCell>
                        <div className="flex items-center justify-end" onClick={(e) => e.stopPropagation()}>
                          <DropdownMenu>
                            <DropdownMenuTrigger asChild>
                              <Button
                                variant="ghost"
                                size="sm"
                              >
                                <MoreVertical size={16} />
                              </Button>
                            </DropdownMenuTrigger>
                            <DropdownMenuContent align="end" className="w-48">
                              <DropdownMenuLabel>Actions</DropdownMenuLabel>
                              <DropdownMenuSeparator />
                              <DropdownMenuItem
                                onSelect={() => {
                                  setSelectedApplicant(applicant);
                                }}
                              >
                                <Eye size={16} className="mr-2" />
                                View Details
                              </DropdownMenuItem>
                              <DropdownMenuItem
                                onSelect={() => {
                                  handleViewCV(applicant);
                                }}
                              >
                                <FileText size={16} className="mr-2" />
                                View CV
                              </DropdownMenuItem>
                              <DropdownMenuItem
                                onSelect={() => {
                                  handleOpenNotes(applicant);
                                }}
                              >
                                <StickyNote size={16} className="mr-2" />
                                {applicant.notes ? "Edit Notes" : "Add Note"}
                              </DropdownMenuItem>
                              <DropdownMenuSeparator />
                              <DropdownMenuLabel className="text-xs text-gray-500">Change Status</DropdownMenuLabel>
                              <DropdownMenuItem
                                onSelect={() => {
                                  updateApplicantStatus(applicant.id, "reviewing");
                                }}
                              >
                                Set to Reviewing
                              </DropdownMenuItem>
                              <DropdownMenuItem
                                onSelect={() => {
                                  updateApplicantStatus(applicant.id, "interview");
                                }}
                              >
                                Set to Interview
                              </DropdownMenuItem>
                              <DropdownMenuItem
                                onSelect={() => {
                                  updateApplicantStatus(applicant.id, "offer");
                                }}
                              >
                                Set to Offer
                              </DropdownMenuItem>
                              <DropdownMenuItem
                                onSelect={() => {
                                  updateApplicantStatus(applicant.id, "rejected");
                                }}
                              >
                                Set to Rejected
                              </DropdownMenuItem>
                              <DropdownMenuSeparator />
                              <DropdownMenuItem
                                className="text-red-600"
                                onSelect={() => {
                                  openDeleteApplicantDialog(applicant.id);
                                }}
                              >
                                <Trash2 size={16} className="mr-2" />
                                Delete Application
                              </DropdownMenuItem>
                            </DropdownMenuContent>
                          </DropdownMenu>
                        </div>
                      </TableCell>
                    </TableRow>
                  ))
                )}
                </TableBody>
              </Table>
              </div>
            </div>
          </div>
        </div>

        {/* Delete Applicant Confirmation Dialog */}
        <AlertDialog open={isDeleteApplicantDialogOpen} onOpenChange={setIsDeleteApplicantDialogOpen}>
          <AlertDialogContent>
            <AlertDialogHeader>
              <AlertDialogTitle>Delete Application?</AlertDialogTitle>
              <AlertDialogDescription>
                This action cannot be undone. This will permanently delete this application.
              </AlertDialogDescription>
            </AlertDialogHeader>
            <AlertDialogFooter>
              <AlertDialogCancel>Cancel</AlertDialogCancel>
              <AlertDialogAction 
                onClick={handleDeleteApplicant} 
                className="bg-red-500 hover:bg-red-600"
              >
                Delete
              </AlertDialogAction>
            </AlertDialogFooter>
          </AlertDialogContent>
        </AlertDialog>
      </div>
    );
  }

  // Render jobs list (main view)
  return (
    <div className="min-h-screen bg-gray-50 p-8">
      <div className="max-w-7xl mx-auto">
        {/* Header */}
        <div className="mb-8">
          <h1 className="text-3xl mb-2">Job Postings Management</h1>
          <p className="text-gray-600">Manage all job postings and their visibility to applicants</p>
        </div>

        {/* Stats */}
        <div className="grid grid-cols-1 md:grid-cols-4 gap-4 mb-6">
          <div className="bg-white p-6 rounded-lg border border-gray-200">
            <div className="flex items-center justify-between">
              <div>
                <p className="text-sm text-gray-600 mb-1">Total Jobs</p>
                <p className="text-2xl">{jobs.length}</p>
              </div>
              <Briefcase className="text-blue-500" size={32} />
            </div>
          </div>
          <div className="bg-white p-6 rounded-lg border border-gray-200">
            <div className="flex items-center justify-between">
              <div>
                <p className="text-sm text-gray-600 mb-1">Active</p>
                <p className="text-2xl">{jobs.filter(j => j.status === "active").length}</p>
              </div>
              <Eye className="text-green-500" size={32} />
            </div>
          </div>
          <div className="bg-white p-6 rounded-lg border border-gray-200">
            <div className="flex items-center justify-between">
              <div>
                <p className="text-sm text-gray-600 mb-1">Hidden</p>
                <p className="text-2xl">{jobs.filter(j => j.status === "hidden").length}</p>
              </div>
              <EyeOff className="text-orange-500" size={32} />
            </div>
          </div>
          <div className="bg-white p-6 rounded-lg border border-gray-200">
            <div className="flex items-center justify-between">
              <div>
                <p className="text-sm text-gray-600 mb-1">Total Applicants</p>
                <p className="text-2xl">{jobs.reduce((sum, job) => sum + job.applicants, 0)}</p>
              </div>
              <Users className="text-purple-500" size={32} />
            </div>
          </div>
        </div>

        {/* Filters and Search */}
        <div className="bg-white p-6 rounded-lg border border-gray-200 mb-6">
          <div className="flex flex-col md:flex-row gap-4">
            <div className="flex-1 relative">
              <Search className="absolute left-3 top-1/2 transform -translate-y-1/2 text-gray-400" size={20} />
              <Input
                placeholder="Search by title, department, or location..."
                value={searchTerm}
                onChange={(e) => setSearchTerm(e.target.value)}
                className="pl-10"
              />
            </div>
            <Select value={filterDepartment} onValueChange={setFilterDepartment}>
              <SelectTrigger className="w-full md:w-48">
                <Filter size={16} className="mr-2" />
                <SelectValue placeholder="Department" />
              </SelectTrigger>
              <SelectContent>
                <SelectItem value="all">All Departments</SelectItem>
                {departments.map(dept => (
                  <SelectItem key={dept} value={dept}>{dept}</SelectItem>
                ))}
              </SelectContent>
            </Select>
            <Select value={filterStatus} onValueChange={setFilterStatus}>
              <SelectTrigger className="w-full md:w-48">
                <SelectValue placeholder="Status" />
              </SelectTrigger>
              <SelectContent>
                <SelectItem value="all">All Status</SelectItem>
                <SelectItem value="active">Active</SelectItem>
                <SelectItem value="hidden">Hidden</SelectItem>
                <SelectItem value="closed">Closed</SelectItem>
              </SelectContent>
            </Select>
            <Button 
              className="w-full md:w-auto"
              onClick={() => setIsNewJobDialogOpen(true)}
            >
              <Plus size={20} className="mr-2" />
              New Job
            </Button>
          </div>
        </div>

        {/* Jobs Table */}
        <div className="bg-white rounded-lg border border-gray-200 overflow-hidden">
          <Table>
            <TableHeader>
              <TableRow>
                <TableHead>Job Title</TableHead>
                <TableHead>Department</TableHead>
                <TableHead>Location</TableHead>
                <TableHead>Type</TableHead>
                <TableHead>Posted</TableHead>
                <TableHead>Applicants</TableHead>
                <TableHead>Status</TableHead>
                <TableHead>Visibility</TableHead>
                <TableHead className="text-right">Actions</TableHead>
              </TableRow>
            </TableHeader>
            <TableBody>
              {filteredJobs.length === 0 ? (
                <TableRow>
                  <TableCell colSpan={9} className="text-center py-8 text-gray-500">
                    {jobs.length === 0 ? (
                      <div className="flex flex-col items-center gap-2">
                        <Briefcase size={32} className="text-gray-300" />
                        <span>No jobs yet — create your first job posting</span>
                      </div>
                    ) : (
                      "No jobs found matching your filters"
                    )}
                  </TableCell>
                </TableRow>
              ) : (
                filteredJobs.map((job) => (
                  <TableRow key={job.id} className="cursor-pointer hover:bg-gray-50">
                    <TableCell onClick={() => viewApplicants(job)}>
                      <div className="flex items-center gap-2">
                        <Briefcase size={16} className="text-gray-400" />
                        <span className="hover:text-blue-600">{job.title}</span>
                      </div>
                    </TableCell>
                    <TableCell onClick={() => viewApplicants(job)}>{job.department}</TableCell>
                    <TableCell onClick={() => viewApplicants(job)}>
                      <div className="flex items-center gap-1">
                        <MapPin size={14} className="text-gray-400" />
                        {job.location}
                      </div>
                    </TableCell>
                    <TableCell onClick={() => viewApplicants(job)}>{job.type}</TableCell>
                    <TableCell onClick={() => viewApplicants(job)}>
                      <div className="flex items-center gap-1">
                        <Calendar size={14} className="text-gray-400" />
                        {new Date(job.postedDate).toLocaleDateString()}
                      </div>
                    </TableCell>
                    <TableCell onClick={() => viewApplicants(job)}>
                      <Button
                        variant="link"
                        className="p-0 h-auto font-normal"
                      >
                        <Users size={14} className="text-gray-400 mr-1" />
                        {job.applicants}
                      </Button>
                    </TableCell>
                    <TableCell onClick={() => viewApplicants(job)}>
                      <Badge 
                        variant={
                          job.status === "active" ? "default" : 
                          job.status === "hidden" ? "secondary" : 
                          "outline"
                        }
                      >
                        {job.status}
                      </Badge>
                    </TableCell>
                    <TableCell>
                      <div className="flex items-center gap-2">
                        <Switch
                          checked={job.visibleToApplicants}
                          onCheckedChange={() => toggleVisibility(job.id)}
                        />
                        <span className="text-sm text-gray-600">
                          {job.visibleToApplicants ? "Visible" : "Hidden"}
                        </span>
                      </div>
                    </TableCell>
                    <TableCell>
                      <div className="flex items-center justify-end gap-2">
                        <Button
                          variant="ghost"
                          size="sm"
                          onClick={() => toggleVisibility(job.id)}
                          title={job.visibleToApplicants ? "Hide from applicants" : "Show to applicants"}
                        >
                          {job.visibleToApplicants ? (
                            <EyeOff size={16} />
                          ) : (
                            <Eye size={16} />
                          )}
                        </Button>
                        <Button
                          variant="ghost"
                          size="sm"
                          onClick={() => openEditDialog(job)}
                          title="Edit job"
                        >
                          <Pencil size={16} />
                        </Button>
                        <Button
                          variant="ghost"
                          size="sm"
                          onClick={() => openDeleteDialog(job.id)}
                          title="Delete job"
                        >
                          <Trash2 size={16} className="text-red-500" />
                        </Button>
                      </div>
                    </TableCell>
                  </TableRow>
                ))
              )}
            </TableBody>
          </Table>
        </div>

        {/* New Job Dialog */}
        <Dialog open={isNewJobDialogOpen} onOpenChange={setIsNewJobDialogOpen}>
          <DialogContent className="max-w-2xl max-h-[90vh] overflow-y-auto">
            <DialogHeader>
              <DialogTitle>Create New Job Posting</DialogTitle>
              <DialogDescription>
                Add a new job posting and it will automatically generate relevant skills using AI
              </DialogDescription>
            </DialogHeader>
            <div className="grid gap-4 py-4">
              <div className="grid gap-2">
                <Label htmlFor="new-title">Job Title *</Label>
                <Input
                  id="new-title"
                  value={newJob.title}
                  onChange={(e) => setNewJob({ ...newJob, title: e.target.value })}
                  placeholder="e.g. Senior Software Engineer"
                />
              </div>
              <div className="grid grid-cols-2 gap-4">
                <div className="grid gap-2">
                  <Label htmlFor="new-department">Department *</Label>
                  <Input
                    id="new-department"
                    value={newJob.department}
                    onChange={(e) => setNewJob({ ...newJob, department: e.target.value })}
                    placeholder="e.g. Engineering"
                  />
                </div>
                <div className="grid gap-2">
                  <Label htmlFor="new-type">Type</Label>
                  <Select
                    value={newJob.type}
                    onValueChange={(value) => setNewJob({ ...newJob, type: value })}
                  >
                    <SelectTrigger>
                      <SelectValue />
                    </SelectTrigger>
                    <SelectContent>
                      <SelectItem value="Full-time">Full-time</SelectItem>
                      <SelectItem value="Part-time">Part-time</SelectItem>
                      <SelectItem value="Contract">Contract</SelectItem>
                      <SelectItem value="Internship">Internship</SelectItem>
                    </SelectContent>
                  </Select>
                </div>
              </div>
              <div className="grid grid-cols-2 gap-4">
                <div className="grid gap-2">
                  <Label htmlFor="new-location">Location *</Label>
                  <Input
                    id="new-location"
                    value={newJob.location}
                    onChange={(e) => setNewJob({ ...newJob, location: e.target.value })}
                    placeholder="e.g. San Francisco, CA"
                  />
                </div>
                <div className="grid gap-2">
                  <Label htmlFor="new-salary">Salary Range (€)</Label>
                  <div className="flex items-center gap-2">
                    <span className="text-gray-500">€</span>
                    <Input
                      id="new-salary"
                      value={newJob.salary}
                      onChange={(e) => setNewJob({ ...newJob, salary: formatSalaryInput(e.target.value) })}
                      placeholder="e.g. 50,000 - 70,000"
                    />
                  </div>
                </div>
              </div>
              <div className="grid gap-2">
                <Label htmlFor="new-description">Description</Label>
                <Textarea
                  id="new-description"
                  value={newJob.description}
                  onChange={(e) => setNewJob({ ...newJob, description: e.target.value })}
                  placeholder="Describe the role and responsibilities..."
                  rows={4}
                />
              </div>
              <div className="grid gap-2">
                <Label htmlFor="new-requirements">Requirements (paste any format)</Label>
                <Textarea
                  id="new-requirements"
                  value={newJob.requirements?.join("\n")}
                  onChange={(e) => setNewJob({ 
                    ...newJob, 
                    requirements: e.target.value.split("\n").filter(r => r.trim()) 
                  })}
                  placeholder="Paste requirements in any format:\n• 5+ years experience\n- Bachelor's degree in CS\n* Strong communication skills\nOr plain text paragraphs..."
                  rows={5}
                />
              </div>
              <div className="flex items-center justify-between p-4 border rounded-lg">
                <div>
                  <Label>Visible to Applicants</Label>
                  <p className="text-sm text-gray-500">Show this job on the applicant portal</p>
                </div>
                <Switch
                  checked={newJob.visibleToApplicants}
                  onCheckedChange={(checked) => 
                    setNewJob({ 
                      ...newJob, 
                      visibleToApplicants: checked,
                      status: checked ? "active" : "hidden"
                    })
                  }
                />
              </div>
              <div className="flex items-center gap-2 p-4 bg-purple-50 rounded-lg border border-purple-200">
                <Sparkles size={20} className="text-purple-600" />
                <p className="text-sm text-purple-800">
                  AI will automatically generate relevant skills for this position based on the job title, description, and requirements.
                </p>
              </div>
            </div>
            <DialogFooter>
              <Button variant="outline" onClick={() => setIsNewJobDialogOpen(false)}>
                Cancel
              </Button>
              <Button onClick={createNewJob}>Create Job</Button>
            </DialogFooter>
          </DialogContent>
        </Dialog>

        {/* Edit Dialog */}
        <Dialog open={isEditDialogOpen} onOpenChange={setIsEditDialogOpen}>
          <DialogContent className="max-w-2xl max-h-[90vh] overflow-y-auto">
            <DialogHeader>
              <DialogTitle>Edit Job Posting</DialogTitle>
              <DialogDescription>
                Update job details and manage visibility
              </DialogDescription>
            </DialogHeader>
            {editingJob && (
              <div className="grid gap-4 py-4">
                <div className="grid gap-2">
                  <Label htmlFor="title">Job Title</Label>
                  <Input
                    id="title"
                    value={editingJob.title}
                    onChange={(e) => setEditingJob({ ...editingJob, title: e.target.value })}
                  />
                </div>
                <div className="grid grid-cols-2 gap-4">
                  <div className="grid gap-2">
                    <Label htmlFor="department">Department</Label>
                    <Input
                      id="department"
                      value={editingJob.department}
                      onChange={(e) => setEditingJob({ ...editingJob, department: e.target.value })}
                    />
                  </div>
                  <div className="grid gap-2">
                    <Label htmlFor="type">Type</Label>
                    <Select
                      value={editingJob.type}
                      onValueChange={(value) => setEditingJob({ ...editingJob, type: value })}
                    >
                      <SelectTrigger>
                        <SelectValue />
                      </SelectTrigger>
                      <SelectContent>
                        <SelectItem value="Full-time">Full-time</SelectItem>
                        <SelectItem value="Part-time">Part-time</SelectItem>
                        <SelectItem value="Contract">Contract</SelectItem>
                        <SelectItem value="Internship">Internship</SelectItem>
                      </SelectContent>
                    </Select>
                  </div>
                </div>
                <div className="grid grid-cols-2 gap-4">
                  <div className="grid gap-2">
                    <Label htmlFor="location">Location</Label>
                    <Input
                      id="location"
                      value={editingJob.location}
                      onChange={(e) => setEditingJob({ ...editingJob, location: e.target.value })}
                    />
                  </div>
                  <div className="grid gap-2">
                    <Label htmlFor="salary">Salary Range (€)</Label>
                    <div className="flex items-center gap-2">
                      <span className="text-gray-500">€</span>
                      <Input
                        id="salary"
                        value={editingJob.salary}
                        onChange={(e) => setEditingJob({ ...editingJob, salary: formatSalaryInput(e.target.value) })}
                      />
                    </div>
                  </div>
                </div>
                <div className="grid gap-2">
                  <Label htmlFor="description">Description</Label>
                  <Textarea
                    id="description"
                    value={editingJob.description}
                    onChange={(e) => setEditingJob({ ...editingJob, description: e.target.value })}
                    rows={4}
                  />
                </div>
                <div className="grid gap-2">
                  <Label htmlFor="requirements">Requirements (paste any format)</Label>
                  <Textarea
                    id="requirements"
                    value={editingJob.requirements.join("\n")}
                    onChange={(e) => setEditingJob({ 
                      ...editingJob, 
                      requirements: e.target.value.split("\n").filter(r => r.trim()) 
                    })}
                    rows={5}
                  />
                </div>
                <div className="grid gap-2">
                  <Label htmlFor="status">Status</Label>
                  <Select
                    value={editingJob.status}
                    onValueChange={(value: "active" | "hidden" | "closed") => 
                      setEditingJob({ 
                        ...editingJob, 
                        status: value,
                        visibleToApplicants: value === "active"
                      })
                    }
                  >
                    <SelectTrigger>
                      <SelectValue />
                    </SelectTrigger>
                    <SelectContent>
                      <SelectItem value="active">Active</SelectItem>
                      <SelectItem value="hidden">Hidden</SelectItem>
                      <SelectItem value="closed">Closed</SelectItem>
                    </SelectContent>
                  </Select>
                </div>
                <div className="flex items-center justify-between p-4 border rounded-lg">
                  <div>
                    <Label>Visible to Applicants</Label>
                    <p className="text-sm text-gray-500">Show this job on the applicant portal</p>
                  </div>
                  <Switch
                    checked={editingJob.visibleToApplicants}
                    onCheckedChange={(checked) => 
                      setEditingJob({ 
                        ...editingJob, 
                        visibleToApplicants: checked,
                        status: checked ? "active" : "hidden"
                      })
                    }
                  />
                </div>
              </div>
            )}
            <DialogFooter>
              <Button variant="outline" onClick={() => setIsEditDialogOpen(false)}>
                Cancel
              </Button>
              <Button onClick={saveEditedJob}>Save Changes</Button>
            </DialogFooter>
          </DialogContent>
        </Dialog>

        {/* Delete Confirmation Dialog */}
        <AlertDialog open={isDeleteDialogOpen} onOpenChange={setIsDeleteDialogOpen}>
          <AlertDialogContent>
            <AlertDialogHeader>
              <AlertDialogTitle>Are you sure?</AlertDialogTitle>
              <AlertDialogDescription>
                This action cannot be undone. This will permanently delete the job posting
                and remove all associated applicant data.
              </AlertDialogDescription>
            </AlertDialogHeader>
            <AlertDialogFooter>
              <AlertDialogCancel>Cancel</AlertDialogCancel>
              <AlertDialogAction onClick={deleteJob} className="bg-red-500 hover:bg-red-600">
                Delete
              </AlertDialogAction>
            </AlertDialogFooter>
          </AlertDialogContent>
        </AlertDialog>

        {/* CV Viewing Dialog */}
        <Dialog open={isViewCVDialogOpen} onOpenChange={setIsViewCVDialogOpen}>
          <DialogContent className="sm:max-w-[90vw] max-w-[95vw] w-[90vw] h-[90vh] max-h-[90vh] flex flex-col">
            <DialogHeader className="flex-shrink-0">
              <DialogTitle>Resume - {selectedApplicant?.name}</DialogTitle>
              <DialogDescription>
                Viewing resume for {selectedJob?.title} application
              </DialogDescription>
            </DialogHeader>
            <div className="flex-1 min-h-0 py-2">
              <div className="border rounded-lg bg-gray-100 h-full w-full overflow-hidden">
                {selectedApplicant?.resume && selectedApplicant.resume !== '#' ? (
                  <iframe
                    src={getResumeUrl(selectedApplicant.resume)}
                    className="w-full h-full"
                    title={`Resume - ${selectedApplicant.name}`}
                    style={{ border: 'none' }}
                  />
                ) : (
                  <div className="text-center text-gray-500 py-12">
                    <FileText size={64} className="mx-auto mb-4 opacity-50" />
                    <p className="text-lg mb-2">No Resume Available</p>
                    <p className="text-sm">Resume file has not been uploaded for this applicant.</p>
                  </div>
                )}
              </div>
            </div>
            <DialogFooter className="flex-shrink-0">
              <Button variant="outline" onClick={() => setIsViewCVDialogOpen(false)}>
                Close
              </Button>
              <Button onClick={handleDownloadCV} disabled={!selectedApplicant?.resume || selectedApplicant.resume === '#'}>
                <Download size={16} className="mr-2" />
                Download Resume
              </Button>
            </DialogFooter>
          </DialogContent>
        </Dialog>

        {/* Notes Dialog */}
        <Dialog open={isNotesDialogOpen} onOpenChange={setIsNotesDialogOpen}>
          <DialogContent className="max-w-2xl">
            <DialogHeader>
              <DialogTitle>HR Notes - {selectedApplicant?.name}</DialogTitle>
              <DialogDescription>
                Add or edit notes about this applicant for internal reference
              </DialogDescription>
            </DialogHeader>
            <div className="py-4">
              <Label htmlFor="notes" className="mb-2">Notes</Label>
              <Textarea
                id="notes"
                value={currentNotes}
                onChange={(e) => setCurrentNotes(e.target.value)}
                placeholder="Add notes about the candidate, interview feedback, concerns, or next steps..."
                rows={10}
                className="resize-none"
              />
            </div>
            <DialogFooter>
              <div className="flex justify-between w-full">
                <Button 
                  variant="destructive" 
                  onClick={handleDeleteNotes}
                  disabled={!currentNotes || currentNotes.trim() === ""}
                >
                  <Trash2 size={16} className="mr-2" />
                  Delete Notes
                </Button>
                <div className="flex gap-2">
                  <Button variant="outline" onClick={() => setIsNotesDialogOpen(false)}>
                    Cancel
                  </Button>
                  <Button onClick={handleSaveNotes}>
                    Save Notes
                  </Button>
                </div>
              </div>
            </DialogFooter>
          </DialogContent>
        </Dialog>
      </div>
    </div>
  );
}
