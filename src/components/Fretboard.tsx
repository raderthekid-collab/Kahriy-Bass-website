import React, { useState } from 'react';
import { playBassNote, getNoteName } from '../utils/audio';
import { Volume2, Info, Compass, HelpCircle } from 'lucide-react';
import { motion, AnimatePresence } from 'motion/react';

// Scale templates containing the offset values from root
interface ScalePreset {
  id: string;
  name: string;
  root: string; // E, A, D, G
  description: string;
  notes: { string: number; fret: number; note: string; finger: string; role: 'root' | 'active' }[];
}

const SCALE_PRESETS: ScalePreset[] = [
  {
    id: 'c-major-box',
    name: 'C Major (Box Shape)',
    root: 'C',
    description: 'The standard box shape. You learn to play the entire scale spanning only three Frets! Perfect for developing spacing without moving your hand.',
    notes: [
      { string: 2, fret: 3, note: 'C', finger: '2 (Middle)', role: 'root' },
      { string: 2, fret: 5, note: 'D', finger: '4 (Pinky)', role: 'active' },
      { string: 1, fret: 2, note: 'E', finger: '1 (Index)', role: 'active' },
      { string: 1, fret: 3, note: 'F', finger: '2 (Middle)', role: 'active' },
      { string: 1, fret: 5, note: 'G', finger: '4 (Pinky)', role: 'active' },
      { string: 0, fret: 2, note: 'A', finger: '1 (Index)', role: 'active' },
      { string: 0, fret: 4, note: 'B', finger: '3 (Ring)', role: 'active' },
      { string: 0, fret: 5, note: 'C\'', finger: '4 (Pinky)', role: 'root' },
    ]
  },
  {
    id: 'a-minor-pentatonic',
    name: 'A Minor Pentatonic',
    root: 'A',
    description: 'The ultimate rock & blues foundation. Five soulful notes played with alternating Index (1) and Pinky (4) or Ring (3) fingers. Great for improvising!',
    notes: [
      { string: 3, fret: 5, note: 'A', finger: '1 (Index)', role: 'root' },
      { string: 3, fret: 8, note: 'C', finger: '4 (Pinky)', role: 'active' },
      { string: 2, fret: 5, note: 'D', finger: '1 (Index)', role: 'active' },
      { string: 2, fret: 7, note: 'E', finger: '3 (Ring)', role: 'active' },
      { string: 1, fret: 5, note: 'G', finger: '1 (Index)', role: 'active' },
      { string: 1, fret: 7, note: 'A\'', finger: '3 (Ring)', role: 'root' },
      { string: 0, fret: 5, note: 'C\'', finger: '1 (Index)', role: 'active' },
      { string: 0, fret: 7, note: 'D\'', finger: '3 (Ring)', role: 'active' },
    ]
  },
  {
    id: 'g-major-scale',
    name: 'G Major (Low Range)',
    root: 'G',
    description: 'A deep-sounding major scale starting on the lowest string (E string, 3rd fret). Develops finger independence over heavy strings.',
    notes: [
      { string: 3, fret: 3, note: 'G', finger: '2 (Middle)', role: 'root' },
      { string: 3, fret: 5, note: 'A', finger: '4 (Pinky)', role: 'active' },
      { string: 2, fret: 2, note: 'B', finger: '1 (Index)', role: 'active' },
      { string: 2, fret: 3, note: 'C', finger: '2 (Middle)', role: 'active' },
      { string: 2, fret: 5, note: 'D', finger: '4 (Pinky)', role: 'active' },
      { string: 1, fret: 2, note: 'E', finger: '1 (Index)', role: 'active' },
      { string: 1, fret: 4, note: 'F#', finger: '3 (Ring)', role: 'active' },
      { string: 1, fret: 5, note: 'G\'', finger: '4 (Pinky)', role: 'root' },
    ]
  }
];

