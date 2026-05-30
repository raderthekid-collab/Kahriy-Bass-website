/**
 * @license
 * SPDX-License-Identifier: Apache-2.0
 */

import React, { useState } from 'react';
import { motion, AnimatePresence } from 'motion/react';
import { 
  Compass, 
  BookOpen, 
  Music, 
  Calendar, 
  Award, 
  MessageSquare, 
  Volume2, 
  Sparkles, 
  ShieldAlert, 
  Flame, 
  GraduationCap
} from 'lucide-react';

import Fretboard from './components/Fretboard';
import Syllabus from './components/Syllabus';
import SongLessons from './components/SongLessons';
import PracticePlanner from './components/PracticePlanner';
import TalentShowAdventure from './components/TalentShowAdventure';
import AudienceFeedback from './components/AudienceFeedback';

type TabType = 'fretboard' | 'syllabus' | 'songs' | 'planner' | 'adventure' | 'reviews';

export default function App() {
  const [activeTab, setActiveTab] = useState<TabType>('fretboard');

  const navigationTabs = [
    { id: 'fretboard', label: 'Fretboard Studio', icon: Compass, color: 'text-amber-500 bg-amber-500/10' },
    { id: 'syllabus', label: 'Curriculum Syllabus', icon: BookOpen, color: 'text-emerald-400 bg-emerald-500/10' },
    { id: 'songs', label: 'Song Lessons', icon: Music, color: 'text-rose-400 bg-rose-500/10' },
    { id: 'planner', label: 'Practice Planner', icon: Calendar, color: 'text-cyan-400 bg-cyan-500/10' },
    { id: 'adventure', label: 'Stage Adventure', icon: Award, color: 'text-orange-400 bg-orange-400/10' },
    { id: 'reviews', label: 'Audience Reviews', icon: MessageSquare, color: 'text-indigo-400 bg-indigo-500/10' },
  ];

  return (
    <div className="min-h-screen bg-[#080808] text-slate-100 font-sans selection:bg-accent-orange selection:text-black relative overflow-hidden">
      
      {/* Immersive radial glow accents */}
      <div className="absolute top-0 left-1/2 -translate-x-1/2 w-[700px] h-[500px] bg-glow-radial pointer-events-none z-0" />
      <div className="absolute bottom-10 right-10 w-[500px] h-[500px] bg-glow-radial pointer-events-none opacity-40 z-0" />

      {/* Main Container */}
      <div className="relative z-10 max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-8 space-y-8">
        
        {/* Header Branding */}
        <header className="flex flex-col sm:flex-row items-center justify-between gap-4 border-b border-white/5 pb-6">
          <div className="flex items-center gap-3">
            <div className="w-11 h-11 rounded-xl bg-gradient-to-br from-accent-orange to-[#ff9130] flex items-center justify-center text-black shadow-lg shadow-accent-orange/20">
              <span className="text-2xl font-display font-black tracking-tighter">B</span>
            </div>
            <div>
              <h1 className="text-xl font-display font-black tracking-tight text-white uppercase flex items-center gap-1.5 leading-none">
                Kahriy Mason's <span className="text-accent-orange text-glow">Bass Academy</span>
              </h1>
              <p className="text-[10px] font-mono text-slate-400 uppercase tracking-widest mt-1">
                From Raw Beginner to Talent Show Stage Ready
              </p>
            </div>
          </div>

          <div className="flex items-center gap-2 glass px-3.5 py-1.5 rounded-lg text-[11px] font-mono text-slate-300">
            <span className="w-2 h-2 rounded-full bg-emerald-400 animate-pulse shadow-[0_0_8px_rgba(52,211,153,0.5)]" />
            <span>Interactive Web Audio Enabled</span>
          </div>
        </header>

        {/* Hero Narrative Story Overview Card (Glass layout) */}
        <section className="glass-card rounded-3xl p-6 sm:p-8 flex flex-col lg:flex-row gap-6 items-center shadow-2xl relative overflow-hidden backdrop-blur-md">
          
          {/* Decorative radial background behind the glass card content */}
          <div className="absolute -right-20 -bottom-20 w-80 h-80 bg-accent-orange/5 rounded-full blur-3xl pointer-events-none z-0" />

          {/* Subtle acoustic guitar graphic background layer */}
          <div className="absolute right-0 bottom-0 opacity-[0.03] pointer-events-none w-1/2 h-full z-0 font-display font-black text-slate-200 select-none text-[320px] -mr-16 -mb-40">
            BASS
          </div>

          <div className="flex-1 space-y-4 relative z-10">
            <div className="inline-flex items-center gap-1.5 px-3 py-1 bg-accent-orange/10 rounded-full border border-accent-orange/20">
              <Sparkles className="w-3.5 h-3.5 text-accent-orange" />
              <span className="text-[10px] font-mono text-accent-orange uppercase font-black tracking-wider">Meet Your Instructor</span>
            </div>
            
            <h2 className="text-3xl sm:text-4xl font-display font-extrabold text-white leading-tight tracking-tight">
              Learn the Bass Guitar Systematic & Play-Along
            </h2>
            
            <div className="space-y-3 text-sm text-slate-300 leading-relaxed max-w-2xl">
              <p>
                "Hello, I am <strong>Kahriy Mason</strong>. I learned how to play the bass guitar because I found it most interesting and fun to play. When I was starting out, I held myself accountable to high standards so I could perform in front of people."
              </p>
              <p>
                To help classmates and teachers gain the same magic, I made this easy-to-understand lesson system. Instead of getting frustrated with intricate songs too fast, we protect your technique by beginning with core scale boxes and proper finger alignments.
              </p>
            </div>

            <div className="flex flex-wrap gap-3 pt-1 items-center">
              <div className="flex items-center gap-2 bg-white/[0.02] border border-white/5 px-3.5 py-2 rounded-xl text-xs text-slate-300">
                <Flame className="w-4 h-4 text-accent-orange" />
                <span>Avoid premature, intricate bad postures</span>
              </div>
              <div className="flex items-center gap-2 bg-white/[0.02] border border-white/5 px-3.5 py-2 rounded-xl text-xs text-slate-300">
                <GraduationCap className="w-4 h-4 text-accent-orange" />
                <span>Target: 2 Months, 5+ Songs</span>
              </div>
            </div>
          </div>

          {/* Golden Badge of Accomplishment with High Fidelity style */}
          <div className="w-full lg:w-fit shrink-0 relative z-10">
            <div className="bg-black/50 border border-white/10 p-5 rounded-2xl flex flex-col items-center text-center max-w-[280px] mx-auto shadow-xl backdrop-blur-lg">
              <span className="text-4xl mb-2 filter drop-shadow-[0_0_8px_rgba(255,122,0,0.4)]">⭐</span>
              <h4 className="text-[10px] font-mono font-bold text-accent-orange uppercase tracking-widest text-glow">Kahriy's Achievement</h4>
              <p className="text-sm font-bold text-white mt-1.5 leading-snug">Performed Live! School Talent Show Trio</p>
              <div className="mt-4 text-[11px] text-slate-300 bg-white/[0.02] border border-white/5 px-3 py-2 rounded-lg leading-snug italic">
                "We practiced when it got hard, formed our own band, and knocked it out of the park!"
              </div>
            </div>
          </div>
        </section>

        {/* Tab Selection Navigation Bar */}
        <nav className="glass p-1.5 rounded-2xl flex flex-wrap gap-1.5 md:items-center shadow-lg backdrop-blur-md">
          {navigationTabs.map((tab) => {
            const isSelected = activeTab === tab.id;
            const Icon = tab.icon;

            return (
              <button
                key={tab.id}
                onClick={() => setActiveTab(tab.id as any)}
                className={`flex-1 min-w-[130px] flex items-center justify-center gap-2 px-3 py-2.5 text-xs font-semibold rounded-xl tracking-tight transition-all cursor-pointer whitespace-nowrap
                  ${isSelected
                    ? 'bg-white/5 text-accent-orange border border-accent-orange/30 shadow-[0_0_15px_rgba(255,122,0,0.15)] text-glow font-bold'
                    : 'text-slate-400 hover:text-white hover:bg-white/[0.02]'
                  }
                `}
              >
                <span className={`p-1 rounded-lg shrink-0 ${isSelected ? 'text-accent-orange bg-accent-orange/10' : 'bg-slate-800/20 text-slate-400'}`}>
                  <Icon className="w-3.5 h-3.5" />
                </span>
                <span>{tab.label}</span>
              </button>
            );
          })}
        </nav>

        {/* Core Interactive Tabs Content Workspace */}
        <main className="relative min-h-[400px]">
          <AnimatePresence mode="wait">
            <motion.div
              key={activeTab}
              initial={{ opacity: 0, y: 8 }}
              animate={{ opacity: 1, y: 0 }}
              exit={{ opacity: 0, y: -8 }}
              transition={{ duration: 0.2 }}
            >
              {activeTab === 'fretboard' && <Fretboard />}
              {activeTab === 'syllabus' && <Syllabus />}
              {activeTab === 'songs' && <SongLessons />}
              {activeTab === 'planner' && <PracticePlanner />}
              {activeTab === 'adventure' && <TalentShowAdventure />}
              {activeTab === 'reviews' && <AudienceFeedback />}
            </motion.div>
          </AnimatePresence>
        </main>

        {/* Anti-Pitfall / Mistake Warning Quote Bar */}
        <section className="glass rounded-2xl p-4 flex flex-col sm:flex-row items-center gap-4 backdrop-blur-sm">
          <div className="p-2.5 bg-accent-orange/10 text-accent-orange rounded-xl shrink-0 self-start sm:self-center shadow-[0_0_10px_rgba(255,122,0,0.1)]">
            <ShieldAlert className="w-5 h-5 animate-pulse" />
          </div>
          <div>
            <span className="text-[10px] font-mono text-accent-orange font-bold uppercase tracking-wider text-glow">Avoid Poor Technique Pitfalls</span>
            <p className="text-xs text-slate-300 mt-1 leading-relaxed">
              Kahriy advises: "Do not start with intricate songs right away. This leads to establishing bad techniques, wrist strain, or feeling bogged down in tough concepts too soon in the learn cycle. Mastering scales first sets a healthy, lifelong musical foundation."
            </p>
          </div>
        </section>

        {/* Footer */}
        <footer className="text-center text-xs text-slate-500 border-t border-white/5 pt-6 mt-12 pb-4">
          <p>© 2026 Kahriy Mason's Bass Academy. Created for classmates, teachers, and future bassists.</p>
          <p className="text-[10px] text-slate-400 mt-1 font-mono">"Practice consistently, aims high, and embrace the stage!"</p>
        </footer>

      </div>
    </div>
  );
}
