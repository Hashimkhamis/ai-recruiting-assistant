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
  Building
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
import { Label } from "./ui/label";
import { Textarea } from "./ui/textarea";
import { Switch } from "./ui/switch";
import { toast } from "sonner";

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
}

const initialJobs: JobPosting[] = [
  {
    id: "1",
    title: "Senior Frontend Developer",
    department: "Engineering",
    location: "San Francisco, CA",
    type: "Full-time",
    status: "active",
    postedDate: "2026-01-05",
    applicants: 24,
    description: "We're looking for an experienced Frontend Developer to join our engineering team.",
    requirements: ["5+ years React experience", "TypeScript proficiency", "Strong CSS skills"],
    salary: "$120,000 - $160,000",
    visibleToApplicants: true,
  },
  {
    id: "2",
    title: "Product Manager",
    department: "Product",
    location: "Remote",
    type: "Full-time",
    status: "active",
    postedDate: "2026-01-03",
    applicants: 18,
    description: "Lead product strategy and development for our core platform.",
    requirements: ["3+ years PM experience", "Technical background", "Strong communication skills"],
    salary: "$110,000 - $145,000",
    visibleToApplicants: true,
  },
  {
    id: "3",
    title: "UX Designer",
    department: "Design",
    location: "New York, NY",
    type: "Full-time",
    status: "hidden",
    postedDate: "2025-12-28",
    applicants: 31,
    description: "Create exceptional user experiences for our products.",
    requirements: ["Portfolio required", "Figma expertise", "User research experience"],
    salary: "$90,000 - $125,000",
    visibleToApplicants: false,
  },
  {
    id: "4",
    title: "Data Analyst",
    department: "Analytics",
    location: "Chicago, IL",
    type: "Full-time",
    status: "active",
    postedDate: "2026-01-07",
    applicants: 12,
    description: "Analyze data to drive business insights and decision-making.",
    requirements: ["SQL proficiency", "Python/R experience", "Data visualization skills"],
    salary: "$75,000 - $100,000",
    visibleToApplicants: true,
  },
  {
    id: "5",
    title: "Marketing Specialist",
    department: "Marketing",
    location: "Remote",
    type: "Contract",
    status: "active",
    postedDate: "2026-01-02",
    applicants: 8,
    description: "Drive marketing campaigns and brand awareness.",
    requirements: ["Digital marketing experience", "SEO knowledge", "Content creation skills"],
    salary: "$60,000 - $80,000",
    visibleToApplicants: true,
  },
  {
    id: "6",
    title: "DevOps Engineer",
    department: "Engineering",
    location: "Austin, TX",
    type: "Full-time",
    status: "closed",
    postedDate: "2025-12-15",
    applicants: 42,
    description: "Manage infrastructure and deployment pipelines.",
    requirements: ["AWS/GCP experience", "Kubernetes knowledge", "CI/CD expertise"],
    salary: "$115,000 - $150,000",
    visibleToApplicants: false,
  },
];

export function HRJobsManagement() {
  const [jobs, setJobs] = useState<JobPosting[]>(initialJobs);
  const [searchTerm, setSearchTerm] = useState("");
  const [filterDepartment, setFilterDepartment] = useState("all");
  const [filterStatus, setFilterStatus] = useState("all");
  const [editingJob, setEditingJob] = useState<JobPosting | null>(null);
  const [deletingJobId, setDeletingJobId] = useState<string | null>(null);
  const [isEditDialogOpen, setIsEditDialogOpen] = useState(false);
  const [isDeleteDialogOpen, setIsDeleteDialogOpen] = useState(false);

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
            <Button className="w-full md:w-auto">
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
                  <TableRow key={job.id}>
                    <TableCell>
                      <div className="flex items-center gap-2">
                        <Briefcase size={16} className="text-gray-400" />
                        {job.title}
                      </div>
                    </TableCell>
                    <TableCell>{job.department}</TableCell>
                    <TableCell>
                      <div className="flex items-center gap-1">
                        <MapPin size={14} className="text-gray-400" />
                        {job.location}
                      </div>
                    </TableCell>
                    <TableCell>{job.type}</TableCell>
                    <TableCell>
                      <div className="flex items-center gap-1">
                        <Calendar size={14} className="text-gray-400" />
                        {new Date(job.postedDate).toLocaleDateString()}
                      </div>
                    </TableCell>
                    <TableCell>
                      <div className="flex items-center gap-1">
                        <Users size={14} className="text-gray-400" />
                        {job.applicants}
                      </div>
                    </TableCell>
                    <TableCell>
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
      </div>
    </div>
  );
}