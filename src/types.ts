/**
 * Types for Kahriy's Bass Guitar Lessons Hub
 */

export interface FeedbackReview {
  id: string;
  name: string;
  role: 'Classmate' | 'Teacher' | 'Guest';
  rating: number; // 1-5
  message: string;
  date: string;
}

export interface PracticeLog {
  id: string;
  date: string; // YYYY-MM-DD
  minutes: number;
  focusNotes: string;
}

export interface TabNote {
  stringIndex: number; // 0 = G, 1 = D, 2 = A, 3 = E
  fret: number;        // Fret number, e.g., 0 = open, 3 = 3rd fret
  duration: number;    // Beats, e.g. 1 = quarter, 0.5 = eighth
  pitchName?: string;  // e.g. "G2" (for synth playback)
}

export interface Song {
  id: string;
  title: string;
  artist: string;
  difficulty: 'Rookie' | 'Easy Groove' | 'Stage Ready';
  description: string;
  tempo: number;
  tips: string[];
  tabs: TabNote[];
}

export interface Scale {
  name: string;
  type: string; // e.g. "Major", "Minor", "Pentatonic"
  rootNote: string; // e.g., "C", "G", "A"
  description: string;
  notes: {
    stringIndex: number; // 0=G, 1=D, 2=A, 3=E
    fret: number;
    finger: number;      // 1=Index, 2=Middle, 3=Ring, 4=Pinky
    isRoot?: boolean;
    noteName: string;
  }[];
}

export interface SyllabusModule {
  id: string;
  title: string;
  level: 'Beginner' | 'Intermediate' | 'Essential Theory';
  duration: string;
  description: string;
  keyTakeaway: string;
  steps: {
    title: string;
    content: string;
    instruction?: string;
  }[];
}
