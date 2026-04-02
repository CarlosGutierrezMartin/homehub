import React, { useState } from 'react';
import { useAppContext } from '../context/AppContext';
import { TaskCard } from '../components/TaskCard';
import { motion } from 'motion/react';
import { Filter, Plus } from 'lucide-react';
import { cn } from '../lib/utils';

export const Tasks: React.FC = () => {
  const { currentUser, tasks, users, completeTask, setIsAddingTask } = useAppContext();
  const [selectedDate, setSelectedDate] = useState(new Date().getDate());

  if (!currentUser) return null;

  const isParent = currentUser.role === 'parent';
  
  // Filter tasks based on role
  const displayTasks = isParent 
    ? tasks 
    : tasks.filter(t => t.assignedTo === currentUser.id);

  // Generate a simple week view
  const today = new Date();
  const weekDates = Array.from({ length: 5 }, (_, i) => {
    const d = new Date(today);
    d.setDate(today.getDate() + i);
    return d;
  });

  return (
    <div className="min-h-screen bg-slate-50 pb-24 pt-8 px-4">
      <header className="mb-6 flex justify-between items-center">
        <h1 className="text-2xl font-bold text-slate-900">
          {isParent ? 'Tasks Management' : 'My Tasks'}
        </h1>
        <div className="flex gap-2">
          <button className="w-10 h-10 bg-white rounded-full shadow-sm border border-slate-100 flex items-center justify-center text-slate-600">
            <Filter className="w-5 h-5" />
          </button>
          <div className="w-10 h-10 bg-white rounded-full shadow-sm border border-slate-100 flex items-center justify-center text-xl">
            {currentUser.avatar}
          </div>
        </div>
      </header>

      {/* Date Strip */}
      <section className="mb-8">
        <div className="flex justify-between items-center mb-4">
          <h2 className="text-lg font-bold text-slate-800">
            {today.toLocaleDateString('en-US', { weekday: 'long', month: 'long', day: 'numeric', year: 'numeric' })}
          </h2>
          {isParent && (
            <button 
              onClick={() => setIsAddingTask(true)}
              className="bg-slate-900 text-white px-4 py-2 rounded-full text-xs font-semibold flex items-center gap-1 shadow-md hover:bg-slate-800 active:scale-95 transition-all"
            >
              <Plus className="w-4 h-4" /> Create Task
            </button>
          )}
        </div>
        
        <div className="flex justify-between gap-2 overflow-x-auto pb-2 hide-scrollbar">
          {weekDates.map((date, i) => {
            const isSelected = date.getDate() === selectedDate;
            const isToday = i === 0;
            return (
              <button
                key={i}
                onClick={() => setSelectedDate(date.getDate())}
                className={cn(
                  "flex flex-col items-center justify-center min-w-[64px] h-20 rounded-2xl transition-all",
                  isSelected 
                    ? "bg-slate-900 text-white shadow-lg scale-105" 
                    : "bg-white text-slate-600 border border-slate-100 hover:bg-slate-50"
                )}
              >
                <span className={cn("text-[10px] font-bold uppercase tracking-wider mb-1", isSelected ? "text-slate-300" : "text-slate-400")}>
                  {isToday ? 'Today' : date.toLocaleDateString('en-US', { weekday: 'short' })}
                </span>
                <span className="text-2xl font-black">{date.getDate()}</span>
                <span className={cn("text-[10px] font-semibold", isSelected ? "text-slate-300" : "text-slate-400")}>
                  {date.toLocaleDateString('en-US', { month: 'short' })}
                </span>
              </button>
            );
          })}
        </div>
      </section>

      {/* Tasks List */}
      <section className="space-y-4">
        {displayTasks.map((task, i) => (
          <motion.div
            key={task.id}
            initial={{ opacity: 0, y: 20 }}
            animate={{ opacity: 1, y: 0 }}
            transition={{ delay: i * 0.1 }}
          >
            <TaskCard 
              task={task} 
              role={currentUser.role}
              user={users.find(u => u.id === task.assignedTo)}
              onComplete={completeTask}
            />
          </motion.div>
        ))}
      </section>
    </div>
  );
};
