import React from 'react';
import { useAppContext } from '../context/AppContext';
import { motion } from 'motion/react';
import { Settings, LogOut, Bell, Shield, ChevronRight } from 'lucide-react';
import { cn } from '../lib/utils';

export const Profile: React.FC = () => {
  const { currentUser, users, tasks, rewards, redeemReward, logout } = useAppContext();

  if (!currentUser) return null;

  const isParent = currentUser.role === 'parent';

  // Parent stats
  const totalTasks = tasks.length;
  const completedTasks = tasks.filter(t => t.status === 'done').length;
  const pendingReview = tasks.filter(t => t.status === 'in-progress').length; // Mocking pending review

  // Child stats
  const childTasksDone = tasks.filter(t => t.assignedTo === currentUser.id && t.status === 'done').length;
  const badgesEarned = currentUser.badges?.filter(b => b.unlocked).length || 0;

  return (
    <div className="min-h-screen bg-slate-50 pb-24 pt-8 px-4">
      <header className="mb-8 flex justify-between items-center">
        <h1 className="text-2xl font-bold text-slate-900">Profile</h1>
        <button onClick={logout} className="w-10 h-10 bg-white rounded-full shadow-sm border border-slate-100 flex items-center justify-center text-slate-600 hover:text-red-500 transition-colors">
          <LogOut className="w-5 h-5" />
        </button>
      </header>

      {/* Profile Header */}
      <section className="flex flex-col items-center mb-8">
        <motion.div 
          initial={{ scale: 0.8, opacity: 0 }}
          animate={{ scale: 1, opacity: 1 }}
          className="w-24 h-24 bg-white rounded-full shadow-md border-4 border-indigo-50 flex items-center justify-center text-5xl mb-4"
        >
          {currentUser.avatar}
        </motion.div>
        <h2 className="text-2xl font-bold text-slate-900">{currentUser.name}</h2>
        <p className="text-sm font-medium text-slate-500 uppercase tracking-wider mt-1">
          {isParent ? 'Parent Account' : `Level ${currentUser.level || 1} Helper`}
        </p>
      </section>

      {isParent ? (
        // PARENT VIEW
        <div className="space-y-6">
          <section>
            <h3 className="text-lg font-bold text-slate-800 mb-3">Family Members</h3>
            <div className="bg-white rounded-3xl p-2 border border-slate-100 shadow-sm space-y-2">
              {users.filter(u => u.role === 'child').map(child => (
                <div key={child.id} className="flex items-center justify-between p-3 rounded-2xl hover:bg-slate-50 transition-colors">
                  <div className="flex items-center gap-3">
                    <div className="w-12 h-12 bg-slate-100 rounded-full flex items-center justify-center text-2xl">
                      {child.avatar}
                    </div>
                    <div>
                      <p className="font-bold text-slate-800">{child.name}</p>
                      <p className="text-xs font-medium text-slate-500">Level {child.level} Helper</p>
                    </div>
                  </div>
                  <ChevronRight className="w-5 h-5 text-slate-400" />
                </div>
              ))}
            </div>
          </section>

          <section>
            <h3 className="text-lg font-bold text-slate-800 mb-3">Task Overview</h3>
            <div className="bg-white rounded-3xl p-4 border border-slate-100 shadow-sm space-y-4">
              <div className="flex justify-between items-center">
                <span className="text-sm font-semibold text-slate-600">Assigned Tasks</span>
                <span className="text-lg font-black text-slate-900">{totalTasks}</span>
              </div>
              <div className="flex justify-between items-center">
                <span className="text-sm font-semibold text-slate-600">Completed Today</span>
                <span className="text-lg font-black text-green-600">{completedTasks}</span>
              </div>
              <div className="flex justify-between items-center">
                <span className="text-sm font-semibold text-slate-600">Pending Review</span>
                <span className="text-lg font-black text-orange-500">{pendingReview}</span>
              </div>
            </div>
          </section>

          <section>
            <h3 className="text-lg font-bold text-slate-800 mb-3">Quick Settings</h3>
            <div className="bg-white rounded-3xl p-2 border border-slate-100 shadow-sm space-y-2">
              <button className="w-full flex items-center justify-between p-3 rounded-2xl hover:bg-slate-50 transition-colors">
                <div className="flex items-center gap-3">
                  <div className="w-10 h-10 bg-slate-100 rounded-full flex items-center justify-center text-slate-600">
                    <Bell className="w-5 h-5" />
                  </div>
                  <span className="font-semibold text-slate-800">Notifications</span>
                </div>
                <ChevronRight className="w-5 h-5 text-slate-400" />
              </button>
              <button className="w-full flex items-center justify-between p-3 rounded-2xl hover:bg-slate-50 transition-colors">
                <div className="flex items-center gap-3">
                  <div className="w-10 h-10 bg-slate-100 rounded-full flex items-center justify-center text-slate-600">
                    <Shield className="w-5 h-5" />
                  </div>
                  <span className="font-semibold text-slate-800">Privacy</span>
                </div>
                <ChevronRight className="w-5 h-5 text-slate-400" />
              </button>
            </div>
          </section>
        </div>
      ) : (
        // CHILD VIEW
        <div className="space-y-6">
          <section className="grid grid-cols-3 gap-3">
            {[
              { label: 'Points', value: currentUser.points, color: 'text-amber-500' },
              { label: 'Tasks Done', value: childTasksDone, color: 'text-green-500' },
              { label: 'Badges', value: badgesEarned, color: 'text-indigo-500' },
            ].map((stat, i) => (
              <motion.div 
                key={stat.label}
                initial={{ opacity: 0, y: 20 }}
                animate={{ opacity: 1, y: 0 }}
                transition={{ delay: i * 0.1 }}
                className="bg-white rounded-2xl p-4 border border-slate-100 shadow-sm flex flex-col items-center justify-center"
              >
                <span className={cn("text-2xl font-black", stat.color)}>{stat.value}</span>
                <span className="text-[10px] font-semibold uppercase tracking-wider text-slate-500 mt-1">{stat.label}</span>
              </motion.div>
            ))}
          </section>

          <section>
            <h3 className="text-lg font-bold text-slate-800 mb-3">My Badges</h3>
            <div className="bg-white rounded-3xl p-4 border border-slate-100 shadow-sm flex gap-4 overflow-x-auto hide-scrollbar">
              {currentUser.badges?.map((badge) => (
                <div key={badge.id} className="flex flex-col items-center min-w-[72px] opacity-100">
                  <div className={cn(
                    "w-16 h-16 rounded-full flex items-center justify-center text-3xl mb-2 transition-all",
                    badge.unlocked ? "bg-indigo-100 shadow-inner border-2 border-indigo-200" : "bg-slate-100 grayscale opacity-50"
                  )}>
                    {badge.icon}
                  </div>
                  <span className={cn("text-xs font-bold", badge.unlocked ? "text-slate-800" : "text-slate-400")}>
                    {badge.unlocked ? badge.name : 'Locked'}
                  </span>
                </div>
              ))}
            </div>
          </section>

          <section>
            <div className="flex justify-between items-center mb-3">
              <h3 className="text-lg font-bold text-slate-800">Rewards Shop</h3>
              <span className="text-sm font-bold text-amber-500 flex items-center gap-1">
                {currentUser.points} pts
              </span>
            </div>
            <div className="bg-white rounded-3xl p-2 border border-slate-100 shadow-sm space-y-2">
              {rewards.map((reward) => {
                const canAfford = currentUser.points >= reward.cost;
                return (
                  <div key={reward.id} className="flex items-center justify-between p-3 rounded-2xl border border-slate-50 hover:bg-slate-50 transition-colors">
                    <div className="flex items-center gap-3">
                      <div className="w-12 h-12 bg-slate-100 rounded-2xl flex items-center justify-center text-2xl">
                        {reward.icon}
                      </div>
                      <div className="flex flex-col">
                        <span className="font-bold text-slate-800">{reward.title}</span>
                        <span className="text-xs font-semibold text-amber-500">{reward.cost} points</span>
                      </div>
                    </div>
                    <button 
                      onClick={() => redeemReward(reward.id)}
                      disabled={!canAfford}
                      className={cn(
                        "px-4 py-2 rounded-full text-xs font-bold transition-all",
                        canAfford 
                          ? "bg-slate-900 text-white hover:bg-slate-800 active:scale-95" 
                          : "bg-slate-100 text-slate-400 cursor-not-allowed"
                      )}
                    >
                      {canAfford ? 'Redeem' : 'Not enough'}
                    </button>
                  </div>
                );
              })}
            </div>
          </section>
        </div>
      )}
    </div>
  );
};
