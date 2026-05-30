import React, { useState, useEffect, useRef } from 'react';
import { Song, TabNote } from '../types';
import { playBassNote } from '../utils/audio';
import { Music, Play, Pause, RotateCcw, Flame, CheckCircle, Sliders, ChevronRight } from 'lucide-react';
import { motion, AnimatePresence } from 'motion/react';

// Exactly 6 progressive beginner bass songs to teach users to play 5+ songs in 2 months.
// G is string 0, D is string 1, A is string 2, E is string 3
const COMPLETED_SONGS: Song[] = [
  {
    id: 'song-1',
    title: 'Stand By Me',
    artist: 'Ben E. King',
    difficulty: 'Rookie',
    description: 'The most famous, soothing acoustic bassline in music history. Repetitive and highly rewarding for timing.',
    tempo: 110,
    tips: [
      'Focus strictly on steady quarter notes.',
      'Pluck gently and allow the open A string to ring out full and warm.',
      'Alternate plucking hand fingers (Index/Middle) between G and D notes.'
    ],
    tabs: [
      { stringIndex: 2, fret: 0, duration: 1, pitchName: 'A1' },
      { stringIndex: 2, fret: 0, duration: 1, pitchName: 'A1' },
      { stringIndex: 2, fret: 4, duration: 1, pitchName: 'C#2' },
      { stringIndex: 3, fret: 2, duration: 1, pitchName: 'F#1' },
      { stringIndex: 3, fret: 2, duration: 1, pitchName: 'F#1' },
      { stringIndex: 3, fret: 2, duration: 1, pitchName: 'F#1' },
      { stringIndex: 3, fret: 0, duration: 1, pitchName: 'E1' },
      { stringIndex: 3, fret: 2, duration: 1, pitchName: 'F#1' },
      { stringIndex: 2, fret: 0, duration: 1, pitchName: 'A1' },
      { stringIndex: 2, fret: 0, duration: 1, pitchName: 'A1' },
      { stringIndex: 2, fret: 0, duration: 1, pitchName: 'A1' },
      { stringIndex: 1, fret: 0, duration: 1, pitchName: 'D2' },
      { stringIndex: 1, fret: 0, duration: 1, pitchName: 'D2' },
      { stringIndex: 3, fret: 0, duration: 1, pitchName: 'E1' },
      { stringIndex: 3, fret: 0, duration: 1, pitchName: 'E1' },
      { stringIndex: 2, fret: 0, duration: 1, pitchName: 'A1' },
    ]
  },
  {
    id: 'song-2',
    title: 'Seven Nation Army',
    artist: 'The White Stripes',
    difficulty: 'Rookie',
    description: 'An absolute beginner grail. Although it sounds like a heavy guitar in the track, it is actually played as a simple rhythmic lead.',
    tempo: 120,
    tips: [
      'Use your Index finger for fret 7 (E) and Pinky for fret 10 (G).',
      'The rhythmic gap after the second note is important. Do not rush it!',
      'Mute the string with your fretting hand right after each note closes.'
    ],
    tabs: [
      { stringIndex: 2, fret: 7, duration: 1.5, pitchName: 'E2' },
      { stringIndex: 2, fret: 7, duration: 0.5, pitchName: 'E2' },
      { stringIndex: 2, fret: 10, duration: 0.75, pitchName: 'G2' },
      { stringIndex: 2, fret: 7, duration: 0.75, pitchName: 'E2' },
      { stringIndex: 2, fret: 5, duration: 0.5, pitchName: 'D2' },
      { stringIndex: 2, fret: 3, duration: 1, pitchName: 'C2' },
      { stringIndex: 2, fret: 2, duration: 2, pitchName: 'B1' },
    ]
  },
  {
    id: 'song-3',
    title: 'Another One Bites the Dust',
    artist: 'Queen',
    difficulty: 'Easy Groove',
    description: 'Deacon John’s legendary funk groove centered around deep open E strings. Instant floor filler.',
    tempo: 112,
    tips: [
      'The three rapid open E strings are played as energetic staccato bursts.',
      'Mute early with your palm to keep the space between plucks completely quiet.',
      'Line up your hits precisely on the kick-drum beats.'
    ],
    tabs: [
      { stringIndex: 3, fret: 0, duration: 0.5, pitchName: 'E1' },
      { stringIndex: 3, fret: 0, duration: 0.5, pitchName: 'E1' },
      { stringIndex: 3, fret: 0, duration: 1, pitchName: 'E1' },
      { stringIndex: 3, fret: 0, duration: 1, pitchName: 'E1' },
      { stringIndex: 3, fret: 3, duration: 0.5, pitchName: 'G1' },
      { stringIndex: 3, fret: 0, duration: 0.5, pitchName: 'E1' },
      { stringIndex: 2, fret: 0, duration: 1, pitchName: 'A1' },
      { stringIndex: 2, fret: 3, duration: 1, pitchName: 'C2' },
      { stringIndex: 2, fret: 5, duration: 2, pitchName: 'D2' },
    ]
  },
  {
    id: 'song-4',
    title: 'With or Without You',
    artist: 'U2',
    difficulty: 'Easy Groove',
    description: 'Learn to play the ultimate 4-chord bass flow. Teaches horizontal hand movement across the neck.',
    tempo: 110,
    tips: [
      'Play straight driving eighth notes consistently without shifting speed.',
      'Listen closely to how each root transition gives color to the guitars.',
      'Keep your wrists relaxed to prevent fatigue during long plays.'
    ],
    tabs: [
      { stringIndex: 1, fret: 0, duration: 2, pitchName: 'D2' },
      { stringIndex: 1, fret: 0, duration: 2, pitchName: 'D2' },
      { stringIndex: 2, fret: 0, duration: 2, pitchName: 'A1' },
      { stringIndex: 2, fret: 0, duration: 2, pitchName: 'A1' },
      { stringIndex: 3, fret: 2, duration: 2, pitchName: 'F#1' },
      { stringIndex: 3, fret: 2, duration: 2, pitchName: 'F#1' },
      { stringIndex: 3, fret: 3, duration: 2, pitchName: 'G1' },
      { stringIndex: 3, fret: 3, duration: 2, pitchName: 'G1' },
    ]
  },
  {
    id: 'song-5',
    title: 'Feel Good Inc',
    artist: 'Gorillaz',
    difficulty: 'Stage Ready',
    description: 'A rich, swaggering alternative hip-hop hook. Excels fretting muscles with slide leaps.',
    tempo: 120,
    tips: [
      'Uses half-step flat notes. Focus on staying in the tight pocket.',
      'Slide smoothly between the A1 and C#2 notes for that greasy sliding feel.',
      'Keep the rhythmic bounces bouncy. Do not drag the tempo.'
    ],
    tabs: [
      { stringIndex: 2, fret: 1, duration: 1, pitchName: 'A#1' },
      { stringIndex: 2, fret: 1, duration: 0.5, pitchName: 'A#1' },
      { stringIndex: 2, fret: 4, duration: 1.5, pitchName: 'C2' },
      { stringIndex: 2, fret: 1, duration: 1, pitchName: 'A#1' },
      { stringIndex: 3, fret: 4, duration: 1, pitchName: 'G#1' },
      { stringIndex: 3, fret: 2, duration: 1, pitchName: 'F#1' },
      { stringIndex: 3, fret: 1, duration: 2, pitchName: 'F1' },
    ]
  },
  {
    id: 'song-6',
    title: 'La Bamba',
    artist: 'Ritchie Valens',
    difficulty: 'Stage Ready',
    description: 'A classic major key arpeggio study. This high-energy Latin rock walk requires clean string jumps.',
    tempo: 130,
    tips: [
      'This song is faster! Start practice at 70 BPM and increment slowly.',
      'This teaches the arpeggio box (Root -> Major Third -> Fifth) across the strings.',
      'Pull through clean string jumps without picking overlapping noise.'
    ],
    tabs: [
      { stringIndex: 2, fret: 3, duration: 1, pitchName: 'C2' },
      { stringIndex: 2, fret: 2, duration: 1, pitchName: 'E1' },
      { stringIndex: 1, fret: 3, duration: 1, pitchName: 'F2' },
      { stringIndex: 1, fret: 2, duration: 1, pitchName: 'A1' },
      { stringIndex: 3, fret: 3, duration: 1.5, pitchName: 'G1' },
      { stringIndex: 1, fret: 0, duration: 0.5, pitchName: 'D2' },
      { stringIndex: 1, fret: 2, duration: 1, pitchName: 'F#2' },
      { stringIndex: 1, fret: 3, duration: 1, pitchName: 'G2' },
    ]
  }
];

