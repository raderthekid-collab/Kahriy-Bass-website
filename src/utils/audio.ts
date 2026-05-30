/**
 * Web Audio API Bass Guitar Synthesizer
 * Provides realistic plucked bass tones
 */

let audioCtx: AudioContext | null = null;

// Base frequencies for open strings: G2, D2, A1, E1
// Standard electric bass is tuned an octave below the bottom 4 strings of a guitar
const BASE_PITCHES = [
  98.00, // String 0 (G2)
  73.42, // String 1 (D2)
  55.00, // String 2 (A1)
  41.20, // String 3 (E1)
];

const STRING_NAMES = ["G", "D", "A", "E"];

export function getAudioContext(): AudioContext {
  if (!audioCtx) {
    audioCtx = new (window.AudioContext || (window as any).webkitAudioContext)();
  }
  if (audioCtx.state === "suspended") {
    audioCtx.resume();
  }
  return audioCtx;
}

/**
 * Calculates the frequency of a bass note given a string and a fret
 */
export function getFrequency(stringIndex: number, fret: number): number {
  if (stringIndex < 0 || stringIndex >= BASE_PITCHES.length) return 110;
  return BASE_PITCHES[stringIndex] * Math.pow(2, fret / 12);
}

/**
 * Get the letter note name from string and fret (standard tuning)
 */
export function getNoteName(stringIndex: number, fret: number): string {
  const notes = ["C", "C#", "D", "D#", "E", "F", "F#", "G", "G#", "A", "A#", "B"];
  const stringRoots = [
    7,  // G is the 7th index starting from C (C=0)
    2,  // D is 2
    9,  // A is 9
    4,  // E is 4
  ];

  if (stringIndex < 0 || stringIndex >= 4) return "";
  const rootIndex = stringRoots[stringIndex];
  const absoluteIndex = (rootIndex + fret) % 12;
  const octaveOffset = Math.floor((rootIndex + fret) / 12);
  
  // Base octaves: G is octave 2, D is 2, A is 1, E is 1
  const startOctaves = [2, 2, 1, 1];
  const octave = startOctaves[stringIndex] + octaveOffset;
  
  return `${notes[absoluteIndex]}${octave}`;
}

/**
 * Simulates plucking a bass string
 */
export function playBassNote(stringIndex: number, fret: number, durationSeconds: number = 0.8) {
  try {
    const ctx = getAudioContext();
    const frequency = getFrequency(stringIndex, fret);
    
    // Prevent extremely loud frequencies or glitches
    if (!frequency || isNaN(frequency)) return;

    const osc = ctx.createOscillator();
    const subOsc = ctx.createOscillator();
    const gainNode = ctx.createGain();
    const filter = ctx.createBiquadFilter();

    // 1. Warm Analog Low-pass Filter to cut high sizzle and get fat bass tones
    filter.type = "lowpass";
    filter.frequency.setValueAtTime(280, ctx.currentTime);
    // Envelope for filter cutoff to give "mwah" sound to the pluck
    filter.frequency.exponentialRampToValueAtTime(80, ctx.currentTime + durationSeconds);
    filter.Q.setValueAtTime(3, ctx.currentTime);

    // 2. Main pluck oscillator (Triangle wave gives smooth wood/string body)
    osc.type = "triangle";
    osc.frequency.setValueAtTime(frequency, ctx.currentTime);

    // 3. Sub-oscillator (Sine wave adds thick sub-bass resonance)
    subOsc.type = "sine";
    subOsc.frequency.setValueAtTime(frequency, ctx.currentTime);

    // 4. Volume Pluck Envelope
    const now = ctx.currentTime;
    gainNode.gain.setValueAtTime(0, now);
    // Instant attack for the pluck sound
    gainNode.gain.linearRampToValueAtTime(0.42, now + 0.015);
    // Decay curve
    gainNode.gain.exponentialRampToValueAtTime(0.12, now + 0.22);
    gainNode.gain.exponentialRampToValueAtTime(0.001, now + durationSeconds);

    // Connections
    osc.connect(filter);
    subOsc.connect(filter);
    filter.connect(gainNode);
    gainNode.connect(ctx.destination);

    // Start & Stop
    osc.start(now);
    subOsc.start(now);
    osc.stop(now + durationSeconds);
    subOsc.stop(now + durationSeconds);
  } catch (error) {
    console.warn("Audio initiation failed: Please click on the screen first to unlock browser audio capability.", error);
  }
}
