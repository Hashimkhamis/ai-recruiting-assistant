import { useState, KeyboardEvent } from "react";
import { X, Search } from "lucide-react";
import { Badge } from "./ui/badge";

interface MultiSelectSkillsProps {
  selectedSkills: string[];
  onSkillsChange: (skills: string[]) => void;
  suggestions?: string[];
  placeholder?: string;
  className?: string;
}

export function MultiSelectSkills({
  selectedSkills,
  onSkillsChange,
  suggestions = [],
  placeholder = "Type a skill and press Enter...",
  className = ""
}: MultiSelectSkillsProps) {
  const [inputValue, setInputValue] = useState("");

  // Filter suggestions that aren't already selected
  const availableSuggestions = suggestions.filter(
    skill => !selectedSkills.includes(skill)
  );

  const addSkill = (skill: string) => {
    const trimmedSkill = skill.trim();
    if (trimmedSkill && !selectedSkills.includes(trimmedSkill)) {
      onSkillsChange([...selectedSkills, trimmedSkill]);
    }
    setInputValue("");
  };

  const removeSkill = (skillToRemove: string) => {
    onSkillsChange(selectedSkills.filter(skill => skill !== skillToRemove));
  };

  const handleKeyDown = (e: KeyboardEvent<HTMLInputElement>) => {
    if (e.key === "Enter" && inputValue.trim()) {
      e.preventDefault();
      addSkill(inputValue);
    } else if (e.key === "Backspace" && !inputValue && selectedSkills.length > 0) {
      // Remove last skill if backspace is pressed with empty input
      removeSkill(selectedSkills[selectedSkills.length - 1]);
    }
  };

  return (
    <div className={className}>
      {/* Search Input with Selected Skills */}
      <div className="border rounded-lg p-3 bg-white mb-3 flex items-center gap-2 flex-wrap">
        <Search className="text-gray-400 flex-shrink-0" size={20} />
        
        {/* Selected Skills */}
        {selectedSkills.map((skill) => (
          <Badge
            key={skill}
            variant="secondary"
            className="px-2 py-1 flex items-center gap-1 text-sm bg-gray-200 hover:bg-gray-300"
          >
            {skill}
            <button
              type="button"
              onClick={() => removeSkill(skill)}
              className="hover:bg-gray-400 rounded-full p-0.5 transition-colors ml-1"
            >
              <X size={14} />
            </button>
          </Badge>
        ))}
        
        {/* Input */}
        <input
          value={inputValue}
          onChange={(e) => setInputValue(e.target.value)}
          onKeyDown={handleKeyDown}
          placeholder={selectedSkills.length === 0 ? placeholder : ""}
          className="flex-1 outline-none bg-transparent min-w-[200px] text-sm"
        />
      </div>

      {/* Suggested Skills */}
      {availableSuggestions.length > 0 && (
        <div className="flex flex-wrap gap-2">
          {availableSuggestions.map((skill) => (
            <button
              key={skill}
              type="button"
              onClick={() => addSkill(skill)}
              className="px-3 py-1.5 text-sm border border-gray-300 rounded-md hover:bg-gray-100 transition-colors"
            >
              {skill}
            </button>
          ))}
        </div>
      )}
    </div>
  );
}
