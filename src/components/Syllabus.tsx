import React, { useState } from 'react';
import { BookOpen, CheckCircle, Flame, ShieldAlert, Award, FileText } from 'lucide-react';
import { motion, AnimatePresence } from 'motion/react';
import { SyllabusModule } from '../types';

const SYLLABUS_MODULES: SyllabusModule[] = [
  {
    id: 'mod-1',
    title: '1. Getting Equipped & Roots Research',
    level: 'Beginner',
    duration: 'Week 1',
    description: 'Establish the absolute hardware essentials and dive into the historical origins of the physical instrument.',
    keyTakeaway: 'You cannot play an unamplified electric bass; you need the full hardware triangle, and understanding history sets the stage.',
    steps: [
      {
        title: 'The Essential Hardware Trio',
        content: 'To start, you need three core physical objects. First is the Bass Guitar (typically a standard 4-string electric). Second is a dedicated Bass Amplifier. Third is a golden 1/4" Instrument Cord to channel the pickup signals from the bass directly to the amp input.',
        instruction: 'Plugin carefully: decrease the amplifier volume to 0 before power-on to avoid high surges that could damage speakers!'
      },
      {
        title: 'Do Your History Research',
        content: 'Spend some time researching the history of the bass. Invented by Leo Fender in the 1950s (with the Fender Precision Bass), it freed bassists from carrying massive upright double basses, allowing them to carry portable cases and plug directly into amps to be heard alongside loud bands.',
        instruction: 'Advice: Listen to various genres (Motown, Funk, Rock) and focus specifically on how the bass dictates the groove.'
      }
    ]
  },
  {
    id: 'mod-2',
    title: '2. Correct Finger Placement & Guarding Technique',
    level: 'Beginner',
    duration: 'Weeks 2-3',
    description: 'Learn how to form correct postures and fretting hand configurations early, so you do not form bad techniques that hold back progress.',
    keyTakeaway: 'Focusing on finger hygiene prevents immediate injury and prevents hitting walls when lines speed up.',
    steps: [
      {
        title: 'The One-Finger-Per-Fret Box Rule',
        content: 'When fretting, allocate one designated finger to each consecutive fret. For example, if you are playing around fret 3, your Index finger covers fret 3, Middle covers fret 4, Ring covers fret 5, and Pinky covers fret 6. This aligns the hand into a highly efficient "box" posture.',
        instruction: 'Thumb position: Press your fretting thumb flat against the middle of the back of the neck. Do not wrap it all the way over the fretboard!'
      },
      {
        title: 'Pressing with Fleshy Pads',
        content: 'Avoid pressing strings down with flat fingers. Instead, curl your fingers nicely and press using the rounded fleshy pads of your fingertips, directly behind (never on top of) the metal fret lines. This gives maximum resonant sustain with minimum buzzing noise.',
        instruction: 'Alternate plucking: Practice picking standard lines alternating strictly between your Index and Middle fingers.'
      }
    ]
  },
  {
    id: 'mod-3',
    title: '3. Understanding Scales ("The Box Shapes")',
    level: 'Intermediate',
    duration: 'Weeks 4-5',
    description: 'A scale is an organized set of notes in progressive pitches. Learning shapes lets you move across the neck without getting lost.',
    keyTakeaway: 'Geometric scales are modular. Memorize one physical "box" shape, and you can play in any musical key.',
    steps: [
      {
        title: 'Why We Start with Scales instead of Songs',
        content: 'Starting with difficult songs can immediately overwhelm and cause frustration. Scales are the underlying DNA of songs. By organizing practice with basic scales first, you build the required muscles, coordination, and fretboard knowledge systematically.',
        instruction: 'Load the "C Major Box" preset on the Virtual Fretboard above and practice plucking each note slowly in sequence.'
      },
      {
        title: 'The Magic Major Scale Pattern',
        content: 'The Major scale serves as our standard bright, cheerful root. On a bass, this is played inside a three-fret box. By memorizing the physical spacing sequence (Middle -> Pinky -> Index -> Middle -> Pinky -> Index -> Ring -> Pinky), you can start on any note on the neck and play its Major scale.',
        instruction: 'Metronome practice: Use a slow steady beat. Pluck of one note per second, making sure they ring out consistently.'
      }
    ]
  },
  {
    id: 'mod-4',
    title: '4. Basic Music Theory & Realistic Milestones',
    level: 'Essential Theory',
    duration: 'Weeks 6-8',
    description: 'Connect scales and physical playing with core counts, dynamic rhythm, and manageable practice targets.',
    keyTakeaway: 'The bass is the ultimate structural bridge: maintaining steady timing is far more crucial than playing super-fast notes.',
    steps: [
      {
        title: 'Locking with the Rhythm',
        content: 'In standard band settings, the bass works hand-in-hand with the drummer (specifically the kick/bass drum). You are the foundational anchor. You must align your notes to ring exactly on the main counts: 1, 2, 3, and 4.',
        instruction: 'Focus: Keep your note lengths equal and clean. Releasing notes cleanly is just as important as starting them.'
      },
      {
        title: 'Breaking Down Practice Milestones',
        content: 'Kahriy built this roadmap over a strict timeframe. The secret is to avoid overwhelming yourself. Set challenging but totally achievable mini-goals: instead of aiming to "master the bass in 2 months", aim to "play the standard Stand By Me groove flawlessly for 3 minutes without a stop."',
        instruction: 'Action Tip: Use our Practice Planner to set targets, logs, and trace your progress towards stage readiness.'
      }
    ]
  }
];

