import { useState, ChangeEvent, KeyboardEvent } from "react";
import {
  Search,
  MapPin,
  Briefcase,
  Building,
  Euro,
  Calendar,
  Upload,
  User,
  GraduationCap,
  FileText,
  ExternalLink,
  X,
  CheckCircle2,
  ArrowRight,
  Globe,
  Check,
  ChevronsUpDown
} from "lucide-react";
import { Button } from "./ui/button";
import { Input } from "./ui/input";
import { Badge } from "./ui/badge";
import { Card, CardContent } from "./ui/card";
import { Label } from "./ui/label";
import { Textarea } from "./ui/textarea";
import {
  Select,
  SelectContent,
  SelectItem,
  SelectTrigger,
  SelectValue,
} from "./ui/select";
import {
  Dialog,
  DialogContent,
  DialogDescription,
  DialogFooter,
  DialogHeader,
  DialogTitle,
} from "./ui/dialog";
import { Separator } from "./ui/separator";
import { ScrollArea } from "./ui/scroll-area";
import { toast } from "sonner";
import { useJobs } from "../context/JobsContext";
import type { Language, LanguageProficiency } from "../context/JobsContext";
import { Command, CommandEmpty, CommandGroup, CommandInput, CommandItem, CommandList } from "./ui/command";
import { Popover, PopoverContent, PopoverTrigger } from "./ui/popover";
import { LANGUAGE_CODES, getLanguageLabel } from "../lib/languages";
import { DE_CITIES } from "../lib/de_cities";

// API Base URL
const API_BASE_URL = import.meta.env.VITE_API_BASE_URL || "http://localhost:8001";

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

interface ApplicationFormData {
  name: string;
  email: string;
  phone: string;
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
  resumeFile?: File;
  languages: Language[];
}

