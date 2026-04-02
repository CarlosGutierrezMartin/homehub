import React from 'react';
import { useAppContext } from '../context/AppContext';
import { motion } from 'motion/react';
import { Trophy, ChevronDown } from 'lucide-react';
import { cn } from '../lib/utils';

export const Leaderboard: React.FC = () => {
  const { users, currentUser } = useAppContext();

  if (!currentUser) return null;

  // Sort users by points
  const sortedUsers = [...users].sort((a, b) => b.points - a.points);
  const top3 = sortedUsers.slice(0, 3);
  const rest = sortedUsers.slice(3);

  // Reorder top 3 for podium display: 2nd, 1st, 3rd
  const podium = [
    top3[1] || null,
    top3[0] || null,
    top3[2] || null,
  ];

  return (
    <div className="min-h-screen bg-slate-50 pb-24 pt-8 px-4">
      <header className="mb-8 flex justify-between items-center">
        <div className="flex items-center gap-2">
          <Trophy className="w-6 h-6 text-slate-900" />
          <h1 className="text-2xl font-bold text-slate-900">Leaderboard</h1>
        </div>
        <div className="w-10 h-10 bg-white rounded-full shadow-sm border border-slate-100 flex items-center justify-center text-xl">
          {currentUser.avatar}
        </div>
      </header>

      {/* Podium */}
      <section className="mb-12 flex justify-center items-end gap-4 h-48">
        {podium.map((user, index) => {
          if (!user) return <div key={index} className="w-24" />;
          
          const isFirst = index === 1;
          const isSecond = index === 0;
          const isThird = index === 2;
          
          const height = isFirst ? 'h-32' : isSecond ? 'h-24' : 'h-20';
          const rank = isFirst ? 1 : isSecond ? 2 : 3;
          
          return (
            <motion.div 
              key={user.id}
              initial={{ opacity: 0, y: 50 }}
              animate={{ opacity: 1, y: 0 }}
              transition={{ delay: index * 0.1, type: "spring", stiffness: 300, damping: 20 }}
              className="flex flex-col items-center relative w-24"
            >
              <div className="absolute -top-14 flex flex-col items-center">
                <div className={cn(
                  "w-12 h-12 rounded-full flex items-center justify-center text-3xl border-4 shadow-lg bg-white z-10",
                  isFirst ? "border-amber-400" : isSecond ? "border-slate-300" : "border-amber-700"
                )}>
                  {user.avatar}
                </div>
                <div className={cn(
                  "w-6 h-6 rounded-full flex items-center justify-center text-xs font-bold text-white -mt-3 z-20 border-2 border-white",
                  isFirst ? "bg-amber-400" : isSecond ? "bg-slate-400" : "bg-amber-700"
                )}>
                  {rank}
                </div>
              </div>
              
              <div className={cn(
                "w-full rounded-t-2xl flex flex-col items-center pt-8 pb-4 border-t border-x border-white/50 shadow-inner",
                height,
                isFirst ? "bg-gradient-to-b from-amber-100 to-amber-50" : 
                isSecond ? "bg-gradient-to-b from-slate-200 to-slate-100" : 
                "bg-gradient-to-b from-orange-200 to-orange-100"
              )}>
                <span className="font-bold text-slate-800 text-sm">{user.name}</span>
                <span className="text-xs font-semibold text-slate-500">{user.points} pts</span>
              </div>
            </motion.div>
          );
        })}
      </section>

      {/* Full Rankings */}
      <section>
        <div className="flex justify-between items-center mb-4">
          <h2 className="text-lg font-bold text-slate-800">Full Rankings</h2>
          <button className="flex items-center gap-1 text-xs font-medium text-slate-600 bg-white px-3 py-1.5 rounded-full border border-slate-200 shadow-sm">
            This Week <ChevronDown className="w-3 h-3" />
          </button>
        </div>
        
        <div className="bg-white rounded-3xl p-2 border border-slate-100 shadow-sm flex flex-col gap-2">
          {sortedUsers.map((user, index) => (
            <motion.div 
              key={user.id}
              initial={{ opacity: 0, x: -20 }}
              animate={{ opacity: 1, x: 0 }}
              transition={{ delay: index * 0.05 }}
              className={cn(
                "flex items-center justify-between p-3 rounded-2xl transition-colors",
                user.id === currentUser.id ? "bg-indigo-50 border border-indigo-100" : "hover:bg-slate-50"
              )}
            >
              <div className="flex items-center gap-4">
                <div className={cn(
                  "w-8 h-8 rounded-full flex items-center justify-center text-sm font-bold",
                  index === 0 ? "bg-amber-100 text-amber-700" :
                  index === 1 ? "bg-slate-200 text-slate-700" :
                  index === 2 ? "bg-orange-100 text-orange-800" :
                  "bg-slate-100 text-slate-500"
                )}>
                  {index + 1}
                </div>
                <div className="flex items-center gap-3">
                  <div className="w-10 h-10 bg-white rounded-full flex items-center justify-center text-2xl border border-slate-100 shadow-sm">
                    {user.avatar}
                  </div>
                  <div className="flex flex-col">
                    <span className="font-bold text-slate-800 flex items-center gap-2">
                      {user.name}
                      {user.id === currentUser.id && <span className="text-[10px] bg-indigo-100 text-indigo-700 px-2 py-0.5 rounded-full uppercase tracking-wider">You</span>}
                    </span>
                    <span className="text-xs text-slate-500 flex items-center gap-1">
                      🔥 {user.streak || 0} day streak
                    </span>
                  </div>
                </div>
              </div>
              
              <div className="flex flex-col items-end">
                <span className="font-black text-slate-900 text-lg">{user.points}</span>
                <span className="text-[10px] font-semibold text-slate-400 uppercase tracking-wider flex items-center gap-1">
                  <span className="text-amber-400">★</span> This week
                </span>
              </div>
            </motion.div>
          ))}
        </div>
      </section>
    </div>
  );
};
