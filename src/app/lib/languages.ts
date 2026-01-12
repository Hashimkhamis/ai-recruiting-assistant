/**
 * Language utilities for ISO code handling and display.
 * Uses Intl.DisplayNames for localized language names with fallback map.
 */

// Common language codes for the picker
export const LANGUAGE_CODES = [
  "de", "en", "fr", "es", "it", "pt", "nl", "pl", "tr", "ar", "ru", "zh", "ja"
] as const;

export type LanguageCode = typeof LANGUAGE_CODES[number];

// Fallback map for when Intl.DisplayNames is unavailable or returns empty
const FALLBACK_LABELS: Record<string, string> = {
  de: "German",
  en: "English",
  fr: "French",
  es: "Spanish",
  it: "Italian",
  pt: "Portuguese",
  nl: "Dutch",
  pl: "Polish",
  tr: "Turkish",
  ar: "Arabic",
  ru: "Russian",
  zh: "Chinese",
  ja: "Japanese",
};

// Create Intl.DisplayNames instance if available
let displayNames: Intl.DisplayNames | null = null;
try {
  displayNames = new Intl.DisplayNames(["en"], { type: "language" });
} catch {
  // Intl.DisplayNames not supported
  displayNames = null;
}

/**
 * Get the English display name for a language code or name.
 * 
 * @param codeOrName - ISO language code (e.g., "de") or legacy name (e.g., "German")
 * @returns English language name (e.g., "German")
 * 
 * Examples:
 *   getLanguageLabel("de") => "German"
 *   getLanguageLabel("German") => "German"
 *   getLanguageLabel("xyz") => "xyz"
 */
export function getLanguageLabel(codeOrName: string): string {
  if (!codeOrName) return "";
  
  const input = codeOrName.trim().toLowerCase();
  
  // Try Intl.DisplayNames first (handles ISO codes)
  if (displayNames) {
    try {
      const label = displayNames.of(input);
      if (label && label !== input) {
        return label;
      }
    } catch {
      // Invalid code, continue to fallback
    }
  }
  
  // Check fallback map for ISO codes
  if (FALLBACK_LABELS[input]) {
    return FALLBACK_LABELS[input];
  }
  
  // Check if input is already a language name (legacy data)
  // e.g., "German" or "german" should return "German"
  const lowercaseValues = Object.values(FALLBACK_LABELS).map(v => v.toLowerCase());
  const matchIndex = lowercaseValues.indexOf(input);
  if (matchIndex !== -1) {
    return Object.values(FALLBACK_LABELS)[matchIndex];
  }
  
  // Return input as-is (capitalize first letter for display)
  return codeOrName.charAt(0).toUpperCase() + codeOrName.slice(1);
}
