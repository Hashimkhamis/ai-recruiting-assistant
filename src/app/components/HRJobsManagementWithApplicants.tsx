import { useState } from "react";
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
  XCircle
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
import { toast } from "sonner";
import { MultiSelectSkills } from "./MultiSelectSkills";

interface Applicant {
  id: string;
  name: string;
  email: string;
  phone: string;
  appliedDate: string;
  status: "new" | "reviewing" | "interview" | "offer" | "rejected" | "hired";
  resumeUrl: string;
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
}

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
      resumeUrl: "#",
      coverLetter: "I am excited to apply for the Senior Frontend Developer position. With over 6 years of experience in React and TypeScript, I've led multiple projects that improved user experience and performance. My passion for clean code and modern web technologies aligns perfectly with your team's goals.",
      experience: "6 years",
      education: "BS Computer Science, Stanford University",
      skills: ["React", "TypeScript", "Next.js", "Tailwind CSS", "GraphQL", "Jest"],
      linkedin: "linkedin.com/in/sarahchen",
      portfolio: "sarahchen.dev",
      currentCompany: "Tech Innovations Inc.",
      expectedSalary: "$145,000",
      noticePeriod: "2 weeks",
      location: "San Francisco, CA"
    },
    {
      id: "a2",
      name: "Michael Rodriguez",
      email: "m.rodriguez@email.com",
      phone: "+1 (555) 234-5678",
      appliedDate: "2026-01-07",
      status: "reviewing",
      resumeUrl: "#",
      coverLetter: "As a frontend developer with a strong focus on performance optimization and accessibility, I believe I would be a great fit for this role. I've consistently delivered high-quality applications that users love.",
      experience: "5 years",
      education: "MS Software Engineering, MIT",
      skills: ["React", "Vue.js", "TypeScript", "CSS", "WebGL", "Node.js"],
      linkedin: "linkedin.com/in/mrodriguez",
      portfolio: "michaelr.io",
      currentCompany: "Digital Solutions",
      expectedSalary: "$140,000",
      noticePeriod: "1 month",
      location: "Remote"
    },
    {
      id: "a3",
      name: "Emily Watson",
      email: "emily.w@email.com",
      phone: "+1 (555) 345-6789",
      appliedDate: "2026-01-06",
      status: "new",
      resumeUrl: "#",
      coverLetter: "I'm passionate about creating beautiful, accessible user interfaces. My experience with modern frontend frameworks and design systems would allow me to contribute immediately to your team.",
      experience: "7 years",
      education: "BA Computer Science, UC Berkeley",
      skills: ["React", "TypeScript", "Redux", "Styled Components", "Figma", "Storybook"],
      linkedin: "linkedin.com/in/emilywatson",
      portfolio: "emilywatson.com",
      currentCompany: "Creative Tech",
      expectedSalary: "$150,000",
      noticePeriod: "3 weeks",
      location: "San Francisco, CA"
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
      resumeUrl: "#",
      coverLetter: "With 4 years of product management experience at leading tech companies, I've successfully launched products that have impacted millions of users. I'm excited about the opportunity to drive product strategy at your company.",
      experience: "4 years",
      education: "MBA, Harvard Business School",
      skills: ["Product Strategy", "Agile", "Data Analysis", "User Research", "Roadmapping", "Stakeholder Management"],
      linkedin: "linkedin.com/in/davidkim",
      portfolio: "davidkim.pm",
      currentCompany: "Global Tech Corp",
      expectedSalary: "$135,000",
      noticePeriod: "1 month",
      location: "Remote"
    },
    {
      id: "a5",
      name: "Jessica Martinez",
      email: "j.martinez@email.com",
      phone: "+1 (555) 567-8901",
      appliedDate: "2026-01-05",
      status: "offer",
      resumeUrl: "#",
      coverLetter: "I bring a unique combination of technical background and product thinking. Having worked as an engineer before transitioning to product management, I can effectively bridge the gap between technical teams and business stakeholders.",
      experience: "5 years",
      education: "BS Computer Engineering, Georgia Tech",
      skills: ["Product Development", "Technical Strategy", "SQL", "A/B Testing", "Customer Development"],
      linkedin: "linkedin.com/in/jessicamartinez",
      portfolio: "",
      currentCompany: "Innovation Labs",
      expectedSalary: "$140,000",
      noticePeriod: "2 weeks",
      location: "Remote"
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
      resumeUrl: "#",
      coverLetter: "I'm a UX designer with a passion for creating intuitive, user-centered experiences. My background in psychology helps me understand user behavior and design solutions that truly meet their needs.",
      experience: "5 years",
      education: "MFA Interaction Design, Parsons",
      skills: ["Figma", "User Research", "Prototyping", "Design Systems", "Usability Testing", "Adobe Creative Suite"],
      linkedin: "linkedin.com/in/alexthompson",
      portfolio: "alexthompson.design",
      currentCompany: "Design Studio",
      expectedSalary: "$110,000",
      noticePeriod: "2 weeks",
      location: "New York, NY"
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
    salary: "$120,000 - $160,000",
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
    salary: "$110,000 - $145,000",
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
    salary: "$90,000 - $125,000",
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
    salary: "$75,000 - $100,000",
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
    salary: "$60,000 - $80,000",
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
    salary: "$115,000 - $150,000",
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
  const [jobs, setJobs] = useState<JobPosting[]>(initialJobs);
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
    return applicantsData[jobId] || [];
  };

  // Filter applicants with skills (AND logic - must have ALL selected skills)
  const filteredApplicants = selectedJob 
    ? getApplicantsForJob(selectedJob.id).filter(applicant => {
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
      })
    : [];

  // Match all skills handler
  const handleMatchAll = () => {
    if (selectedJob?.suggestedSkills) {
      setSelectedSkillsFilter(selectedJob.suggestedSkills);
    }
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
    setJobs(jobs.map(job => {
      if (job.id === jobId) {
        const newVisibility = !job.visibleToApplicants;
        toast.success(
          newVisibility 
            ? `${job.title} is now visible to applicants` 
            : `${job.title} is now hidden from applicants`
        );
        return {
          ...job,
          visibleToApplicants: newVisibility,
          status: newVisibility ? "active" : "hidden"
        };
      }
      return job;
    }));
  };

  // Delete job
  const deleteJob = () => {
    if (deletingJobId) {
      const job = jobs.find(j => j.id === deletingJobId);
      setJobs(jobs.filter(j => j.id !== deletingJobId));
      toast.success(`${job?.title} has been deleted`);
      setIsDeleteDialogOpen(false);
      setDeletingJobId(null);
    }
  };

  // Save edited job
  const saveEditedJob = () => {
    if (editingJob) {
      setJobs(jobs.map(job => job.id === editingJob.id ? editingJob : job));
      toast.success(`${editingJob.title} has been updated`);
      setIsEditDialogOpen(false);
      setEditingJob(null);
    }
  };

  // Create new job
  const createNewJob = () => {
    if (!newJob.title || !newJob.department || !newJob.location) {
      toast.error("Please fill in all required fields");
      return;
    }

    const jobToCreate: JobPosting = {
      id: String(Date.now()),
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

    setJobs([jobToCreate, ...jobs]);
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
      applicantsData[selectedJob.id] = applicantsData[selectedJob.id].map(app =>
        app.id === applicantId ? { ...app, status: newStatus } : app
      );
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
                  <DropdownMenuTrigger className="w-48 inline-flex items-center justify-center gap-2 whitespace-nowrap rounded-md text-sm font-medium ring-offset-white transition-colors focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-gray-950 focus-visible:ring-offset-2 disabled:pointer-events-none disabled:opacity-50 bg-gray-900 text-gray-50 hover:bg-gray-900/90 h-10 px-4 py-2">
                    <Mail size={16} />
                    Send Email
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

              {/* Additional Info */}
              <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
                <div className="p-4 border rounded-lg">
                  <p className="text-sm text-gray-600 mb-1">Expected Salary</p>
                  <p className="font-medium">{selectedApplicant.expectedSalary}</p>
                </div>
                <div className="p-4 border rounded-lg">
                  <p className="text-sm text-gray-600 mb-1">Notice Period</p>
                  <p className="font-medium">{selectedApplicant.noticePeriod}</p>
                </div>
              </div>

              {/* Links */}
              <div>
                <h3 className="text-lg mb-3">Links</h3>
                <div className="flex flex-wrap gap-3">
                  <Button variant="outline" asChild>
                    <a href={`https://${selectedApplicant.linkedin}`} target="_blank" rel="noopener noreferrer">
                      <ExternalLink size={16} className="mr-2" />
                      LinkedIn
                    </a>
                  </Button>
                  {selectedApplicant.portfolio && (
                    <Button variant="outline" asChild>
                      <a href={`https://${selectedApplicant.portfolio}`} target="_blank" rel="noopener noreferrer">
                        <ExternalLink size={16} className="mr-2" />
                        Portfolio
                      </a>
                    </Button>
                  )}
                  <Button variant="outline">
                    <Download size={16} className="mr-2" />
                    Download Resume
                  </Button>
                </div>
              </div>
            </div>
          </div>
        </div>
      </div>
    );
  }

  // Render applicants list for selected job
  if (selectedJob) {
    return (
      <div className="min-h-screen bg-gray-50 p-8">
        <div className="max-w-7xl mx-auto">
          <Button 
            variant="ghost" 
            onClick={backToJobsList}
            className="mb-6"
          >
            <ArrowLeft size={20} className="mr-2" />
            Back to Jobs
          </Button>

          {/* Job Header with Full Information */}
          <div className="bg-white p-6 rounded-lg border border-gray-200 mb-6">
            <div className="flex items-start justify-between mb-4">
              <div>
                <h1 className="text-3xl mb-2">{selectedJob.title}</h1>
                <div className="flex items-center gap-4 text-gray-600 mb-4">
                  <div className="flex items-center gap-1">
                    <Building size={16} />
                    {selectedJob.department}
                  </div>
                  <div className="flex items-center gap-1">
                    <MapPin size={16} />
                    {selectedJob.location}
                  </div>
                  <div className="flex items-center gap-1">
                    <Briefcase size={16} />
                    {selectedJob.type}
                  </div>
                  <div className="flex items-center gap-1">
                    <Users size={16} />
                    {getApplicantsForJob(selectedJob.id).length} Applicants
                  </div>
                </div>
              </div>
              <Badge 
                variant={
                  selectedJob.status === "active" ? "default" : 
                  selectedJob.status === "hidden" ? "secondary" : 
                  "outline"
                }
              >
                {selectedJob.status}
              </Badge>
            </div>

            <Separator className="my-4" />

            {/* Job Details */}
            <div className="grid grid-cols-1 md:grid-cols-2 gap-6">
              <div>
                <h3 className="font-semibold mb-2">Description</h3>
                <p className="text-gray-700">{selectedJob.description}</p>
              </div>
              <div>
                <h3 className="font-semibold mb-2">Salary Range</h3>
                <p className="text-gray-700">{selectedJob.salary}</p>
                <h3 className="font-semibold mb-2 mt-4">Posted Date</h3>
                <p className="text-gray-700">{new Date(selectedJob.postedDate).toLocaleDateString()}</p>
              </div>
            </div>

            {selectedJob.requirements.length > 0 && (
              <>
                <Separator className="my-4" />
                <div>
                  <h3 className="font-semibold mb-2">Requirements</h3>
                  <ul className="list-disc list-inside space-y-1">
                    {selectedJob.requirements.map((req, idx) => (
                      <li key={idx} className="text-gray-700">{req}</li>
                    ))}
                  </ul>
                </div>
              </>
            )}
          </div>

          {/* Applicants Filters */}
          <div className="bg-white p-6 rounded-lg border border-gray-200 mb-6">
            <div className="flex flex-col gap-4">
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
              
              {/* Skills Filter */}
              <div>
                <div className="flex items-center justify-between mb-2">
                  <div className="flex items-center gap-2">
                    <Sparkles size={16} className="text-purple-500" />
                    <Label className="text-sm">Preferred skills</Label>
                  </div>
                  {selectedJob.suggestedSkills && selectedJob.suggestedSkills.length > 0 && (
                    <Button
                      variant="outline"
                      size="sm"
                      onClick={handleMatchAll}
                    >
                      Match all
                    </Button>
                  )}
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
                  <TableHead className="text-right">Actions</TableHead>
                </TableRow>
              </TableHeader>
              <TableBody>
                {filteredApplicants.length === 0 ? (
                  <TableRow>
                    <TableCell colSpan={9} className="text-center py-8 text-gray-500">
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
                      <TableCell>
                        <div className="flex items-center justify-end gap-2">
                          <Button
                            variant="ghost"
                            size="sm"
                            onClick={(e) => {
                              e.stopPropagation();
                              setSelectedApplicant(applicant);
                            }}
                          >
                            <Eye size={16} />
                          </Button>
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
                    No jobs found matching your filters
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
                  <Label htmlFor="new-salary">Salary Range</Label>
                  <Input
                    id="new-salary"
                    value={newJob.salary}
                    onChange={(e) => setNewJob({ ...newJob, salary: e.target.value })}
                    placeholder="e.g. $120,000 - $160,000"
                  />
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
                <Label htmlFor="new-requirements">Requirements (comma-separated)</Label>
                <Textarea
                  id="new-requirements"
                  value={newJob.requirements?.join(", ")}
                  onChange={(e) => setNewJob({ 
                    ...newJob, 
                    requirements: e.target.value.split(",").map(r => r.trim()).filter(r => r) 
                  })}
                  placeholder="e.g. 5+ years experience, Bachelor's degree, Strong communication skills"
                  rows={3}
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
                    <Label htmlFor="salary">Salary Range</Label>
                    <Input
                      id="salary"
                      value={editingJob.salary}
                      onChange={(e) => setEditingJob({ ...editingJob, salary: e.target.value })}
                    />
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
                  <Label htmlFor="requirements">Requirements (comma-separated)</Label>
                  <Textarea
                    id="requirements"
                    value={editingJob.requirements.join(", ")}
                    onChange={(e) => setEditingJob({ 
                      ...editingJob, 
                      requirements: e.target.value.split(",").map(r => r.trim()) 
                    })}
                    rows={3}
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
      </div>
    </div>
  );
}
