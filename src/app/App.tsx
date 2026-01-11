import { useState } from "react";
import { HRJobsManagementWithApplicants } from "./components/HRJobsManagementWithApplicants";
import { ApplicantJobsView } from "./components/ApplicantJobsView";
import { Toaster } from "./components/ui/sonner";
import { Button } from "./components/ui/button";
import { Users, Briefcase } from "lucide-react";
import { JobsProvider } from "./context/JobsContext";

// Job Management System - HR and Applicant Views
export default function App() {
  const [view, setView] = useState<"hr" | "applicant">("applicant");

  return (
    <JobsProvider>
      {/* View Switcher - For demo purposes */}
      <div className="fixed top-4 right-4 z-50 flex gap-2 bg-white border rounded-lg p-2 shadow-lg">
        <Button
          variant={view === "applicant" ? "default" : "outline"}
          size="sm"
          onClick={() => setView("applicant")}
        >
          <Briefcase size={16} className="mr-2" />
          Job Seeker
        </Button>
        <Button
          variant={view === "hr" ? "default" : "outline"}
          size="sm"
          onClick={() => setView("hr")}
        >
          <Users size={16} className="mr-2" />
          HR Portal
        </Button>
      </div>

      {/* Render appropriate view */}
      {view === "hr" ? <HRJobsManagementWithApplicants /> : <ApplicantJobsView />}
      
      <Toaster />
    </JobsProvider>
  );
}