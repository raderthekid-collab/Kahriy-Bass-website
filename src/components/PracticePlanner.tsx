import React, { useState, useEffect } from 'react';
import { PracticeLog } from '../types';
import { Calendar, Plus, Trophy, Flame, HelpCircle, CheckCircle, BarChart2 } from 'lucide-react';
import { motion, AnimatePresence } from 'motion/react';

const WEEKLY_GOALS = [
  { week: 1, title: 'Hardware Setup & Pitch Check', target: 'Get your bass, amplifier, and cord. Tune strings to E-A-D-G and test basic plucks.' },
  { week: 2, title: 'One-Finger-Per-Fret Posturing', target: 'Practice placing fingers 1, 2, 3, 4 on consecutive frets without wrist pain.' },
  { week: 3, title: 'Scale Box Mastery', target: 'Memorize the C Major box shape. Play up and down at 60 BPM without stopping.' },
  { week: 4, title: 'First 2 Rookie Songs', target: 'Learn to play "Stand By Me" and "Seven Nation Army" along with the audio runner.' },
  { week: 5, title: 'Locking the Groove Pocket', target: 'Master steady eighth notes. Record yourself to listen back for string buzzes.' },
  { week: 6, title: 'Advanced Songs Playthrough', target: 'Master "Another One Bites the Dust" & "With or Without You" at full tempo.' },
  { week: 7, title: 'Stage Prepping Repertoire', target: 'Tackle "Feel Good Inc" & "La Bamba". Learn to slide smoothly between gaps.' },
  { week: 8, title: 'School Talent Show Rehearsal', target: 'Form your band, practice standing up, and execute a full 5-song set!' }
];

