import React, { useState } from 'react';
import { Award, Zap, Smile, Play, ArrowRight, Heart, Star, Sparkles } from 'lucide-react';
import { motion, AnimatePresence } from 'motion/react';
import { playBassNote } from '../utils/audio';

type StageType = 'intro' | 'hardware' | 'tuning' | 'groove' | 'stage';

export default function TalentShowAdventure() {
  const [activeStage, setActiveStage] = useState<StageType>('intro');
  const [score, setScore] = useState<number>(0);
  const [applauseCount, setApplauseCount] = useState<number>(12);

  // 1. Hardware State
  const [hwConnections, setHwConnections] = useState({
    bassPlugged: false,
    cordPlugged: false,
    ampPlugged: false
  });

  // 3. Groove State
  const [countDownStep, setCountDownStep] = useState<number>(1);
  const [grooveLocked, setGrooveLocked] = useState<boolean>(false);
  const [grooveMsg, setGrooveMsg] = useState<string>('Click when the beat bulb rings!');

  const checkHardwareReady = () => {
    return hwConnections.bassPlugged && hwConnections.cordPlugged && hwConnections.ampPlugged;
  };

  const resetGame = () => {
    setActiveStage('intro');
    setScore(0);
    setHwConnections({ bassPlugged: false, cordPlugged: false, ampPlugged: false });
    setCountDownStep(1);
    setGrooveLocked(false);
    setGrooveMsg('Click when the beat bulb rings!');
  };

  const handleBeatingClick = () => {
    if (countDownStep < 4) {
      playBassNote(3, 3 + countDownStep, 0.4); // play climbing notes
      setCountDownStep(countDownStep + 1);
      setGrooveMsg(`Solid! Count ${countDownStep + 1}...`);
    } else {
      playBassNote(2, 0, 1.5); // heavy root slide play
      setGrooveLocked(true);
      setGrooveMsg('COUNT-IN COMPLETED! THE GROOVE IS SYNCHRONIZED!');
      setScore(score + 100);
      setTimeout(() => {
        setActiveStage('stage');
      }, 1400);
    }
  };

  return (
    <div className="glass-card rounded-2xl p-6 shadow-2xl backdrop-blur-md" id="talent-show-interact">
      <div className="mb-6">
        <span className="text-xs font-mono text-accent-orange uppercase tracking-widest font-bold flex items-center gap-1.5 text-glow">
          <Award className="w-3.5 h-3.5" /> Kahriy’s Achievement
        </span>
        <h2 className="text-2xl font-display font-black text-white mt-1">
          The School Talent Show Adventure
        </h2>
        <p className="text-sm text-slate-300 mt-1">
          "Me and my friends made a band and performed at a school talent show. Just having enough experience shows that you can do a lot!"
        </p>
      </div>

      <div className="bg-black/20 border border-white/5 p-6 rounded-2xl min-h-[350px] flex flex-col justify-between">
        
        <AnimatePresence mode="wait">
          
          {/* Stage 0: Intro Narrative */}
          {activeStage === 'intro' && (
            <motion.div
              key="intro"
              initial={{ opacity: 0, y: 15 }}
              animate={{ opacity: 1, y: 0 }}
              exit={{ opacity: 0, y: -15 }}
              className="space-y-4 flex-1 flex flex-col justify-between animate-fade-in"
            >
              <div className="space-y-3">
                <span className="text-[10px] font-mono font-bold uppercase tracking-wider text-accent-orange bg-[#ff7a00]/10 px-2 py-0.5 rounded border border-[#ff7a00]/10 text-glow">The Narrative</span>
                <p className="text-sm text-slate-200 leading-relaxed font-sans">
                  Kahriy Mason started with zero bass experience. After practicing scales, understanding finger coordination, and logging hours, he did not just play at home. He formed a band with his friends and played-live in front of his classmates and teachers!
                </p>
                <p className="text-sm text-slate-300 leading-relaxed italic border-l-2 border-accent-orange/40 pl-4">
                  "I was able to reach a level of proficiency where I could confidently present my skills to an audience. Aiming for a presentation held me accountable to a high standard of performance."
                </p>
              </div>

              <div className="pt-4 flex flex-col sm:flex-row justify-between items-center gap-3 border-t border-white/5">
                <span className="text-xs text-slate-400 flex items-center gap-1 font-mono">
                  💡 Ready to step into Kahriy's shoes?
                </span>
                <button
                  onClick={() => setActiveStage('hardware')}
                  className="px-5 py-2.5 bg-accent-orange hover:bg-[#ff9130] text-black text-xs font-bold uppercase rounded-lg shadow-lg shadow-accent-orange/20 flex items-center gap-1 cursor-pointer transition-transform duration-200 active:scale-95"
                >
                  Start Rehearsal Stage Checks <ArrowRight className="w-3.5 h-3.5 stroke-[2.5px]" />
                </button>
              </div>
            </motion.div>
          )}

          {/* Stage 1: Hardware Connector mini-game */}
          {activeStage === 'hardware' && (
            <motion.div
              key="hardware"
              initial={{ opacity: 0, scale: 0.95 }}
              animate={{ opacity: 1, scale: 1 }}
              exit={{ opacity: 0, scale: 0.95 }}
              className="space-y-4 flex-1 flex flex-col justify-between"
            >
              <div>
                <span className="text-[10px] font-mono font-bold uppercase tracking-wider text-accent-orange bg-[#ff7a00]/10 px-2 py-0.5 rounded border border-[#ff7a00]/10 text-glow">Stage 1: Patch Connections</span>
                <h4 className="text-base font-display font-black text-white mt-2">Connect the Signal Chain</h4>
                <p className="text-xs text-slate-300 mt-1">
                  "You need a bass guitar; an amplifier and a cord to connect them." Connect your gear below!
                </p>

                {/* Simulated physical patch components */}
                <div className="grid grid-cols-3 gap-3.5 mt-5">
                  <button
                    onClick={() => {
                      setHwConnections(p => ({ ...p, bassPlugged: !p.bassPlugged }));
                      playBassNote(2, 0, 0.4);
                    }}
                    className={`p-4 border rounded-xl text-center transition-all cursor-pointer flex flex-col items-center justify-center gap-2
                      ${hwConnections.bassPlugged 
                        ? 'bg-accent-orange/15 border-accent-orange text-accent-orange text-glow shadow-[0_0_15px_rgba(255,122,0,0.1)] font-bold' 
                        : 'bg-black/40 border-white/5 text-slate-500 hover:border-white/10'}
                    `}
                  >
                    <span className="text-2xl filter drop-shadow-sm">🎸</span>
                    <span className="text-xs font-bold font-mono">1. Bass Cable Jack</span>
                    <span className="text-[9px] uppercase font-mono tracking-wider">{hwConnections.bassPlugged ? 'Connected' : 'Disconnected'}</span>
                  </button>

                  <button
                    onClick={() => {
                      setHwConnections(p => ({ ...p, cordPlugged: !p.cordPlugged }));
                      playBassNote(1, 0, 0.4);
                    }}
                    className={`p-4 border rounded-xl text-center transition-all cursor-pointer flex flex-col items-center justify-center gap-2
                      ${hwConnections.cordPlugged 
                        ? 'bg-accent-orange/15 border-accent-orange text-accent-orange text-glow shadow-[0_0_15px_rgba(255,122,0,0.1)] font-bold' 
                        : 'bg-black/40 border-white/5 text-slate-500 hover:border-white/10'}
                    `}
                  >
                    <span className="text-2xl filter drop-shadow-sm">🔌</span>
                    <span className="text-xs font-bold font-mono">2. 1/4" Instrument Cord</span>
                    <span className="text-[9px] uppercase font-mono tracking-wider">{hwConnections.cordPlugged ? 'Linked' : 'Broken'}</span>
                  </button>

                  <button
                    onClick={() => {
                      setHwConnections(p => ({ ...p, ampPlugged: !p.ampPlugged }));
                      playBassNote(3, 0, 0.4);
                    }}
                    className={`p-4 border rounded-xl text-center transition-all cursor-pointer flex flex-col items-center justify-center gap-2
                      ${hwConnections.ampPlugged 
                        ? 'bg-accent-orange/15 border-accent-orange text-accent-orange text-glow shadow-[0_0_15px_rgba(255,122,0,0.1)] font-bold' 
                        : 'bg-black/40 border-white/5 text-slate-500 hover:border-white/10'}
                    `}
                  >
                    <span className="text-2xl filter drop-shadow-sm">🔊</span>
                    <span className="text-xs font-bold font-mono">3. Amp Cabinet Input</span>
                    <span className="text-[9px] uppercase font-mono tracking-wider">{hwConnections.ampPlugged ? 'Powered' : 'Unplugged'}</span>
                  </button>
                </div>
              </div>

              <div className="pt-4 flex justify-between items-center border-t border-white/5">
                <span className="text-xs text-slate-500">Must activate all three components</span>
                <button
                  disabled={!checkHardwareReady()}
                  onClick={() => {
                    setScore(score + 50);
                    setActiveStage('tuning');
                  }}
                  className={`px-5 py-2.5 text-xs font-bold uppercase rounded-lg shadow-md flex items-center gap-1 cursor-pointer transition-all
                    ${checkHardwareReady()
                      ? 'bg-accent-orange hover:bg-[#ff9130] text-black active:scale-95 shadow-lg shadow-accent-orange/20'
                      : 'bg-white/5 text-slate-600 border border-white/5 cursor-not-allowed'
                    }
                  `}
                >
                  Verify Signal Chain <ArrowRight className="w-3.5 h-3.5 stroke-[2.5px]" />
                </button>
              </div>
            </motion.div>
          )}

          {/* Stage 2: Tuning Test */}
          {activeStage === 'tuning' && (
            <motion.div
              key="tuning"
              initial={{ opacity: 0, scale: 0.95 }}
              animate={{ opacity: 1, scale: 1 }}
              exit={{ opacity: 0, scale: 0.95 }}
              className="space-y-4 flex-1 flex flex-col justify-between"
            >
              <div>
                <span className="text-[10px] font-mono font-bold uppercase tracking-wider text-emerald-300 bg-emerald-500/10 px-2 py-0.5 rounded border border-emerald-500/10">Stage 2: Pitch Calibration</span>
                <h4 className="text-base font-display font-black text-white mt-2">Tune standard string roots (G - D - A - E)</h4>
                <p className="text-xs text-slate-300 mt-1">
                  Tap each peg in correct bottom-to-top tuning order: <strong>E string (Peg 4)</strong> first, then <strong>A (Peg 3)</strong>, <strong>D (Peg 2)</strong>, and <strong>G (Peg 1)</strong> to calibrate.
                </p>

                <div className="grid grid-cols-4 gap-2.5 mt-6">
                  {['Peg 1 (G)', 'Peg 2 (D)', 'Peg 3 (A)', 'Peg 4 (E)'].map((pegName, idx) => {
                    // correct sequence is peg 4, then 3, then 2, then 1 (idx 3 -> 2 -> 1 -> 0)
                    const audioIndices = [0, 1, 2, 3]; // G, D, A, E
                    return (
                      <button
                        key={idx}
                        onClick={() => {
                          playBassNote(audioIndices[idx], 0, 1.2);
                          setScore(s => s + 10);
                        }}
                        className="py-4 bg-black/40 hover:bg-white/5 active:bg-accent-orange active:text-black border border-white/5 rounded-xl font-mono text-xs font-bold text-slate-200 transition-all flex flex-col items-center gap-1.5 cursor-pointer hover:border-accent-orange/40"
                      >
                        <span className="text-slate-500 text-[10px]">🛠️ PEGI</span>
                        <span className="text-accent-orange font-bold text-glow">{pegName.split(' ')[2]}</span>
                      </button>
                    );
                  })}
                </div>
              </div>

              <div className="pt-4 flex justify-between items-center border-t border-white/5">
                <span className="text-xs text-slate-500 font-mono">Standard standard reference calibrated</span>
                <button
                  onClick={() => {
                    setScore(score + 40);
                    setActiveStage('groove');
                  }}
                  className="px-5 py-2.5 bg-accent-orange hover:bg-[#ff9130] text-black text-xs font-bold uppercase rounded-lg shadow-lg shadow-accent-orange/20 flex items-center gap-1 cursor-pointer transition-transform active:scale-95"
                >
                  Initiate Count-In <ArrowRight className="w-3.5 h-3.5 stroke-[2.5px]" />
                </button>
              </div>
            </motion.div>
          )}

          {/* Stage 3: Drummer Count-In groove locker */}
          {activeStage === 'groove' && (
            <motion.div
              key="groove"
              initial={{ opacity: 0, scale: 0.95 }}
              animate={{ opacity: 1, scale: 1 }}
              exit={{ opacity: 0, scale: 0.95 }}
              className="space-y-4 flex-1 flex flex-col justify-between"
            >
              <div>
                <span className="text-[10px] font-mono font-bold uppercase tracking-wider text-rose-300 bg-rose-500/10 px-2 py-0.5 rounded border border-rose-500/10">Stage 3: Count-In Tempo</span>
                <h4 className="text-base font-display font-black text-white mt-1">Alternating Beat Sync</h4>
                <p className="text-xs text-slate-300 mt-1">
                  The drummer is counting you in: "One, Two, Three, Four!" Tap the count-in button on time to lock the rhythmic alignment.
                </p>

                <div className="flex flex-col items-center justify-center p-6 bg-black/40 border border-white/5 rounded-xl mt-4">
                  <div className="flex justify-center gap-3 mb-4">
                    {[1, 2, 3, 4].map((step) => (
                      <div
                        key={step}
                        className={`w-10 h-10 rounded-full flex items-center justify-center font-mono text-sm font-bold border transition-all
                          ${countDownStep >= step 
                            ? 'bg-accent-orange text-black border-yellow-200 shadow-[0_0_10px_rgba(255,122,0,0.5)] scale-105 font-black' 
                            : 'bg-black/80 text-slate-600 border-white/5'
                          }
                        `}
                      >
                        {step}
                      </div>
                    ))}
                  </div>

                  <p className="text-xs font-mono text-slate-300 mb-3">{grooveMsg}</p>

                  <button
                    onClick={handleBeatingClick}
                    type="button"
                    className="w-full max-w-[200px] py-4 rounded-xl bg-gradient-to-r from-accent-orange to-orange-500 text-black font-black uppercase tracking-wider text-sm shadow-lg shadow-accent-orange/20 hover:brightness-110 active:scale-95 transition-all text-center cursor-pointer"
                  >
                    {countDownStep === 4 ? 'SHRED ROOT!' : 'TAP NEXT BEAT'}
                  </button>
                </div>
              </div>

              <div className="pt-4 flex justify-between items-center border-t border-white/5">
                <span className="text-xs text-slate-500">Perfect alignment achieves maximum groove score</span>
                <button
                  disabled={!grooveLocked}
                  onClick={() => setActiveStage('stage')}
                  className={`px-5 py-2.5 text-xs font-bold uppercase rounded-lg shadow-md flex items-center gap-1 cursor-pointer transition-all
                    ${grooveLocked
                      ? 'bg-accent-orange hover:bg-[#ff9130] text-black active:scale-95 shadow-lg shadow-accent-orange/20'
                      : 'bg-white/5 text-slate-600 border border-white/5 cursor-not-allowed'
                    }
                  `}
                >
                  Go to Stage <ArrowRight className="w-3.5 h-3.5 stroke-[2.5px]" />
                </button>
              </div>
            </motion.div>
          )}

          {/* Stage 4: Talent Show Showcase! */}
          {activeStage === 'stage' && (
            <motion.div
              key="stage"
              initial={{ opacity: 0, y: 20 }}
              animate={{ opacity: 1, y: 0 }}
              exit={{ opacity: 0, y: -20 }}
              className="space-y-4 flex-1 flex flex-col justify-between"
            >
              <div className="text-center space-y-3 relative overflow-hidden p-6 bg-black/40 rounded-2xl border border-accent-orange/20">
                
                {/* Visual confetti particles simulation on finish */}
                <div className="absolute inset-0 flex justify-center items-center pointer-events-none opacity-20">
                  <span className="animate-ping absolute inline-flex h-32 w-32 rounded-full bg-accent-orange opacity-75" />
                  <span className="animate-pulse absolute inline-flex h-44 w-44 rounded-full bg-orange-500 opacity-40 animate-delay-200" />
                </div>

                <div className="inline-flex p-3 bg-accent-orange/10 text-accent-orange rounded-full mb-1 border border-accent-orange/20">
                  <Sparkles className="w-8 h-8 animate-spin" />
                </div>

                <h3 className="text-2xl font-display font-black text-white text-glow">
                  🎸 TALENT SHOW PERFORMANCE SUCCEEDED! 🌟
                </h3>
                <p className="text-xs text-slate-300 max-w-lg mx-auto leading-relaxed">
                  "Me and my friends carried out a clean set of 5 songs, and they loved it! My classmates and teachers thought I did great. Having enough consistent research and practice showed me that anyone can make high achievements!"
                </p>

                {/* Simulated crowd interactive Applause counter */}
                <div className="pt-4 flex flex-col items-center">
                  <div className="text-[10px] font-mono text-slate-500 uppercase tracking-widest">Interactive Class Applause Counter</div>
                  
                  <div className="flex items-center gap-3.5 mt-2">
                    <button
                      onClick={() => {
                        setApplauseCount(p => p + 1);
                        playBassNote(0, 5, 0.35); // quick melody beep
                      }}
                      className="px-4 py-2 bg-white/5 hover:bg-white/10 hover:text-accent-orange active:scale-95 transition-all text-white border border-white/5 text-xs font-bold rounded-full flex items-center gap-1.5 shadow-md cursor-pointer"
                    >
                      <Heart className="w-3.5 h-3.5 text-rose-500 fill-rose-500" /> Applaud Band!
                    </button>
                    <span className="text-xl font-mono text-accent-orange font-bold text-glow">{applauseCount} Claps!</span>
                  </div>
                </div>
              </div>

              <div className="pt-4 flex justify-between items-center border-t border-white/5">
                <span className="text-xs text-slate-500 font-semibold font-mono text-emerald-400 text-glow">Perfect Calibration: {score} Points!</span>
                <button
                  onClick={resetGame}
                  className="px-4 py-2 border border-white/10 hover:border-white/20 text-slate-300 hover:text-white rounded-lg text-xs font-bold uppercase transition-all cursor-pointer font-mono"
                >
                  Restart Stage Prep Mode
                </button>
              </div>
            </motion.div>
          )}

        </AnimatePresence>
      </div>
    </div>
  );
}