export default function Fretboard() {
  const [selectedScale, setSelectedScale] = useState<string>('c-major-box');
  const [hoveredNote, setHoveredNote] = useState<{ string: number; fret: number; name: string } | null>(null);
  const [activeFretHighlight, setActiveFretHighlight] = useState<{ string: number; fret: number } | null>(null);

  const strings = [
    { name: 'G', thickness: 'h-[2px]' }, // Top visual (Standard Tab layout)
    { name: 'D', thickness: 'h-[3px]' },
    { name: 'A', thickness: 'h-[4px]' },
    { name: 'E', thickness: 'h-[5px]' }, // Bottom visual
  ];

  const fretMarkers = [3, 5, 7, 9, 12];

  const handleCellClick = (stringIndex: number, fret: number) => {
    playBassNote(stringIndex, fret, 0.9);
    setActiveFretHighlight({ string: stringIndex, fret });
    setTimeout(() => {
      setActiveFretHighlight((prev) => (prev?.string === stringIndex && prev?.fret === fret ? null : prev));
    }, 400);
  };

  const currentScale = SCALE_PRESETS.find((s) => s.id === selectedScale) || null;

  // Helper to check if a specific string + fret coordinate contains a scale note
  const getScaleNodeData = (stringIndex: number, fret: number) => {
    if (!currentScale) return null;
    return currentScale.notes.find((n) => n.string === stringIndex && n.fret === fret) || null;
  };

  return (
    <div className="glass-card rounded-2xl p-6 shadow-2xl backdrop-blur-md" id="interactive-fretboard-section">
      <div className="flex flex-col md:flex-row md:items-center justify-between gap-4 mb-6">
        <div>
          <span className="text-xs font-mono text-accent-orange uppercase tracking-widest font-bold flex items-center gap-1.5 text-glow">
            <Compass className="w-3.5 h-3.5" /> Hands-On Studio
          </span>
          <h2 className="text-2xl font-display font-black text-white mt-1">
            Virtual Fretboard & Scale Practice
          </h2>
          <p className="text-sm text-slate-300 mt-1 max-w-xl">
            Kahriy’s advice: "Place fingers cleanly behind the fret bars, not on them." Tap below to play notes and study foundational box-scalings.
          </p>
        </div>

        {/* Scale Chooser */}
        <div className="flex items-center gap-2">
          <label htmlFor="scale-select" className="text-xs font-mono text-slate-300 whitespace-nowrap">
            Load Preset:
          </label>
          <select
            id="scale-select"
            value={selectedScale}
            onChange={(e) => setSelectedScale(e.target.value)}
            className="bg-black/40 border border-white/10 text-sm text-white px-3 py-1.5 rounded-lg focus:outline-none focus:ring-1 focus:ring-accent-orange/50 transition-colors"
          >
            <option value="none">Free Play (No Guide)</option>
            {SCALE_PRESETS.map((preset) => (
              <option key={preset.id} value={preset.id} className="bg-[#0c0c0c] text-white">
                {preset.name}
              </option>
            ))}
          </select>
        </div>
      </div>

      {/* Tuner Reference Panel */}
      <div className="bg-white/[0.01] border border-white/5 p-4 rounded-xl mb-6 flex flex-wrap items-center justify-between gap-4">
        <div className="flex items-center gap-3">
          <div className="p-2 bg-accent-orange/10 rounded-lg text-accent-orange shadow-[0_0_10px_rgba(255,122,0,0.1)]">
            <Volume2 className="w-5 h-5 animate-pulse" />
          </div>
          <div>
            <h4 className="text-sm font-semibold text-white">4-String Pitch Tuner Check</h4>
            <p className="text-xs text-slate-400">Click to play standard reference tones</p>
          </div>
        </div>
        <div className="flex gap-2">
          {strings.map((str, idx) => (
            <button
              key={str.name}
              onClick={() => playBassNote(idx, 0, 1.2)}
              className="px-4 py-2 bg-white/[0.02] hover:bg-white/[0.05] active:bg-accent-orange active:text-black rounded-lg text-sm font-mono font-bold text-slate-200 transition-colors flex flex-col items-center shadow-md border border-white/5 min-w-[55px]"
            >
              <span className="text-[10px] text-slate-400">String {4 - idx}</span>
              <span className="text-base text-accent-orange font-black text-glow">{str.name}</span>
            </button>
          ))}
        </div>
      </div>

      {/* Interactive visual Fretboard */}
      <div className="relative overflow-x-auto pb-4 scrollbar-thin scrollbar-thumb-slate-800">
        <div className="min-w-[800px] relative select-none bg-[#140f0d] rounded-xl border border-white/5 p-1 shadow-2xl h-[220px]">
          
          {/* Fretboard Walnut wood texture layer */}
          <div className="absolute inset-0 bg-cover bg-center mix-blend-overlay opacity-25 rounded-xl pointer-events-none" 
            style={{ backgroundImage: `url('https://images.unsplash.com/photo-1541123437800-1bb1317badc2?q=80&w=600&auto=format&fit=crop')` }}
          />

          {/* Fret markings (Mother of Pearl dots) */}
          <div className="absolute inset-y-0 w-full pointer-events-none">
            {fretMarkers.map((marker) => {
              // Calculate horizontal position overlay (matching columns)
              const leftPct = (marker / 13) * 100 + 4;
              return (
                <div 
                  key={marker} 
                  className="absolute transform -translate-x-1/2 flex flex-col items-center justify-center top-[95px]"
                  style={{ left: `${leftPct}%` }}
                >
                  {marker === 12 ? (
                    // Double dot
                    <div className="flex flex-col gap-8">
                      <div className="w-2.5 h-2.5 rounded-full bg-slate-300 shadow-md border border-white/10" />
                      <div className="w-2.5 h-2.5 rounded-full bg-slate-300 shadow-md border border-white/10" />
                    </div>
                  ) : (
                    // Single dot
                    <div className="w-2.5 h-2.5 rounded-full bg-slate-300 shadow-md border border-white/10" />
                  )}
                  <span className="absolute -bottom-16 text-[9.5px] font-mono text-slate-500 font-semibold">{marker}</span>
                </div>
              );
            })}
          </div>

          {/* Grid Layout representing Strings x Frets */}
          <div className="flex flex-col justify-between h-full py-4 relative z-10">
            {strings.map((str, stringIdx) => (
              <div key={stringIdx} className="relative w-full flex items-center h-[34px]">
                
                {/* Horizontal String Line representing thickness */}
                <div className={`absolute w-full left-0 bg-gradient-to-r from-slate-400 via-slate-200 to-slate-400 shadow-sm ${str.thickness} pointer-events-none`} />

                {/* Individual Frets for this specific string */}
                <div className="absolute inset-0 w-full flex">
                  {Array.from({ length: 13 }).map((_, fretIdx) => {
                    // Left percentage spacing calculations
                    const leftPct = (fretIdx / 13) * 100;
                    const nextLeftPct = ((fretIdx + 1) / 13) * 100;
                    const widthPct = nextLeftPct - leftPct;

                    const noteName = getNoteName(stringIdx, fretIdx);
                    const scaleNote = getScaleNodeData(stringIdx, fretIdx);
                    
                    const isHovered = hoveredNote?.string === stringIdx && hoveredNote?.fret === fretIdx;
                    const isPlaying = activeFretHighlight?.string === stringIdx && activeFretHighlight?.fret === fretIdx;

                    return (
                      <div
                        key={fretIdx}
                        className="relative h-full flex items-center justify-center cursor-pointer group"
                        style={{ width: `${widthPct}%` }}
                        onClick={() => handleCellClick(stringIdx, fretIdx)}
                        onMouseEnter={() => setHoveredNote({ string: stringIdx, fret: fretIdx, name: noteName })}
                        onMouseLeave={() => setHoveredNote(null)}
                      >
                        {/* Fret wire bar (Vertical lines) */}
                        {fretIdx > 0 && (
                          <div className="absolute left-0 top-0 bottom-0 w-[2px] bg-gradient-to-b from-amber-400/30 via-white/40 to-amber-400/20 shadow-sm" />
                        )}

                        {/* Interactive Note Button overlay */}
                        <div className="absolute inset-0 flex items-center justify-center bg-transparent hover:bg-[#ff7a00]/10 transition-colors" />

                        {/* Tone Circle Indicators */}
                        {scaleNote ? (
                          // Registered Scale Note
                          <motion.div
                            layoutId={`scale-dot-${stringIdx}-${fretIdx}`}
                            className={`z-20 w-7 h-7 rounded-full flex items-center justify-center text-[10px] font-mono font-bold shadow-lg border outline-none
                              ${scaleNote.role === 'root'
                                ? 'bg-[#ff7a00] text-black border-yellow-200 ring-2 ring-accent-orange/40 shadow-[#ff7a00]/30'
                                : 'bg-black/90 text-white border-white/25 hover:border-accent-orange'
                              }
                              ${isPlaying ? 'scale-125 bg-white text-black border-none duration-100 shadow-[#ff7a00]' : ''}
                            `}
                          >
                            {scaleNote.note}
                          </motion.div>
                        ) : fretIdx === 0 ? (
                          // Open note helper
                          <div className="z-10 text-[10px] font-mono font-bold text-slate-300 hover:text-accent-orange transition-colors px-1 bg-black/60 rounded">
                            {noteName}
                          </div>
                        ) : isHovered ? (
                          // Generic note highlight on hover
                          <div className="z-20 w-6 h-6 rounded-full bg-black/90 border border-[#ff7a00]/40 text-[10px] font-mono font-bold text-accent-orange flex items-center justify-center animate-fade-in shadow-md text-glow">
                            {noteName}
                          </div>
                        ) : null}

                        {/* Pulse effect on trigger play */}
                        {isPlaying && (
                          <span className="absolute z-0 w-8 h-8 rounded-full bg-accent-orange/50 animate-ping" />
                        )}
                      </div>
                    );
                  })}
                </div>
              </div>
            ))}
          </div>

        </div>
        {/* Responsive horizontal drag prompt */}
        <div className="text-center mt-2 md:hidden">
          <p className="text-[10px] text-slate-500 italic">← Scroll fretboard sideways to view higher frets →</p>
        </div>
      </div>

      {/* Information Overlay for scale details */}
      <AnimatePresence mode="wait">
        {selectedScale !== 'none' && currentScale && (
          <motion.div
            initial={{ opacity: 0, y: 5 }}
            animate={{ opacity: 1, y: 0 }}
            exit={{ opacity: 0, y: -5 }}
            className="mt-4 border-t border-white/5 pt-4"
          >
            <div className="flex items-start gap-3 bg-white/[0.01] p-3.5 rounded-lg border border-white/5">
              <Info className="w-4 h-4 text-accent-orange mt-0.5 shrink-0" />
              <div className="flex-1">
                <h5 className="text-xs font-mono font-bold text-accent-orange uppercase tracking-wide text-glow">
                  Active Preset: {currentScale.name}
                </h5>
                <p className="text-xs text-slate-300 mt-1 leading-relaxed">
                  {currentScale.description}
                </p>
                <div className="mt-3 flex flex-wrap gap-1.5 items-center">
                  <span className="text-[10px] font-mono text-slate-400 font-semibold mr-1.5">Box Flow order:</span>
                  {currentScale.notes.map((n, idx) => (
                    <button
                      key={idx}
                      onClick={() => playBassNote(n.string, n.fret, 0.9)}
                      className={`px-2 py-1 text-[10px] font-mono rounded flex items-center gap-1 transition-all cursor-pointer
                        ${n.role === 'root'
                          ? 'bg-[#ff7a00]/25 text-accent-orange border border-[#ff7a00]/30 font-bold'
                          : 'bg-white/[0.03] text-slate-300 border border-white/5 hover:border-accent-orange/40'
                        }
                      `}
                    >
                      <span>{n.note}</span>
                      <span className="opacity-65 text-[9px]">(Str {4 - n.string}, f{n.fret})</span>
                    </button>
                  ))}
                </div>
              </div>
            </div>
          </motion.div>
        )}
      </AnimatePresence>

      {/* Footer Info Quick Reference Card */}
      <div className="flex flex-col sm:flex-row sm:items-center justify-between text-xs text-slate-500 border-t border-white/5 mt-5 pt-3 gap-2">
        <div className="flex items-center gap-1.5">
          <HelpCircle className="w-3.5 h-3.5 text-slate-600" />
          <span>Fret markers are on frets <strong>3, 5, 7, 9, 12</strong>.</span>
        </div>
        <div>
          <span>Colors: <span className="inline-block w-2.5 h-2.5 rounded-full bg-[#ff7a00] align-middle mr-1" /> Root note</span>
        </div>
      </div>
    </div>
  );
}