export default function PracticePlanner() {
  const [logs, setLogs] = useState<PracticeLog[]>(() => {
    const saved = localStorage.getItem('kahriy_bass_practice_logs');
    if (saved) {
      try {
        return JSON.parse(saved);
      } catch (e) {
        return [];
      }
    }
    // Startup default logs representing Kahriy's initial path
    return [
      { id: 'log-1', date: '2026-05-12', minutes: 45, focusNotes: 'Plugged in the new amp. Researched Leo Fender precision bass history.' },
      { id: 'log-2', date: '2026-05-15', minutes: 60, focusNotes: 'Spent time setting fretting-hand thumb angle behind the neck. Fingers sore!' },
      { id: 'log-3', date: '2026-05-19', minutes: 40, focusNotes: 'Worked on C Major scale box shape. Hand alignment feels cleaner today.' }
    ];
  });

  const [completedWeeks, setCompletedWeeks] = useState<number[]>(() => {
    const saved = localStorage.getItem('kahriy_bass_completed_weeks');
    return saved ? JSON.parse(saved) : [1, 2, 3]; // Default starting completed weeks
  });

  const [minutesInput, setMinutesInput] = useState<number>(30);
  const [focusArea, setFocusArea] = useState<string>('Scale box shapes');
  const [notesInput, setNotesInput] = useState<string>('');

  // Save to LocalStorage
  useEffect(() => {
    localStorage.setItem('kahriy_bass_practice_logs', JSON.stringify(logs));
  }, [logs]);

  useEffect(() => {
    localStorage.setItem('kahriy_bass_completed_weeks', JSON.stringify(completedWeeks));
  }, [completedWeeks]);

  const handleAddLog = (e: React.FormEvent) => {
    e.preventDefault();
    if (isNaN(minutesInput) || minutesInput <= 0) return;

    const newLog: PracticeLog = {
      id: `log-${Date.now()}`,
      date: new Date().toISOString().split('T')[0],
      minutes: Number(minutesInput),
      focusNotes: `[${focusArea}] ${notesInput || 'General exercises and scale plucking.'}`
    };

    setLogs([newLog, ...logs]);
    setNotesInput('');
  };

  const toggleWeekCompleted = (week: number) => {
    if (completedWeeks.includes(week)) {
      setCompletedWeeks(completedWeeks.filter(w => w !== week));
    } else {
      setCompletedWeeks([...completedWeeks, week]);
    }
  };

  // Stat metrics
  const totalMinutes = logs.reduce((sum, log) => sum + log.minutes, 0);
  const targetCompletedWeeksRatio = completedWeeks.length / 8;
  const talentShowReadyPct = Math.min(
    100,
    Math.round((completedWeeks.length * 10) + (totalMinutes / 20))
  );

  return (
    <div className="glass-card rounded-2xl p-6 shadow-2xl backdrop-blur-md" id="practice-planner-section">
      <div className="flex flex-col md:flex-row md:items-center justify-between gap-4 mb-6">
        <div>
          <span className="text-xs font-mono text-accent-orange uppercase tracking-widest font-bold flex items-center gap-1.5 text-glow">
            <Calendar className="w-3.5 h-3.5" /> Goal Tracker & Scheduler
          </span>
          <h2 className="text-2xl font-display font-black text-white mt-1">
            2-Month Milestone Practice Planner
          </h2>
          <p className="text-sm text-slate-300 mt-1">
            "My goal was tough, but realistic because I broke it down into smaller practice milestones."
          </p>
        </div>
      </div>

      {/* Analytics stats dashboard */}
      <div className="grid grid-cols-2 lg:grid-cols-4 gap-4 mb-6">
        <div className="bg-white/[0.01] border border-white/5 p-4 rounded-xl flex items-center gap-3">
          <div className="p-2.5 bg-accent-orange/10 rounded-lg text-accent-orange shadow-[0_0_10px_rgba(255,122,0,0.1)]">
            <Flame className="w-5 h-5 animate-pulse" />
          </div>
          <div>
            <div className="text-[10px] font-mono text-slate-400">Focus Minutes</div>
            <div className="text-lg font-bold text-white font-mono text-glow bg-transparent">{totalMinutes} min</div>
          </div>
        </div>

        <div className="bg-white/[0.01] border border-white/5 p-4 rounded-xl flex items-center gap-3">
          <div className="p-2.5 bg-indigo-500/10 rounded-lg text-indigo-400">
            <CheckCircle className="w-5 h-5 animate-pulse" />
          </div>
          <div>
            <div className="text-[10px] font-mono text-slate-400">Weeks Mastered</div>
            <div className="text-lg font-bold text-white font-mono bg-transparent">{completedWeeks.length} / 8</div>
          </div>
        </div>

        <div className="bg-white/[0.01] border border-white/5 p-4 rounded-xl flex items-center gap-3">
          <div className="p-2.5 bg-emerald-500/10 rounded-lg text-emerald-300">
            <Trophy className="w-5 h-5 animate-pulse" />
          </div>
          <div>
            <div className="text-[10px] font-mono text-slate-400">Stage Ready Rating</div>
            <div className="text-lg font-bold text-white font-mono bg-transparent">{talentShowReadyPct}%</div>
          </div>
        </div>

        <div className="bg-white/[0.01] border border-white/5 p-4 rounded-xl flex items-center gap-3">
          <div className="p-2.5 bg-accent-orange/10 rounded-lg text-accent-orange">
            <BarChart2 className="w-5 h-5" />
          </div>
          <div>
            <div className="text-[10px] font-mono text-slate-400">Program Pace</div>
            <div className="text-xs font-bold text-white text-glow">
              {targetCompletedWeeksRatio >= 0.75 ? '🔥 On Schedule' : '💪 Keep Practicing'}
            </div>
          </div>
        </div>
      </div>

      <div className="grid grid-cols-1 lg:grid-cols-12 gap-6">
        
        {/* Weekly Goals Program (Left/Upper) */}
        <div className="lg:col-span-7 space-y-4">
          <div className="bg-black/20 border border-white/5 p-5 rounded-xl">
            <h3 className="text-sm font-semibold text-white mb-4 flex items-center gap-2">
              📅 8-Week Progressive Curriculum Target
            </h3>

            {/* Program progress bar */}
            <div className="w-full bg-white/5 h-2 rounded-full overflow-hidden mb-6">
              <div 
                className="bg-accent-orange h-full transition-all duration-500 shadow-[0_0_10px_rgba(255,122,0,0.5)]" 
                style={{ width: `${(completedWeeks.length / 8) * 100}%` }} 
              />
            </div>

            <div className="space-y-3.5 max-h-[380px] overflow-y-auto scrollbar-thin pr-1">
              {WEEKLY_GOALS.map((wg) => {
                const isDone = completedWeeks.includes(wg.week);

                return (
                  <div
                    key={wg.week}
                    onClick={() => toggleWeekCompleted(wg.week)}
                    className={`p-3 border rounded-xl flex items-start gap-3 cursor-pointer transition-colors
                      ${isDone 
                        ? 'bg-[#ff7a00]/10 border-[#ff7a00]/30' 
                        : 'bg-black/30 border-white/5 hover:border-white/10'
                      }
                    `}
                  >
                    <input
                      type="checkbox"
                      id={`wg-${wg.week}`}
                      checked={isDone}
                      onChange={() => {}} // toggled on container tap
                      className="mt-1 accent-accent-orange focus:ring-0 cursor-pointer pointer-events-none"
                    />
                    <div className="flex-1">
                      <div className="flex items-center justify-between">
                        <label 
                          htmlFor={`wg-${wg.week}`} 
                          className={`text-xs font-bold leading-tight font-mono ${isDone ? 'text-accent-orange text-glow' : 'text-slate-300'}`}
                        >
                          Week {wg.week}: {wg.title}
                        </label>
                        {isDone && <span className="text-[9px] font-mono font-black text-accent-orange bg-[#ff7a00]/10 px-1.5 py-0.2 rounded border border-[#ff7a00]/15 uppercase text-glow">Done</span>}
                      </div>
                      <p className="text-[11px] text-slate-400 mt-1">{wg.target}</p>
                    </div>
                  </div>
                );
              })}
            </div>
          </div>
        </div>

        {/* Practice Logger + Recent logs (Right/Lower) */}
        <div className="lg:col-span-5 space-y-4">
          
          {/* Quick Log Form */}
          <form onSubmit={handleAddLog} className="bg-black/20 border border-white/5 p-5 rounded-xl space-y-3">
            <h3 className="text-sm font-semibold text-white mb-2 flex items-center gap-1.5">
              <Plus className="w-4 h-4 text-accent-orange" /> Log Today's Practice Session
            </h3>

            <div className="grid grid-cols-2 gap-3">
              <div>
                <label className="text-[10px] font-mono text-slate-400 block mb-1">Practice Duration</label>
                <div className="flex items-center bg-black/40 border border-white/5 px-3 py-1.5 rounded-lg focus-within:border-accent-orange/40 transition-colors">
                  <input
                    type="number"
                    min="1"
                    max="300"
                    value={minutesInput}
                    onChange={(e) => setMinutesInput(Math.max(1, parseInt(e.target.value) || 0))}
                    className="w-full bg-transparent text-sm text-white focus:outline-none focus:ring-0 font-mono font-bold"
                  />
                  <span className="text-xs text-slate-400 font-mono ml-1">mins</span>
                </div>
              </div>

              <div>
                <label className="text-[10px] font-mono text-slate-400 block mb-1">Focus Area</label>
                <select
                  value={focusArea}
                  onChange={(e) => setFocusArea(e.target.value)}
                  className="w-full bg-black/40 border border-white/5 text-xs text-white px-3 py-2 rounded-lg focus:outline-none focus:ring-1 focus:ring-accent-orange/40 transition-all cursor-pointer"
                >
                  <option value="Finger postures" className="bg-[#0c0c0c] text-white">Finger postures</option>
                  <option value="Scale box shapes" className="bg-[#0c0c0c] text-white">Scale box shapes</option>
                  <option value="Fretting comfort" className="bg-[#0c0c0c] text-white">Fretting comfort</option>
                  <option value="Alternating pickings" className="bg-[#0c0c0c] text-white">Alternating pickings</option>
                  <option value="Song rehearsals" className="bg-[#0c0c0c] text-white">Song rehearsals</option>
                </select>
              </div>
            </div>

            <div>
              <label className="text-[10px] font-mono text-slate-400 block mb-1">Session Summary</label>
              <textarea
                placeholder="Ex. Practiced stand by me riff slowly. Fingertips starting to build thick calluses."
                value={notesInput}
                onChange={(e) => setNotesInput(e.target.value)}
                rows={2}
                className="w-full bg-black/40 border border-white/5 rounded-lg text-xs text-white p-2.5 focus:outline-none focus:ring-1 focus:ring-accent-orange/40 placeholder-slate-600 leading-relaxed"
              />
            </div>

            <button
              type="submit"
              className="w-full py-2 bg-accent-orange hover:bg-[#ff9130] active:scale-[0.98] transition-all text-black font-black rounded-lg text-xs uppercase flex items-center justify-center gap-1.5 shadow-lg shadow-accent-orange/20 cursor-pointer"
            >
              <Plus className="w-3.5 h-3.5 stroke-[2.5px]" /> Record Session
            </button>
          </form>

          {/* Practice History log records */}
          <div className="bg-black/20 border border-white/5 p-4 rounded-xl">
            <h4 className="text-xs font-mono font-bold text-accent-orange uppercase tracking-wider mb-3 text-glow">Rehearsal Log History</h4>
            
            <div className="space-y-2.5 max-h-[170px] overflow-y-auto pr-1">
              {logs.map((log) => (
                <div key={log.id} className="bg-white/[0.01] p-2.5 rounded-lg border border-white/5 flex items-start gap-2.5">
                  <div className="bg-white/5 px-1.5 py-1 rounded text-[10px] font-mono text-center shrink-0 border border-white/5 min-w-[50px]">
                    <div className="text-accent-orange font-bold text-glow">+{log.minutes}m</div>
                  </div>
                  <div className="flex-1 min-w-0">
                    <span className="text-[9px] font-mono text-slate-500 font-semibold">{log.date}</span>
                    <p className="text-[10px] text-slate-300 mt-0.5 leading-relaxed break-words">{log.focusNotes}</p>
                  </div>
                </div>
              ))}
            </div>
          </div>

        </div>

      </div>
    </div>
  );
}