export function ApplicantJobsView() {
  const { jobs, addApplication } = useJobs();
  
  // Initial search state
  const [hasSearched, setHasSearched] = useState(false);
  const [initialPosition, setInitialPosition] = useState("");
  const [initialLocation, setInitialLocation] = useState("");
  
  // Job browsing state
  const [searchTerm, setSearchTerm] = useState("");
  const [locationFilter, setLocationFilter] = useState("");
  const [departmentFilter, setDepartmentFilter] = useState("");
  const [selectedJobId, setSelectedJobId] = useState<string | null>(null);
  const [isApplyDialogOpen, setIsApplyDialogOpen] = useState(false);
  const [isSuccessDialogOpen, setIsSuccessDialogOpen] = useState(false);
  const [submittedJobTitle, setSubmittedJobTitle] = useState("");
  const [skillInput, setSkillInput] = useState("");
  const [selectedLangCode, setSelectedLangCode] = useState<string | null>(null);
  const [langPickerOpen, setLangPickerOpen] = useState(false);
  const [locationPickerOpen, setLocationPickerOpen] = useState(false);
  const [languageProficiency, setLanguageProficiency] = useState<LanguageProficiency>("B2");
  const [applicationForm, setApplicationForm] = useState<ApplicationFormData>({
    name: "",
    email: "",
    phone: "",
    coverLetter: "",
    experience: "",
    education: "",
    skills: [],
    linkedin: "",
    portfolio: "",
    currentCompany: "",
    expectedSalary: "",
    noticePeriod: "",
    location: "",
    languages: [],
  });

  // Filter only visible jobs
  const visibleJobs = jobs.filter(job => job.visibleToApplicants);

  // Apply filters
  const filteredJobs = visibleJobs.filter(job => {
    const matchesSearch = 
      searchTerm === "" ||
      job.title.toLowerCase().includes(searchTerm.toLowerCase()) ||
      job.description.toLowerCase().includes(searchTerm.toLowerCase()) ||
      job.department.toLowerCase().includes(searchTerm.toLowerCase());
    
    const matchesLocation = 
      locationFilter === "" ||
      job.location.toLowerCase().includes(locationFilter.toLowerCase());
    
    const matchesDepartment = 
      departmentFilter === "" ||
      job.department.toLowerCase().includes(departmentFilter.toLowerCase());

    return matchesSearch && matchesLocation && matchesDepartment;
  });

  const selectedJob = filteredJobs.find(job => job.id === selectedJobId);

  const handleInitialSearch = () => {
    setSearchTerm(initialPosition);
    setLocationFilter(initialLocation);
    setHasSearched(true);
  };

  const handleKeyPress = (e: KeyboardEvent<HTMLInputElement>) => {
    if (e.key === "Enter") {
      handleInitialSearch();
    }
  };

  const viewAllJobs = () => {
    setInitialPosition("");
    setInitialLocation("");
    setSearchTerm("");
    setLocationFilter("");
    setDepartmentFilter("");
    setHasSearched(true);
  };

  const openApplyDialog = (jobId: string) => {
    setSelectedJobId(jobId);
    setIsApplyDialogOpen(true);
    // Reset form
    setApplicationForm({
      name: "",
      email: "",
      phone: "",
      coverLetter: "",
      experience: "",
      education: "",
      skills: [],
      linkedin: "",
      portfolio: "",
      currentCompany: "",
      expectedSalary: "",
      noticePeriod: "",
      location: "",
      languages: [],
    });
  };

  const addSkill = () => {
    if (skillInput.trim() && !applicationForm.skills.includes(skillInput.trim())) {
      setApplicationForm({
        ...applicationForm,
        skills: [...applicationForm.skills, skillInput.trim()]
      });
      setSkillInput("");
    }
  };

  const removeSkill = (skillToRemove: string) => {
    setApplicationForm({
      ...applicationForm,
      skills: applicationForm.skills.filter(skill => skill !== skillToRemove)
    });
  };

  const handleSkillKeyDown = (e: KeyboardEvent<HTMLInputElement>) => {
    if (e.key === "Enter") {
      e.preventDefault();
      addSkill();
    }
  };

  const addLanguage = () => {
    if (selectedLangCode) {
      const languageExists = applicationForm.languages.some(
        lang => lang.language === selectedLangCode
      );
      
      if (languageExists) {
        toast.error("This language has already been added");
        return;
      }

      setApplicationForm({
        ...applicationForm,
        languages: [...applicationForm.languages, { language: selectedLangCode, proficiency: languageProficiency }]
      });
      setSelectedLangCode(null);
      setLanguageProficiency("B2");
    }
  };

  const removeLanguage = (languageToRemove: string) => {
    setApplicationForm({
      ...applicationForm,
      languages: applicationForm.languages.filter(lang => lang.language !== languageToRemove)
    });
  };

  const getProficiencyLabel = (proficiency: LanguageProficiency): string => {
    const labels: Record<LanguageProficiency, string> = {
      "A1": "A1 – Beginner",
      "A2": "A2 – Elementary",
      "B1": "B1 – Intermediate",
      "B2": "B2 – Upper-Intermediate",
      "C1": "C1 – Advanced",
      "C2": "C2 – Proficient / Native-like"
    };
    return labels[proficiency];
  };

  const handleSubmitApplication = async () => {
    // Validate required fields
    if (!applicationForm.name || !applicationForm.email || !applicationForm.phone) {
      toast.error("Please fill in all required fields");
      return;
    }

    // Email validation
    const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
    if (!emailRegex.test(applicationForm.email)) {
      toast.error("Please enter a valid email address");
      return;
    }

    if (!applicationForm.resumeFile) {
      toast.error("Please upload your resume");
      return;
    }

    if (!selectedJob) return;

    // Submit to backend API
    try {
      const formData = new FormData();
      formData.append("name", applicationForm.name);
      formData.append("email", applicationForm.email);
      formData.append("phone", applicationForm.phone);
      formData.append("coverLetter", applicationForm.coverLetter);
      formData.append("experience", applicationForm.experience);
      formData.append("education", applicationForm.education);
      formData.append("skills", applicationForm.skills.join(","));
      formData.append("location", applicationForm.location);
      formData.append("linkedin", applicationForm.linkedin || "");
      formData.append("portfolio", applicationForm.portfolio || "");
      formData.append("currentCompany", applicationForm.currentCompany || "");
      formData.append("expectedSalary", applicationForm.expectedSalary || "");
      formData.append("noticePeriod", applicationForm.noticePeriod || "");
      formData.append("languages", JSON.stringify(applicationForm.languages));
      formData.append("resume", applicationForm.resumeFile);

      const response = await fetch(`${API_BASE_URL}/api/jobs/${selectedJob.id}/apply`, {
        method: "POST",
        body: formData,
      });

      if (!response.ok) {
        const error = await response.json();
        throw new Error(error.detail || "Failed to submit application");
      }

      const result = await response.json();
      
      // Also add to local context for immediate UI update
      const newApplicant = {
        id: result.applicantId,
        name: applicationForm.name,
        email: applicationForm.email,
        phone: applicationForm.phone,
        status: "new" as const,
        appliedDate: new Date().toISOString().split('T')[0],
        resume: result.resume || applicationForm.resumeFile.name, // Use UUID filename from backend
        coverLetter: applicationForm.coverLetter,
        experience: applicationForm.experience,
        education: applicationForm.education,
        skills: applicationForm.skills,
        location: applicationForm.location,
        linkedin: applicationForm.linkedin,
        portfolio: applicationForm.portfolio,
        currentCompany: applicationForm.currentCompany,
        expectedSalary: applicationForm.expectedSalary,
        noticePeriod: applicationForm.noticePeriod,
        languages: applicationForm.languages,
        aiScore: result.aiScore, // Include AI score from backend
      };
      addApplication(selectedJob.id, newApplicant);

      // Store job title and show success dialog
      setSubmittedJobTitle(selectedJob.title);
      setIsApplyDialogOpen(false);
      setIsSuccessDialogOpen(true);
      
      // Reset form
      setApplicationForm({
        name: "",
        email: "",
        phone: "",
        coverLetter: "",
        experience: "",
        education: "",
        skills: [],
        linkedin: "",
        portfolio: "",
        currentCompany: "",
        expectedSalary: "",
        noticePeriod: "",
        location: "",
        languages: [],
      });
    } catch (error) {
      console.error("Application error:", error);
      toast.error(error instanceof Error ? error.message : "Failed to submit application. Please try again.");
    }
  };

  const handleFileUpload = (e: ChangeEvent<HTMLInputElement>) => {
    const file = e.target.files?.[0];
    if (file) {
      if (file.size > 5 * 1024 * 1024) {
        toast.error("File size must be less than 5MB");
        return;
      }
      setApplicationForm({
        ...applicationForm,
        resumeFile: file
      });
      toast.success("Resume uploaded successfully");
    }
  };

  // Initial Search View
  if (!hasSearched) {
    return (
      <div className="min-h-screen bg-gradient-to-br from-blue-50 to-indigo-100 flex items-center justify-center px-4">
        <Card className="w-full max-w-3xl p-8 shadow-xl">
          <div className="text-center mb-8">
            <h1 className="text-4xl mb-3">Find Your Dream Job</h1>
            <p className="text-gray-600 text-lg">Search thousands of opportunities</p>
          </div>

          <div className="space-y-4">
            <div>
              <Label htmlFor="position" className="text-base mb-2 block">What position are you looking for?</Label>
              <div className="relative">
                <Briefcase className="absolute left-3 top-1/2 transform -translate-y-1/2 text-gray-400" size={20} />
                <Input
                  id="position"
                  placeholder="Job title, keywords, or company"
                  value={initialPosition}
                  onChange={(e) => setInitialPosition(e.target.value)}
                  onKeyDown={handleKeyPress}
                  className="pl-10 h-14 text-base"
                />
              </div>
            </div>

            <div>
              <Label htmlFor="location" className="text-base mb-2 block">Where?</Label>
              <div className="relative">
                <MapPin className="absolute left-3 top-1/2 transform -translate-y-1/2 text-gray-400" size={20} />
                <Input
                  id="location"
                  placeholder="City, state, or country"
                  value={initialLocation}
                  onChange={(e) => setInitialLocation(e.target.value)}
                  onKeyDown={handleKeyPress}
                  className="pl-10 h-14 text-base"
                />
              </div>
            </div>

            <Button 
              onClick={handleInitialSearch} 
              className="w-full h-14 text-base"
              size="lg"
            >
              <Search size={20} className="mr-2" />
              Search Jobs
            </Button>

            <div className="text-center">
              <Button variant="link" onClick={viewAllJobs}>
                Or browse all available positions
              </Button>
            </div>
          </div>

          <div className="mt-8 pt-8 border-t text-center text-gray-600">
            <p className="mb-2">🎯 {visibleJobs.length} open positions</p>
            <p>Join our team and make an impact</p>
          </div>
        </Card>
      </div>
    );
  }

  // Main Jobs View - Split Layout
  return (
    <div className="min-h-screen bg-gray-50">
      {/* Header with Search */}
      <div className="bg-white border-b sticky top-0 z-10">
        <div className="max-w-7xl mx-auto px-6 py-4">
          <div className="flex flex-col md:flex-row gap-3">
            <div className="flex-1 relative">
              <Search className="absolute left-3 top-1/2 transform -translate-y-1/2 text-gray-400" size={18} />
              <Input
                placeholder="Search job titles, keywords..."
                value={searchTerm}
                onChange={(e) => setSearchTerm(e.target.value)}
                className="pl-10"
              />
            </div>
            <div className="relative md:w-64">
              <MapPin className="absolute left-3 top-1/2 transform -translate-y-1/2 text-gray-400" size={18} />
              <Input
                placeholder="Location..."
                value={locationFilter}
                onChange={(e) => setLocationFilter(e.target.value)}
                className="pl-10"
              />
            </div>
            <div className="relative md:w-48">
              <Building className="absolute left-3 top-1/2 transform -translate-y-1/2 text-gray-400" size={18} />
              <Input
                placeholder="Department..."
                value={departmentFilter}
                onChange={(e) => setDepartmentFilter(e.target.value)}
                className="pl-10"
              />
            </div>
          </div>
        </div>
      </div>

      {/* Split Layout */}
      <div className="max-w-7xl mx-auto flex h-[calc(100vh-88px)]">
        {/* Left Side - Jobs List */}
        <div className="w-96 border-r bg-white">
          <div className="p-4 border-b bg-gray-50">
            <p className="text-sm text-gray-600">
              {filteredJobs.length} {filteredJobs.length === 1 ? 'job' : 'jobs'} found
            </p>
          </div>
          
          <ScrollArea className="h-[calc(100vh-148px)]">
            {filteredJobs.length === 0 ? (
              <div className="p-8 text-center">
                <div className="mb-4">
                  <Search size={48} className="mx-auto text-gray-300" />
                </div>
                <h3 className="text-lg font-semibold mb-2">No jobs found</h3>
                <p className="text-gray-600 mb-4">
                  We couldn't find any jobs matching your search criteria.
                </p>
                <Button onClick={viewAllJobs} variant="outline">
                  <ArrowRight size={16} className="mr-2" />
                  View All Positions
                </Button>
              </div>
            ) : (
              <div>
                {filteredJobs.map((job) => (
                  <div
                    key={job.id}
                    onClick={() => setSelectedJobId(job.id)}
                    className={`p-4 border-b cursor-pointer transition-colors hover:bg-gray-50 ${
                      selectedJobId === job.id ? 'bg-blue-50 border-l-4 border-l-blue-600' : ''
                    }`}
                  >
                    <h3 className="font-semibold mb-1 text-blue-600 hover:underline">
                      {job.title}
                    </h3>
                    <p className="text-sm text-gray-600 mb-2">{job.department}</p>
                    <div className="flex items-center gap-3 text-xs text-gray-500 mb-2">
                      <span className="flex items-center gap-1">
                        <MapPin size={12} />
                        {job.location}
                      </span>
                      <span className="flex items-center gap-1">
                        <Briefcase size={12} />
                        {job.type}
                      </span>
                    </div>
                    <div className="flex items-center justify-between">
                      <span className="text-sm font-medium text-green-600">€{job.salary.replace(/[$€£]/g, '').trim()}</span>
                      <span className="text-xs text-gray-400">
                        {new Date(job.postedDate).toLocaleDateString()}
                      </span>
                    </div>
                  </div>
                ))}
              </div>
            )}
          </ScrollArea>
        </div>

        {/* Right Side - Job Details */}
        <div className="flex-1 bg-white">
          {selectedJob ? (
            <ScrollArea className="h-full">
              <div className="p-8 max-w-4xl">
                {/* Job Header */}
                <div className="mb-6">
                  <h1 className="text-3xl mb-3">{selectedJob.title}</h1>
                  <div className="flex flex-wrap gap-4 text-gray-600 mb-4">
                    <div className="flex items-center gap-2">
                      <Building size={18} />
                      {selectedJob.department}
                    </div>
                    <div className="flex items-center gap-2">
                      <MapPin size={18} />
                      {selectedJob.location}
                    </div>
                    <div className="flex items-center gap-2">
                      <Briefcase size={18} />
                      {selectedJob.type}
                    </div>
                    <div className="flex items-center gap-2">
                      <Euro size={18} />
                      {selectedJob.salary.replace(/[$€£]/g, '').trim()}
                    </div>
                  </div>
                  <div className="flex items-center gap-2 text-sm text-gray-500">
                    <Calendar size={16} />
                    Posted {new Date(selectedJob.postedDate).toLocaleDateString()}
                  </div>
                </div>

                <div className="mb-6">
                  <Button 
                    onClick={() => openApplyDialog(selectedJob.id)}
                    size="lg"
                    className="w-full md:w-auto"
                  >
                    <CheckCircle2 size={18} className="mr-2" />
                    Apply for this position
                  </Button>
                </div>

                <Separator className="my-6" />

                {/* Job Description */}
                <div className="mb-6">
                  <h2 className="text-xl font-semibold mb-3">Job Description</h2>
                  <div className="text-gray-700 whitespace-pre-line leading-relaxed">
                    {selectedJob.description}
                  </div>
                </div>

                <Separator className="my-6" />

                {/* Requirements */}
                <div className="mb-6">
                  <h2 className="text-xl font-semibold mb-3">Requirements</h2>
                  <ul className="space-y-2">
                    {selectedJob.requirements.map((req, idx) => (
                      <li key={idx} className="flex items-start gap-2">
                        <CheckCircle2 size={18} className="text-green-600 mt-0.5 flex-shrink-0" />
                        <span className="text-gray-700">{req}</span>
                      </li>
                    ))}
                  </ul>
                </div>

                {/* Preferred Skills */}
                {selectedJob.suggestedSkills && selectedJob.suggestedSkills.length > 0 && (
                  <>
                    <Separator className="my-6" />
                    <div className="mb-6">
                      <h2 className="text-xl font-semibold mb-3">Preferred Skills</h2>
                      <div className="flex flex-wrap gap-2">
                        {selectedJob.suggestedSkills.map((skill, idx) => (
                          <Badge key={idx} variant="secondary" className="px-3 py-1.5">
                            {skill}
                          </Badge>
                        ))}
                      </div>
                    </div>
                  </>
                )}

                <Separator className="my-6" />

                <div className="bg-blue-50 border border-blue-200 rounded-lg p-6">
                  <h3 className="font-semibold mb-2">Ready to apply?</h3>
                  <p className="text-gray-600 mb-4">
                    Submit your application and join our team. We review all applications carefully.
                  </p>
                  <Button 
                    onClick={() => openApplyDialog(selectedJob.id)}
                    size="lg"
                  >
                    Apply Now
                  </Button>
                </div>
              </div>
            </ScrollArea>
          ) : (
            <div className="h-full flex items-center justify-center text-gray-400">
              <div className="text-center">
                <Briefcase size={64} className="mx-auto mb-4 opacity-50" />
                <p className="text-lg">Select a job to view details</p>
              </div>
            </div>
          )}
        </div>
      </div>

      {/* Application Dialog */}
      <Dialog open={isApplyDialogOpen} onOpenChange={setIsApplyDialogOpen}>
        <DialogContent className="max-w-3xl max-h-[90vh] overflow-y-auto">
          <DialogHeader>
            <DialogTitle>Apply for {selectedJob?.title}</DialogTitle>
            <DialogDescription>
              Please fill out the application form below. Fields marked with * are required.
            </DialogDescription>
          </DialogHeader>

          <div className="space-y-6 py-4">
            {/* Personal Information */}
            <div>
              <h3 className="font-semibold mb-4 flex items-center gap-2">
                <User size={18} />
                Personal Information
              </h3>
              <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
                <div>
                  <Label htmlFor="name">Full Name *</Label>
                  <Input
                    id="name"
                    value={applicationForm.name}
                    onChange={(e) => setApplicationForm({...applicationForm, name: e.target.value})}
                    placeholder="John Doe"
                  />
                </div>
                <div>
                  <Label htmlFor="email">Email *</Label>
                  <Input
                    id="email"
                    type="email"
                    value={applicationForm.email}
                    onChange={(e) => setApplicationForm({...applicationForm, email: e.target.value})}
                    placeholder="john.doe@email.com"
                  />
                </div>
                <div>
                  <Label htmlFor="phone">Phone Number *</Label>
                  <Input
                    id="phone"
                    type="tel"
                    value={applicationForm.phone}
                    onChange={(e) => setApplicationForm({...applicationForm, phone: e.target.value})}
                    placeholder="+1 (555) 123-4567"
                  />
                </div>
                <div>
                  <Label>Current Location</Label>
                  <Popover open={locationPickerOpen} onOpenChange={setLocationPickerOpen}>
                    <PopoverTrigger asChild>
                      <Button
                        variant="outline"
                        role="combobox"
                        aria-expanded={locationPickerOpen}
                        className="w-full justify-between font-normal"
                      >
                        {applicationForm.location || "Select a city in Germany..."}
                        <ChevronsUpDown className="ml-2 h-4 w-4 shrink-0 opacity-50" />
                      </Button>
                    </PopoverTrigger>
                    <PopoverContent className="w-[280px] p-0">
                      <Command>
                        <CommandInput placeholder="Search city..." />
                        <CommandList>
                          <CommandEmpty>No city found.</CommandEmpty>
                          <CommandGroup>
                            {DE_CITIES.map((city) => (
                              <CommandItem
                                key={city}
                                value={city}
                                onSelect={() => {
                                  setApplicationForm({ ...applicationForm, location: city });
                                  setLocationPickerOpen(false);
                                }}
                              >
                                <Check
                                  className={`mr-2 h-4 w-4 ${applicationForm.location === city ? "opacity-100" : "opacity-0"}`}
                                />
                                {city}
                              </CommandItem>
                            ))}
                          </CommandGroup>
                        </CommandList>
                      </Command>
                    </PopoverContent>
                  </Popover>
                </div>
              </div>
            </div>

            <Separator />

            {/* Professional Information */}
            <div>
              <h3 className="font-semibold mb-4 flex items-center gap-2">
                <Briefcase size={18} />
                Professional Information
              </h3>
              <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
                <div>
                  <Label htmlFor="experience">Years of Experience</Label>
                  <Input
                    id="experience"
                    value={applicationForm.experience}
                    onChange={(e) => setApplicationForm({...applicationForm, experience: e.target.value})}
                    placeholder="5 years"
                  />
                </div>
                <div>
                  <Label htmlFor="currentCompany">Current Company</Label>
                  <Input
                    id="currentCompany"
                    value={applicationForm.currentCompany}
                    onChange={(e) => setApplicationForm({...applicationForm, currentCompany: e.target.value})}
                    placeholder="Tech Corp"
                  />
                </div>
                <div>
                  <Label htmlFor="expectedSalary">Expected Salary (€)</Label>
                  <Input
                    id="expectedSalary"
                    value={applicationForm.expectedSalary}
                    onChange={(e) => setApplicationForm({...applicationForm, expectedSalary: formatSalaryInput(e.target.value)})}
                    placeholder="€120,000"
                  />
                </div>
                <div>
                  <Label htmlFor="noticePeriod">Notice Period</Label>
                  <Input
                    id="noticePeriod"
                    value={applicationForm.noticePeriod}
                    onChange={(e) => setApplicationForm({...applicationForm, noticePeriod: e.target.value})}
                    placeholder="2 weeks"
                  />
                </div>
              </div>
            </div>

            <Separator />

            {/* Education */}
            <div>
              <h3 className="font-semibold mb-4 flex items-center gap-2">
                <GraduationCap size={18} />
                Education
              </h3>
              <div>
                <Label htmlFor="education">Highest Education</Label>
                <Input
                  id="education"
                  value={applicationForm.education}
                  onChange={(e) => setApplicationForm({...applicationForm, education: e.target.value})}
                  placeholder="BS Computer Science, Stanford University"
                />
              </div>
            </div>

            <Separator />

            {/* Skills */}
            <div>
              <h3 className="font-semibold mb-4">Skills</h3>
              <div>
                <Label htmlFor="skills">Add your skills</Label>
                <div className="flex gap-2 mb-3">
                  <Input
                    id="skills"
                    value={skillInput}
                    onChange={(e) => setSkillInput(e.target.value)}
                    onKeyDown={handleSkillKeyDown}
                    placeholder="Type a skill and press Enter"
                  />
                  <Button type="button" onClick={addSkill} variant="outline">Add</Button>
                </div>
                {applicationForm.skills.length > 0 && (
                  <div className="flex flex-wrap gap-2">
                    {applicationForm.skills.map((skill, idx) => (
                      <Badge key={idx} variant="secondary" className="px-3 py-1.5">
                        {skill}
                        <button
                          type="button"
                          onClick={() => removeSkill(skill)}
                          className="ml-2 hover:bg-gray-400 rounded-full p-0.5"
                        >
                          <X size={12} />
                        </button>
                      </Badge>
                    ))}
                  </div>
                )}
              </div>
            </div>

            <Separator />

            {/* Links */}
            <div>
              <h3 className="font-semibold mb-4 flex items-center gap-2">
                <ExternalLink size={18} />
                Professional Links
              </h3>
              <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
                <div>
                  <Label htmlFor="linkedin">LinkedIn Profile</Label>
                  <Input
                    id="linkedin"
                    value={applicationForm.linkedin}
                    onChange={(e) => setApplicationForm({...applicationForm, linkedin: e.target.value})}
                    placeholder="linkedin.com/in/johndoe"
                  />
                </div>
                <div>
                  <Label htmlFor="portfolio">Portfolio Website</Label>
                  <Input
                    id="portfolio"
                    value={applicationForm.portfolio}
                    onChange={(e) => setApplicationForm({...applicationForm, portfolio: e.target.value})}
                    placeholder="johndoe.com"
                  />
                </div>
              </div>
            </div>

            <Separator />

            {/* Cover Letter */}
            <div>
              <h3 className="font-semibold mb-4 flex items-center gap-2">
                <FileText size={18} />
                Cover Letter
              </h3>
              <div>
                <Label htmlFor="coverLetter">Why are you interested in this position?</Label>
                <Textarea
                  id="coverLetter"
                  value={applicationForm.coverLetter}
                  onChange={(e) => setApplicationForm({...applicationForm, coverLetter: e.target.value})}
                  placeholder="Tell us why you're a great fit for this role..."
                  rows={6}
                  className="resize-none"
                />
              </div>
            </div>

            <Separator />

            {/* Resume Upload */}
            <div>
              <h3 className="font-semibold mb-4 flex items-center gap-2">
                <Upload size={18} />
                Resume
              </h3>
              <div>
                <Label htmlFor="resume">Upload Resume (PDF, DOC, DOCX - Max 5MB)</Label>
                <Input
                  id="resume"
                  type="file"
                  accept=".pdf,.doc,.docx"
                  onChange={handleFileUpload}
                  className="cursor-pointer"
                />
                {applicationForm.resumeFile && (
                  <p className="text-sm text-green-600 mt-2">
                    ✓ {applicationForm.resumeFile.name}
                  </p>
                )}
              </div>
            </div>

            <Separator />

            {/* Languages */}
            <div>
              <h3 className="font-semibold mb-4 flex items-center gap-2">
                <Globe size={18} />
                Languages
              </h3>
              <div>
                <Label>Add a language</Label>
                <div className="flex gap-2 mb-3">
                  <Popover open={langPickerOpen} onOpenChange={setLangPickerOpen}>
                    <PopoverTrigger asChild>
                      <Button
                        variant="outline"
                        role="combobox"
                        aria-expanded={langPickerOpen}
                        className="w-[200px] justify-between"
                      >
                        {selectedLangCode
                          ? getLanguageLabel(selectedLangCode)
                          : "Select language..."}
                        <ChevronsUpDown className="ml-2 h-4 w-4 shrink-0 opacity-50" />
                      </Button>
                    </PopoverTrigger>
                    <PopoverContent className="w-[200px] p-0">
                      <Command>
                        <CommandInput placeholder="Search language..." />
                        <CommandList>
                          <CommandEmpty>No language found.</CommandEmpty>
                          <CommandGroup>
                            {LANGUAGE_CODES.map((code) => (
                              <CommandItem
                                key={code}
                                value={getLanguageLabel(code)}
                                onSelect={() => {
                                  setSelectedLangCode(code);
                                  setLangPickerOpen(false);
                                }}
                              >
                                <Check
                                  className={`mr-2 h-4 w-4 ${selectedLangCode === code ? "opacity-100" : "opacity-0"}`}
                                />
                                {getLanguageLabel(code)}
                              </CommandItem>
                            ))}
                          </CommandGroup>
                        </CommandList>
                      </Command>
                    </PopoverContent>
                  </Popover>
                  <Select
                    value={languageProficiency}
                    onValueChange={(value) => setLanguageProficiency(value as LanguageProficiency)}
                  >
                    <SelectTrigger className="w-40">
                      <SelectValue placeholder="Level">{languageProficiency}</SelectValue>
                    </SelectTrigger>
                    <SelectContent>
                      <SelectItem value="A1">A1 – Beginner</SelectItem>
                      <SelectItem value="A2">A2 – Elementary</SelectItem>
                      <SelectItem value="B1">B1 – Intermediate</SelectItem>
                      <SelectItem value="B2">B2 – Upper-Intermediate</SelectItem>
                      <SelectItem value="C1">C1 – Advanced</SelectItem>
                      <SelectItem value="C2">C2 – Proficient</SelectItem>
                    </SelectContent>
                  </Select>
                  <Button type="button" onClick={addLanguage} variant="outline" disabled={!selectedLangCode}>Add</Button>
                </div>
                {applicationForm.languages.length > 0 && (
                  <div className="flex flex-wrap gap-2">
                    {applicationForm.languages.map((lang, idx) => (
                      <Badge key={idx} variant="secondary" className="px-3 py-1.5">
                        {getLanguageLabel(lang.language)} — {lang.proficiency}
                        <button
                          type="button"
                          onClick={() => removeLanguage(lang.language)}
                          className="ml-2 hover:bg-gray-400 rounded-full p-0.5"
                        >
                          <X size={12} />
                        </button>
                      </Badge>
                    ))}
                  </div>
                )}
              </div>
            </div>
          </div>

          <DialogFooter>
            <Button variant="outline" onClick={() => setIsApplyDialogOpen(false)}>
              Cancel
            </Button>
            <Button onClick={handleSubmitApplication}>
              Submit Application
            </Button>
          </DialogFooter>
        </DialogContent>
      </Dialog>

      {/* Application Success Dialog */}
      <Dialog open={isSuccessDialogOpen} onOpenChange={setIsSuccessDialogOpen}>
        <DialogContent className="sm:max-w-md">
          <DialogHeader className="text-center sm:text-center">
            <div className="mx-auto mb-4 flex h-16 w-16 items-center justify-center rounded-full bg-green-100">
              <CheckCircle2 className="h-10 w-10 text-green-600" />
            </div>
            <DialogTitle className="text-xl">Application Submitted!</DialogTitle>
            <DialogDescription className="text-center pt-2">
              Your application for <span className="font-semibold text-gray-900">{submittedJobTitle}</span> has been successfully submitted.
            </DialogDescription>
          </DialogHeader>
          <div className="bg-gray-50 rounded-lg p-4 mt-4">
            <h4 className="font-medium text-gray-900 mb-2">What happens next?</h4>
            <ul className="text-sm text-gray-600 space-y-2">
              <li className="flex items-start gap-2">
                <span className="text-green-500 mt-0.5">✓</span>
                Our HR team will review your application
              </li>
              <li className="flex items-start gap-2">
                <span className="text-green-500 mt-0.5">✓</span>
                You'll receive an email confirmation shortly
              </li>
              <li className="flex items-start gap-2">
                <span className="text-green-500 mt-0.5">✓</span>
                If selected, we'll contact you for the next steps
              </li>
            </ul>
          </div>
          <DialogFooter className="mt-4">
            <Button onClick={() => setIsSuccessDialogOpen(false)} className="w-full">
              Continue Browsing Jobs
            </Button>
          </DialogFooter>
        </DialogContent>
      </Dialog>
    </div>
  );
}