export default function Syllabus() {
  const [expandedId, setExpandedId] = useState<string | null>('mod-1');

  return (
    <div className="glass-card rounded-2xl p-6 shadow-2xl backdrop-blur-md" id="academy-syllabus-section">
      <div className="mb-6">
        <span className="text-xs font-mono text-accent-orange uppercase tracking-widest font-bold flex items-center gap-1.5 text-glow">
          <BookOpen className="w-3.5 h-3.5" /> Learning Syllabus
        </span>
        <h2 className="text-2xl font-display font-black text-white mt-1">
          Kahriy Mason’s Step-by-Step Curriculum
        </h2>
        <p className="text-sm text-slate-300 mt-1">
          "Don’t rush straight into intricate songs. Follow this exact sequence to build proper habits first."
        </p>
      </div>

      {/* Modules List */}
      <div className="space-y-4">
        {SYLLABUS_MODULES.map((module) => {
          const isExpanded = expandedId === module.id;

          const levelColors = {
            'Beginner': 'bg-emerald-500/10 text-emerald-300 border border-emerald-500/20',
            'Intermediate': 'bg-accent-orange/10 text-accent-orange border border-accent-orange/20 text-glow',
            'Essential Theory': 'bg-indigo-500/10 text-indigo-300 border border-indigo-500/20'
          };

          return (
            <div
              key={module.id}
              className={`rounded-xl border transition-all duration-300 overflow-hidden
                ${isExpanded
                  ? 'bg-white/[0.02] border-accent-orange/30 shadow-lg shadow-accent-orange/5'
                  : 'bg-white/[0.01] border-white/5 hover:bg-white/[0.03] hover:border-white/10'
                }
              `}
            >
              {/* Header section toggle click */}
              <button
                onClick={() => setExpandedId(isExpanded ? null : module.id)}
                className="w-full text-left p-4 flex items-center justify-between gap-4 cursor-pointer"
              >
                <div className="flex-1">
                  <div className="flex flex-wrap items-center gap-2 mb-1.5">
                    <span className={`text-[10px] font-mono px-2 py-0.5 rounded-full font-semibold ${levelColors[module.level]}`}>
                      {module.level}
                    </span>
                    <span className="text-[10px] font-mono text-slate-400">
                      ⏱️ {module.duration}
                    </span>
                  </div>
                  <h3 className={`text-base font-display font-black transition-colors
                    ${isExpanded ? 'text-accent-orange text-glow' : 'text-white hover:text-accent-orange/80'}
                  `}>
                    {module.title}
                  </h3>
                  <p className="text-xs text-slate-400 mt-1 line-clamp-1">
                    {module.description}
                  </p>
                </div>
                
                <div className="shrink-0 flex items-center justify-center w-8 h-8 rounded-full bg-white/5 border border-white/5 text-slate-300">
                  <span className="text-xs font-bold">{isExpanded ? '▲' : '▼'}</span>
                </div>
              </button>

              {/* Collapsible content container */}
              <AnimatePresence initial={false}>
                {isExpanded && (
                  <motion.div
                    initial={{ height: 0, opacity: 0 }}
                    animate={{ height: 'auto', opacity: 1 }}
                    exit={{ height: 0, opacity: 0 }}
                    transition={{ duration: 0.25, ease: 'easeInOut' }}
                  >
                    <div className="px-4 pb-5 pt-1 border-t border-white/5 space-y-4">
                      
                      {/* Overview summary */}
                      <div className="bg-white/[0.01] p-3 rounded-lg border border-white/5 flex gap-2.5 items-start">
                        <Award className="w-4 h-4 text-accent-orange shrink-0 mt-0.5" />
                        <div>
                          <p className="text-xs font-mono font-bold text-accent-orange tracking-wider uppercase text-glow">Key Milestone Checklist</p>
                          <p className="text-xs text-slate-300 mt-0.5 leading-relaxed">{module.keyTakeaway}</p>
                        </div>
                      </div>

                      {/* Detailed Module steps */}
                      <div className="space-y-4 pt-1">
                        {module.steps.map((step, idx) => (
                          <div key={idx} className="relative pl-6 border-l border-white/10 space-y-1.5 ml-1">
                            {/* Step bullet dot */}
                            <div className="absolute -left-[5px] top-1.5 w-2.5 h-2.5 rounded-full bg-slate-900 border border-white/10 group-hover:bg-accent-orange" />
                            
                            <h4 className="text-xs font-bold text-slate-200 uppercase font-mono tracking-wider flex items-center gap-1.5">
                              {step.title}
                            </h4>
                            <p className="text-xs text-slate-400 leading-relaxed">
                              {step.content}
                            </p>
                            
                            {step.instruction && (
                              <div className="mt-1 bg-accent-orange/5 border border-accent-orange/10 p-2 rounded text-[11px] text-accent-orange leading-relaxed italic flex items-start gap-1.5">
                                <ShieldAlert className="w-3.5 h-3.5 shrink-0 mt-0.5 text-accent-orange" />
                                <span>{step.instruction}</span>
                              </div>
                            )}
                          </div>
                        ))}
                      </div>

                    </div>
                  </motion.div>
                )}
              </AnimatePresence>
            </div>
          );
        })}
      </div>

      {/* Structured Practice Wisdom from Essay */}
      <div className="mt-6 bg-white/[0.01] rounded-xl border border-white/5 p-4">
        <div className="flex gap-3">
          <div className="p-2 bg-accent-orange/15 rounded-lg text-accent-orange shrink-0 self-start shadow-[0_0_10px_rgba(255,122,0,0.1)]">
            <FileText className="w-5 h-5" />
          </div>
          <div>
            <h4 className="text-sm font-semibold text-white">Kahriy’s Advice on Guarding Tech</h4>
            <p className="text-xs text-slate-300 mt-1 leading-relaxed">
              "By organizing my research from beginner to advanced levels, I was able to systematically learn the skills required for my final talent show product. Setting goals kept me motivated—especially when building muscle strength was hard!"
            </p>
          </div>
        </div>
      </div>
    </div>
  );
}
