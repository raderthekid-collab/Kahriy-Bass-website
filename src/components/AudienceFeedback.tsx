import React, { useState, useEffect } from 'react';
import { FeedbackReview } from '../types';
import { MessageSquare, Star, Send, Award, HelpCircle, GraduationCap } from 'lucide-react';
import { motion, AnimatePresence } from 'motion/react';

const PRE_POPULATED_REVIEWS: FeedbackReview[] = [
  {
    id: 'rev-1',
    name: 'Mr. Harrison',
    role: 'Teacher',
    rating: 5,
    message: 'Outstanding physical and educational research framework, Kahriy! Organizing the website from beginner alignment mechanics up to music scales completely prevents students from rushing or setting up bad techniques. Highly commended project.',
    date: '2026-05-24'
  },
  {
    id: 'rev-2',
    name: 'Layla Owens',
    role: 'Classmate',
    rating: 5,
    message: 'Bro, playing with the band at the school talent show was absolutely legendary! Your bass pocket was so locked-in. This website tabs is how I am teaching my little brothers to play!',
    date: '2026-05-26'
  },
  {
    id: 'rev-3',
    name: 'Devon Miller (Talent Show Drummer)',
    role: 'Classmate',
    rating: 5,
    message: 'The tempo sequencer and metronome count-in simulator is epic. As a drummer, I appreciate a bass player who locks right on counts 1, 2, 3, 4! Big props on putting this guide together.',
    date: '2026-05-28'
  }
];

