import React from 'react';
import { useAppContext } from '../context/AppContext';
import { TaskCard } from '../components/TaskCard';
import { motion } from 'motion/react';
import { Filter, ArrowUpDown, Plus } from 'lucide-react';

export const Home: React.FC = () => {
  const { currentUser, tasks, users, completeTask, setIsAddingTask } = useAppContext();

  if (!currentUser) return null;

  const isParent = currentUser.role === 'parent';
  
  // Filter tasks based on role
  const displayTasks = isParent 
    ? tasks 
    : tasks.filter(t => t.assignedTo === currentUser.id);

  const total = displayTasks.length;
  const done = displayTasks.filter(t => t.status === 'done').length;
  const inProgress = displayTasks.filter(t => t.status === 'in-progress').length;
  const pending = displayTasks.filter(t => t.status === 'pending').length;

  const topUsers = [...users].sort((a, b) => b.points - a.points).slice(0, 3);

  return (
    <div className="min-h-screen bg-slate-50 pb-24 pt-8 px-4">
      <header className="mb-6 flex justify-between items-center">
        <div>
          <h1 className="text-2xl font-bold text-slate-900">Hello, {currentUser.name}! 👋</h1>
          <p className="text-slate-500 text-sm">Let's get things done today.</p>
        </div>
        <div className="w-12 h-12 bg-white rounded-full shadow-sm border border-slate-100 flex items-center justify-center text-2xl">
          {currentUser.avatar}
        </div>
      </header>

      {/* Task Summary */}
      <section className="mb-8">
        <div className="flex justify-between items-center mb-4">
          <h2 className="text-lg font-bold text-slate-800">Task Summary</h2>
          {isParent && (
            <button 
              onClick={() => setIsAddingTask(true)}
              className="bg-slate-900 text-white px-3 py-1.5 rounded-full text-xs font-semibold flex items-center gap-1 hover:bg-slate-800 active:scale-95 transition-all"
            >
              <Plus className="w-3 h-3" /> Add Task
            </button>
          )}
        </div>
        <div className="grid grid-cols-4 gap-3">
          {[
            { label: 'Total', count: total, color: 'bg-slate-100 text-slate-800' },
            { label: 'Done', count: done, color: 'bg-green-100 text-green-800' },
            { label: 'In Progress', count: inProgress, color: 'bg-blue-100 text-blue-800' },
            { label: 'Pending', count: pending, color: 'bg-orange-100 text-orange-800' },
          ].map((stat, i) => (
            <motion.div 
              key={stat.label}
              initial={{ opacity: 0, y: 20 }}
              animate={{ opacity: 1, y: 0 }}
              transition={{ delay: i * 0.1 }}
              className={`rounded-2xl p-3 flex flex-col items-center justify-center ${stat.color}`}
            >
              <span className="text-2xl font-black">{stat.count}</span>
              <span className="text-[10px] font-semibold uppercase tracking-wider text-center mt-1 opacity-80">{stat.label}</span>
            </motion.div>
          ))}
        </div>
      </section>

      {/* Tasks List */}
      <section className="mb-8">
        <div className="flex justify-between items-center mb-4">
          <h2 className="text-lg font-bold text-slate-800">Tasks</h2>
          <div className="flex gap-2">
            <button className="flex items-center gap-1 text-xs font-medium text-slate-600 bg-white px-3 py-1.5 rounded-full border border-slate-200 shadow-sm">
              Filter <Filter className="w-3 h-3" />
            </button>
            <button className="flex items-center gap-1 text-xs font-medium text-slate-600 bg-white px-3 py-1.5 rounded-full border border-slate-200 shadow-sm">
              Sort <ArrowUpDown className="w-3 h-3" />
            </button>
          </div>
        </div>
        <div className="space-y-3">
          {displayTasks.slice(0, 3).map((task) => (
            <TaskCard 
              key={task.id} 
              task={task} 
              role={currentUser.role}
              user={users.find(u => u.id === task.assignedTo)}
              onComplete={completeTask}
            />
          ))}
        </div>
        <button className="w-full mt-4 py-3 text-sm font-semibold text-slate-600 bg-white rounded-2xl border border-slate-200 shadow-sm hover:bg-slate-50 transition-colors">
          View All Tasks →
        </button>
      </section>

      {/* Mini Leaderboard */}
      <section>
        <h2 className="text-lg font-bold text-slate-800 mb-4">Leaderboard</h2>
        <div className="bg-white rounded-3xl p-4 border border-slate-100 shadow-sm">
          {topUsers.map((user, index) => (
            <div key={user.id} className="flex items-center justify-between py-3 border-b border-slate-50 last:border-0">
              <div className="flex items-center gap-3">
                <div className="w-6 h-6 rounded-full bg-slate-100 flex items-center justify-center text-xs font-bold text-slate-500">
                  {index + 1}
                </div>
                <div className="w-10 h-10 bg-slate-50 rounded-full flex items-center justify-center text-xl border border-slate-100">
                  {user.avatar}
                </div>
                <span className="font-semibold text-slate-800">{user.name}</span>
              </div>
              <div className="font-bold text-slate-900 flex items-center gap-1">
                {user.points} <span className="text-amber-500">★</span>
              </div>
            </div>
          ))}
        </div>
      </section>
    </div>
  );
};