export default function SongLessons() {
  const [selectedSongId, setSelectedSongId] = useState<string>('song-1');
  const [isPlaying, setIsPlaying] = useState<boolean>(false);
  const [currentNoteIndex, setCurrentNoteIndex] = useState<number>(-1);
  const [userBpm, setUserBpm] = useState<number>(0);
  const [practicedSongs, setPracticedSongs] = useState<Record<string, 'practicing' | 'mastered' | 'none'>>(() => {
    const saved = localStorage.getItem('kahriy_bass_song_progress');
    return saved ? JSON.parse(saved) : {};
  });

  const timerRef = useRef<number | null>(null);
  const currentSong = COMPLETED_SONGS.find(s => s.id === selectedSongId) || COMPLETED_SONGS[0];

  // Set initial BPM when song changes
  useEffect(() => {
    setUserBpm(currentSong.tempo);
    stopPlayback();
  }, [selectedSongId]);

  // Persist song checklist in storage
  const toggleSongStatus = (songId: string, status: 'practicing' | 'mastered') => {
    const updated = {
      ...practicedSongs,
      [songId]: practicedSongs[songId] === status ? 'none' : status
    };
    setPracticedSongs(updated);
    localStorage.setItem('kahriy_bass_song_progress', JSON.stringify(updated));
  };

  // Safe cleaner
  const stopPlayback = () => {
    if (timerRef.current) {
      window.clearTimeout(timerRef.current);
      timerRef.current = null;
    }
    setIsPlaying(false);
    setCurrentNoteIndex(-1);
  };

  useEffect(() => {
    return () => {
      if (timerRef.current) window.clearTimeout(timerRef.current);
    };
  }, []);

  // Play sequencer note loop
  const triggerSeqLoop = (idx: number) => {
    if (!isPlaying) return;
    const songNotes = currentSong.tabs;
    
    if (idx >= songNotes.length) {
      // Loop or stop
      setCurrentNoteIndex(-1);
      triggerSeqLoop(0); // restart loop
      return;
    }

    setCurrentNoteIndex(idx);
    const activeNote = songNotes[idx];
    
    // Play the physical note
    playBassNote(activeNote.stringIndex, activeNote.fret, activeNote.duration * (60 / userBpm) * 0.95);

    // Calculate delay milliseconds before next note triggers based on BPM
    const delayTime = activeNote.duration * (60 / userBpm) * 1000;
    
    timerRef.current = window.setTimeout(() => {
      triggerSeqLoop(idx + 1);
    }, delayTime);
  };

  // Trigger Play Pause
  const handlePlayToggle = () => {
    if (isPlaying) {
      stopPlayback();
    } else {
      setIsPlaying(true);
      // Give browser brief window to align before starting loop
      setTimeout(() => {
        setIsPlaying(true);
      }, 50);
    }
  };

  // Run side effect to kick off sequencer when status changes to true
  useEffect(() => {
    if (isPlaying) {
      triggerSeqLoop(0);
    } else {
      if (timerRef.current) {
        window.clearTimeout(timerRef.current);
        timerRef.current = null;
      }
    }
  }, [isPlaying]);  const difficultyColors = {
    'Rookie': 'bg-emerald-500/10 text-emerald-300 border border-emerald-500/20',
    'Easy Groove': 'bg-accent-orange/10 text-accent-orange border border-accent-orange/20 text-glow',
    'Stage Ready': 'bg-rose-500/10 text-rose-300 border border-rose-500/20'
  };

  const stringLabels = ["G", "D", "A", "E"];

  return (
    <div className="glass-card rounded-2xl p-6 shadow-2xl backdrop-blur-md" id="classroom-songs-section">
      <div className="flex flex-col md:flex-row md:items-center justify-between gap-4 mb-6">
        <div>
          <span className="text-xs font-mono text-accent-orange uppercase tracking-widest font-bold flex items-center gap-1.5 text-glow">
            <Music className="w-3.5 h-3.5" /> Stage Repertoire Classroom
          </span>
          <h2 className="text-2xl font-display font-black text-white mt-1">
            Learn 6 Progressive Master Riffs
          </h2>
          <p className="text-sm text-slate-300 mt-1">
            "Kahriy's structure: play more than 5 classic hits in under 2 months with live audio-backed tablature runners!"
          </p>
        </div>

        {/* Master count display */}
        <div className="bg-white/[0.01] border border-white/5 px-4 py-2 rounded-xl flex items-center gap-3">
          <Flame className="w-5 h-5 text-accent-orange filter drop-shadow-[0_0_5px_rgba(255,122,0,0.5)]" />
          <div>
            <div className="text-[10px] font-mono text-slate-400">Classroom Target</div>
            <div className="text-xs font-bold text-white text-glow">
              {Object.values(practicedSongs).filter(s => s === 'mastered').length} of 6 Mastered
            </div>
          </div>
        </div>
      </div>

      <div className="grid grid-cols-1 lg:grid-cols-12 gap-6">
        
        {/* Songs selector Menu */}
        <div className="lg:col-span-4 h-fit bg-black/40 rounded-xl border border-white/5 overflow-hidden divide-y divide-white/5">
          <div className="p-3 bg-white/[0.02] flex items-center justify-between">
            <h4 className="text-xs font-mono font-bold text-accent-orange uppercase tracking-wider text-glow">Song Checklist</h4>
            <span className="text-[10px] bg-white/5 text-slate-300 font-mono px-2 py-0.5 rounded border border-white/5">6 songs loaded</span>
          </div>

          <div className="max-h-[360px] overflow-y-auto">
            {COMPLETED_SONGS.map((song, idx) => {
              const isSelected = song.id === selectedSongId;
              const status = practicedSongs[song.id] || 'none';

              return (
                <button
                  key={song.id}
                  onClick={() => setSelectedSongId(song.id)}
                  className={`w-full text-left p-3.5 flex items-center justify-between gap-3 transition-colors cursor-pointer border-l-2
                    ${isSelected 
                      ? 'bg-white/5 text-white border-accent-orange font-bold' 
                      : 'hover:bg-white/[0.02] text-slate-300 border-transparent'}
                  `}
                >
                  <div className="flex-1">
                    <div className="flex items-center gap-1.5 flex-wrap">
                      <span className="text-[10px] font-mono text-slate-500 font-bold">0{idx + 1}.</span>
                      <h5 className={`text-xs font-bold leading-tight truncate max-w-[150px] ${isSelected ? 'text-accent-orange text-glow' : ''}`}>{song.title}</h5>
                      <span className={`text-[8px] font-mono px-1 py-0.2 rounded border shrink-0 ${difficultyColors[song.difficulty]}`}>
                        {song.difficulty}
                      </span>
                    </div>
                    <p className="text-[11px] text-slate-400 mt-1 line-clamp-1">{song.artist}</p>
                  </div>

                  <div className="flex items-center gap-1 shrink-0">
                    {status === 'mastered' ? (
                      <span className="w-5 h-5 flex items-center justify-center rounded-full bg-accent-orange text-black text-[10px] font-black shadow-[0_0_8px_rgba(255,122,0,0.5)]">✓</span>
                    ) : status === 'practicing' ? (
                      <span className="w-5 h-5 flex items-center justify-center rounded-full bg-[#ff7a00]/20 text-accent-orange text-[10px] border border-[#ff7a00]/30 font-bold">🔥</span>
                    ) : (
                      <span className="w-5 h-5 flex items-center justify-center rounded-full bg-black/40 border border-white/5 text-slate-600 text-[10px] font-mono">⋯</span>
                    )}
                    <ChevronRight className={`w-3.5 h-3.5 transition-transform ${isSelected ? 'rotate-90 text-accent-orange' : 'text-slate-600'}`} />
                  </div>
                </button>
              );
            })}
          </div>
        </div>

        {/* Selected Song Active Player Workspace */}
        <div className="lg:col-span-8 space-y-4">
          <div className="bg-black/20 border border-white/5 p-5 rounded-xl space-y-4 relative">
            
            <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-3 pb-3 border-b border-white/5">
              <div>
                <h3 className="text-xl font-display font-black text-white">{currentSong.title}</h3>
                <p className="text-xs text-accent-orange font-bold text-glow">{currentSong.artist}</p>
                <p className="text-xs text-slate-400 mt-1 italic">{currentSong.description}</p>
              </div>

              {/* Status toggles for study tracking */}
              <div className="flex gap-2">
                <button
                  onClick={() => toggleSongStatus(currentSong.id, 'practicing')}
                  className={`px-2.5 py-1 text-[10px] font-mono border rounded transition-all flex items-center gap-1 cursor-pointer
                    ${practicedSongs[currentSong.id] === 'practicing'
                      ? 'bg-accent-orange/20 text-accent-orange border-accent-orange/40 font-bold text-glow'
                      : 'bg-white/[0.01] text-slate-400 border-white/10 hover:border-white/20'
                    }
                  `}
                >
                  ⚡ Practicing
                </button>
                <button
                  onClick={() => toggleSongStatus(currentSong.id, 'mastered')}
                  className={`px-2.5 py-1 text-[10px] font-mono border rounded transition-all flex items-center gap-1 cursor-pointer
                    ${practicedSongs[currentSong.id] === 'mastered'
                      ? 'bg-accent-orange/25 text-white border-accent-orange/40 font-bold shadow-[0_0_10px_rgba(255,122,0,0.15)] text-glow'
                      : 'bg-white/[0.01] text-slate-400 border-white/10 hover:border-white/20'
                    }
                  `}
                >
                  ✓ Stage Ready
                </button>
              </div>
            </div>

            {/* Live Play Sequencer Dashboard Bar */}
            <div className="flex flex-wrap items-center justify-between bg-white/[0.01] border border-white/5 p-3 rounded-lg gap-4">
              <div className="flex items-center gap-2">
                <button
                  onClick={handlePlayToggle}
                  className={`p-2.5 rounded-full shadow-lg transition-transform active:scale-95 flex items-center justify-center cursor-pointer
                    ${isPlaying
                      ? 'bg-white hover:bg-slate-200 text-black shadow-[0_0_15px_rgba(255,255,255,0.3)]'
                      : 'bg-accent-orange hover:bg-[#ff9130] text-black shadow-[0_0_15px_rgba(255,122,0,0.4)]'
                    }
                  `}
                >
                  {isPlaying ? <Pause className="w-4 h-4" /> : <Play className="w-4 h-4 fill-black" />}
                </button>
                
                <button
                  onClick={stopPlayback}
                  className="p-2 border border-white/10 hover:border-accent-orange/50 text-slate-300 rounded-lg bg-white/[0.02] flex items-center justify-center transition-colors cursor-pointer"
                  title="Reset to Start"
                >
                  <RotateCcw className="w-4 h-4" />
                </button>
                
                <div className="text-xs font-mono text-slate-300 ml-1">
                  {isPlaying ? (
                    <span className="text-accent-orange animate-pulse font-bold text-glow">● STREAMING AUDIO</span>
                  ) : (
                    <span>IDLE READY</span>
                  )}
                </div>
              </div>

              {/* Tempo Config Sliders */}
              <div className="flex items-center gap-2.5">
                <Sliders className="w-3.5 h-3.5 text-slate-400" />
                <span className="text-[10px] font-mono text-slate-400">Tempo:</span>
                <input
                  type="range"
                  min="55"
                  max="180"
                  value={userBpm}
                  onChange={(e) => {
                    setUserBpm(parseInt(e.target.value));
                    if (isPlaying) stopPlayback(); // stop sound trigger changes
                  }}
                  className="w-24 accent-accent-orange cursor-pointer"
                />
                <span className="text-xs font-mono text-accent-orange font-bold text-glow min-w-[50px]">{userBpm} BPM</span>
              </div>
            </div>

            {/* Interactive Scrolling Tab Board */}
            <div className="relative bg-[#140f0d] border border-white/5 p-4 rounded-xl overflow-x-auto scrollbar-thin scrollbar-thumb-slate-800">
              
              {/* Tab grid container */}
              <div className="min-w-[580px] relative flex flex-col justify-between py-2 min-h-[140px]">
                
                {/* Visual String wires background */}
                {Array.from({ length: 4 }).map((_, i) => (
                  <div key={i} className="absolute left-[30px] right-0 h-[1px] bg-slate-400/20 z-0" style={{ top: `${i * 32 + 20}px` }} />
                ))}

                {/* 4 String labels on left margin */}
                <div className="absolute left-0 top-0 bottom-0 flex flex-col justify-between py-2 z-10 select-none">
                  {stringLabels.map((str, idx) => (
                    <div key={idx} className="w-6 text-xs text-accent-orange font-mono font-black text-center h-[32px] flex items-center justify-center text-glow">
                      {str}
                    </div>
                  ))}
                </div>

                {/* Horizontal note scroller content */}
                <div className="ml-8 relative flex items-center gap-2 z-10 w-full overflow-hidden">
                  {currentSong.tabs.map((tab, idx) => {
                    const isPassed = idx < currentNoteIndex;
                    const isActive = idx === currentNoteIndex;

                    // Absolute vertical grid positions
                    const topStyles = [4, 36, 68, 100]; // 0=G, 1=D, 2=A, 3=E
                    const yPosition = topStyles[tab.stringIndex];

                    return (
                       <div
                        key={idx}
                        className="relative flex flex-col items-center justify-center shrink-0 w-11 h-[140px] border-r border-[#ff7a00]/5"
                      >
                        {/* Interactive Note representation circle */}
                        <button
                          onClick={() => playBassNote(tab.stringIndex, tab.fret, tab.duration * (60 / userBpm))}
                          className={`absolute w-7 h-7 rounded-full flex items-center justify-center text-xs font-mono font-bold border transition-all cursor-pointer transform -translate-y-1/2
                            ${isActive
                              ? 'bg-accent-orange text-black border-yellow-200 scale-125 z-30 shadow-lg shadow-[#ff7a00]/50 font-black'
                              : isPassed
                                ? 'bg-white/[0.02] text-accent-orange/60 border-white/5'
                                : 'bg-black/60 border-white/10 hover:border-accent-orange hover:text-white text-slate-300'
                            }
                          `}
                          style={{ top: `${yPosition}px` }}
                        >
                          {tab.fret}
                        </button>

                        {/* Timing marker helper on bottom layer */}
                        <div className="absolute bottom-1 text-[8.5px] font-mono text-slate-500 font-semibold">
                          {tab.duration === 1.5 ? '3/8' : tab.duration === 0.5 ? '1/8' : '1/4'}
                        </div>

                        {/* Hover active highlight bar */}
                        {isActive && (
                          <div className="absolute inset-y-0 w-full bg-[#ff7a00]/5 border-l border-r border-[#ff7a00]/10 z-0 pointer-events-none" />
                        )}
                      </div>
                    );
                  })}
                </div>

              </div>
            </div>

            {/* Beginner Pitfall warnings from Kahriy's self-taught journey */}
            <div className="bg-accent-orange/5 rounded-xl border border-accent-orange/10 p-3.5 mt-2">
              <h5 className="text-xs font-mono font-bold text-accent-orange tracking-wider flex items-center gap-1 text-glow">
                ⚠️ Kahriy's Anti-Mistake Play Tip
              </h5>
              <p className="text-[11px] text-slate-300 mt-1 italic leading-relaxed">
                "{currentSong.tips[currentNoteIndex >= 0 ? currentNoteIndex % currentSong.tips.length : 0]}"
              </p>
            </div>

          </div>
        </div>

      </div>
    </div>
  );
}