export default function AudienceFeedback() {
  const [reviews, setReviews] = useState<FeedbackReview[]>(() => {
    const saved = localStorage.getItem('kahriy_bass_audience_reviews');
    if (saved) {
      try {
        return JSON.parse(saved);
      } catch (e) {
        return PRE_POPULATED_REVIEWS;
      }
    }
    return PRE_POPULATED_REVIEWS;
  });

  const [inputName, setInputName] = useState<string>('');
  const [inputRole, setInputRole] = useState<'Classmate' | 'Teacher' | 'Guest'>('Classmate');
  const [ratingVal, setRatingVal] = useState<number>(5);
  const [msgInput, setMsgInput] = useState<string>('');

  useEffect(() => {
    localStorage.setItem('kahriy_bass_audience_reviews', JSON.stringify(reviews));
  }, [reviews]);

  const handleSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    if (!inputName.trim() || !msgInput.trim()) return;

    const newReview: FeedbackReview = {
      id: `rev-${Date.now()}`,
      name: inputName,
      role: inputRole,
      rating: ratingVal,
      message: msgInput,
      date: new Date().toISOString().split('T')[0]
    };

    setReviews([newReview, ...reviews]);
    setInputName('');
    setMsgInput('');
    setRatingVal(5);
  };

  const roleLabels = {
    'Teacher': 'bg-indigo-505/10 text-indigo-300 border border-indigo-500/20',
    'Classmate': 'bg-emerald-500/10 text-emerald-300 border border-emerald-500/20',
    'Guest': 'bg-white/5 text-slate-400 border border-white/5'
  };

  return (
    <div className="glass-card rounded-2xl p-6 shadow-2xl backdrop-blur-md" id="audience-reviews-section">
      <div className="flex flex-col md:flex-row md:items-center justify-between gap-4 mb-6">
        <div>
          <span className="text-xs font-mono text-accent-orange uppercase tracking-widest font-bold flex items-center gap-1.5 text-glow">
            <MessageSquare className="w-3.5 h-3.5" /> Audience Validation
          </span>
          <h2 className="text-2xl font-display font-black text-white mt-1">
            Teacher & Classmate Feedback Hub
          </h2>
          <p className="text-sm text-slate-300 mt-1">
            "My primary audience was my class and teacher. They thought I did great, validating my structure success criteria!"
          </p>
        </div>
      </div>

      <div className="grid grid-cols-1 lg:grid-cols-12 gap-6">
        
        {/* Guestbook Submission Form (Left / Upper) */}
        <div className="lg:col-span-5 h-fit bg-black/25 border border-white/5 p-5 rounded-xl">
          <h3 className="text-md font-display font-bold text-white mb-4 flex items-center gap-1.5">
            <Send className="w-4 h-4 text-accent-orange" /> Sign Kahriy's Lesson Guestbook
          </h3>

          <form onSubmit={handleSubmit} className="space-y-4">
            <div>
              <label className="text-[10px] font-mono text-slate-400 block mb-1">Your Full Name</label>
              <input
                type="text"
                required
                value={inputName}
                onChange={(e) => setInputName(e.target.value)}
                placeholder="Ex. Mr. Harrison or classmate friend"
                className="w-full bg-black/40 border border-white/5 rounded-lg text-sm text-white px-3 py-2 focus:outline-none focus:ring-1 focus:ring-accent-orange/45 placeholder-slate-600 transition-colors"
              />
            </div>

            <div className="grid grid-cols-2 gap-3">
              <div>
                <label className="text-[10px] font-mono text-slate-400 block mb-1">Your Role / Group</label>
                <select
                  value={inputRole}
                  onChange={(e) => setInputRole(e.target.value as any)}
                  className="w-full bg-black/40 border border-white/5 rounded-lg text-xs text-white px-3 py-2.5 focus:outline-none focus:ring-1 focus:ring-accent-orange/45 transition-colors cursor-pointer"
                >
                  <option value="Classmate" className="bg-[#0c0c0c] text-white">Classmate</option>
                  <option value="Teacher" className="bg-[#0c0c0c] text-white">Teacher / Instructor</option>
                  <option value="Guest" className="bg-[#0c0c0c] text-white">External Guest</option>
                </select>
              </div>

              <div>
                <label className="text-[10px] font-mono text-slate-400 block mb-1">Star Assessment</label>
                <div className="flex gap-1.5 py-1 pt-2 h-9 items-center justify-center bg-black/40 border border-white/5 rounded-lg">
                  {[1, 2, 3, 4, 5].map((starIdx) => (
                    <button
                      key={starIdx}
                      type="button"
                      onClick={() => setRatingVal(starIdx)}
                      className="focus:outline-none cursor-pointer"
                    >
                      <Star 
                        className={`w-4 h-4 transition-transform hover:scale-110 active:scale-95 ${starIdx <= ratingVal ? 'text-accent-orange fill-accent-orange' : 'text-slate-600'}`} 
                      />
                    </button>
                  ))}
                </div>
              </div>
            </div>

            <div>
              <label className="text-[10px] font-mono text-slate-400 block mb-1">Your Honest Review Message</label>
              <textarea
                required
                rows={3}
                value={msgInput}
                onChange={(e) => setMsgInput(e.target.value)}
                placeholder="Ex. Loved how easy the scale box finger markings were! This helped my coordination instantly."
                className="w-full bg-black/40 border border-white/5 rounded-lg text-xs text-white p-2.5 focus:outline-none focus:ring-1 focus:ring-accent-orange/45 placeholder-slate-600 leading-relaxed transition-colors"
              />
            </div>

            <button
              type="submit"
              className="w-full py-2.5 bg-accent-orange hover:bg-[#ff9130] active:scale-[0.98] transition-all text-black font-black uppercase rounded-lg text-xs shadow-lg shadow-accent-orange/20 flex items-center justify-center gap-1.5 cursor-pointer"
            >
              Post Assessment message
            </button>
          </form>
        </div>

        {/* Live Testimonials Scroll List (Right / Lower) */}
        <div className="lg:col-span-7 space-y-4">
          <div className="bg-black/25 border border-white/5 p-5 rounded-xl">
            <h3 className="text-md font-display font-bold text-white mb-4 flex items-center gap-2">
              📜 Verified Classroom Testimonials
            </h3>

            <div className="space-y-4 max-h-[385px] overflow-y-auto scrollbar-thin pr-1">
              <AnimatePresence initial={false}>
                {reviews.map((rev) => (
                  <motion.div
                    key={rev.id}
                    initial={{ opacity: 0, y: 10 }}
                    animate={{ opacity: 1, y: 0 }}
                    exit={{ opacity: 0, y: -10 }}
                    className="p-3.5 bg-white/[0.01]/80 rounded-xl border border-white/5 space-y-2 flex flex-col justify-between hover:bg-white/[0.02] hover:border-white/10 transition-colors"
                  >
                    <div className="flex flex-wrap items-center justify-between gap-2.5">
                      <div className="flex items-center gap-2">
                        <GraduationCap className="w-5 h-5 text-accent-orange filter drop-shadow-[0_0_3px_rgba(255,122,0,0.4)]" />
                        <div>
                          <h5 className="text-xs font-bold text-white leading-none">{rev.name}</h5>
                          <span className={`inline-block text-[8px] font-mono px-1.5 py-0.2 rounded mt-1 border leading-none ${roleLabels[rev.role]}`}>
                            {rev.role}
                          </span>
                        </div>
                      </div>

                      {/* Display absolute matching star count */}
                      <div className="flex gap-0.5">
                        {Array.from({ length: 5 }).map((_, i) => (
                          <Star 
                            key={i} 
                            className={`w-3 h-3 ${i < rev.rating ? 'text-accent-orange fill-accent-orange' : 'text-slate-700'}`} 
                          />
                        ))}
                      </div>
                    </div>

                    <p className="text-[11px] text-slate-300 italic leading-relaxed pl-1 pt-1 break-words">
                      "{rev.message}"
                    </p>

                    <div className="text-right">
                      <span className="text-[9px] font-mono text-slate-500 font-medium">{rev.date}</span>
                    </div>
                  </motion.div>
                ))}
              </AnimatePresence>
            </div>
          </div>
        </div>

      </div>
    </div>
  );
}
