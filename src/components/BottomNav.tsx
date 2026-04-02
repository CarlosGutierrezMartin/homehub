import React from 'react';
import { Home, ListTodo, Trophy, User } from 'lucide-react';
import { cn } from '../lib/utils';
import { motion } from 'motion/react';
import { useAppContext } from '../context/AppContext';

interface BottomNavProps {
  currentTab: string;
  onTabChange: (tab: string) => void;
  role: 'parent' | 'child';
}

export const BottomNav: React.FC<BottomNavProps> = ({ currentTab, onTabChange, role }) => {
  const { setIsAddingTask } = useAppContext();
  const tabs = [
    { id: 'home', label: 'Home', icon: Home },
    { id: 'tasks', label: 'Tasks', icon: ListTodo },
    { id: 'leaderboard', label: 'Leaderboard', icon: Trophy },
    { id: 'profile', label: 'Profile', icon: User },
  ];

  return (
    <div className="fixed bottom-0 left-0 right-0 bg-white border-t border-slate-200 pb-safe pt-2 px-4 flex justify-around items-center z-50 rounded-t-3xl shadow-[0_-4px_20px_rgba(0,0,0,0.05)]">
      {tabs.map((tab) => {
        const Icon = tab.icon;
        const isActive = currentTab === tab.id;
        return (
          <button
            key={tab.id}
            onClick={() => onTabChange(tab.id)}
            className={cn(
              "flex flex-col items-center justify-center w-16 h-14 relative transition-colors",
              isActive ? "text-slate-900" : "text-slate-400 hover:text-slate-600"
            )}
          >
            {isActive && (
              <motion.div
                layoutId="nav-indicator"
                className="absolute -top-2 w-10 h-1 bg-indigo-500 rounded-full"
                initial={false}
                transition={{ type: "spring", stiffness: 500, damping: 30 }}
              />
            )}
            <Icon className={cn("w-6 h-6 mb-1", isActive && "fill-indigo-50 text-indigo-600")} strokeWidth={isActive ? 2.5 : 2} />
            <span className="text-[10px] font-medium">{tab.label}</span>
          </button>
        );
      })}
      
      {/* FAB for Parent */}
      {role === 'parent' && (
        <button 
          className="absolute -top-6 left-1/2 -translate-x-1/2 bg-slate-900 text-white p-4 rounded-full shadow-lg hover:bg-slate-800 active:scale-95 transition-all"
          onClick={() => setIsAddingTask(true)}
        >
          <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round"><path d="M5 12h14"/><path d="M12 5v14"/></svg>
        </button>
      )}
    </div>
  );
};
