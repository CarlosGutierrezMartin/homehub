import React from 'react';
import { Task, User } from '../types';
import { cn } from '../lib/utils';
import { CheckCircle2, Circle, Clock, Trash2, UserPlus } from 'lucide-react';
import { motion } from 'motion/react';
import { useAppContext } from '../context/AppContext';

interface TaskCardProps {
  task: Task;
  user?: User;
  onComplete?: (id: string) => void;
  role: 'parent' | 'child';
}

export const TaskCard: React.FC<TaskCardProps> = ({ task, user, onComplete, role }) => {
  const isDone = task.status === 'done';
  const { deleteTask } = useAppContext();

  return (
    <motion.div 
      layout
      initial={{ opacity: 0, y: 10 }}
      animate={{ opacity: 1, y: 0 }}
      exit={{ opacity: 0, scale: 0.9 }}
      className={cn(
        "bg-white rounded-3xl p-4 border border-slate-100 shadow-sm flex flex-col gap-3 transition-all",
        isDone && "opacity-60 bg-slate-50"
      )}
    >
      <div className="flex justify-between items-start">
        <div className="flex items-start gap-3">
          <button 
            onClick={() => !isDone && onComplete && onComplete(task.id)}
            disabled={isDone || role === 'parent'}
            className={cn(
              "mt-1 rounded-full p-0.5 transition-colors",
              isDone ? "text-green-500" : "text-slate-300 hover:text-indigo-500",
              role === 'parent' && "cursor-default"
            )}
          >
            {isDone ? <CheckCircle2 className="w-6 h-6" /> : <Circle className="w-6 h-6" />}
          </button>
          <div>
            <h3 className={cn("font-semibold text-slate-800", isDone && "line-through text-slate-500")}>
              {task.title}
            </h3>
            <p className="text-xs text-slate-500 flex items-center gap-1 mt-1">
              <Clock className="w-3 h-3" />
              Due: {new Date(task.dueDate).toLocaleDateString('en-US', { month: 'short', day: 'numeric', year: 'numeric' })}
            </p>
          </div>
        </div>
        
        {role === 'parent' ? (
          <button 
            className="text-slate-400 hover:text-red-500 p-1 transition-colors"
            onClick={() => deleteTask(task.id)}
          >
            <Trash2 className="w-5 h-5" />
          </button>
        ) : (
          <div className="flex items-center gap-1 bg-amber-100 text-amber-700 px-2 py-1 rounded-full text-xs font-bold">
            ★ {task.points} pts
          </div>
        )}
      </div>

      <div className="flex justify-between items-center mt-2 pl-9">
        <div className="flex gap-2">
          <span className="bg-slate-100 text-slate-600 px-2.5 py-1 rounded-md text-[10px] font-semibold uppercase tracking-wider">
            {task.tag}
          </span>
          <span className={cn(
            "px-2.5 py-1 rounded-md text-[10px] font-semibold uppercase tracking-wider",
            task.priority === 'High' ? "bg-red-100 text-red-700" :
            task.priority === 'Medium' ? "bg-orange-100 text-orange-700" :
            "bg-green-100 text-green-700"
          )}>
            {task.priority}
          </span>
        </div>
        
        {role === 'parent' ? (
          <div className="flex items-center gap-2">
            {user ? (
              <div className="flex items-center gap-1.5 bg-slate-50 px-2 py-1 rounded-full border border-slate-100">
                <span className="text-sm">{user.avatar}</span>
                <span className="text-xs font-medium text-slate-600">{user.name}</span>
              </div>
            ) : (
              <button className="flex items-center gap-1 text-xs font-medium text-indigo-600 bg-indigo-50 px-3 py-1.5 rounded-full hover:bg-indigo-100">
                <UserPlus className="w-3 h-3" /> Assign
              </button>
            )}
            <div className="flex items-center gap-1 bg-amber-100 text-amber-700 px-2 py-1 rounded-full text-xs font-bold">
              ★ {task.points}
            </div>
          </div>
        ) : (
          <button 
            onClick={() => !isDone && onComplete && onComplete(task.id)}
            disabled={isDone}
            className={cn(
              "px-4 py-1.5 rounded-full text-xs font-bold transition-all",
              isDone ? "bg-slate-200 text-slate-500" : "bg-slate-900 text-white hover:bg-slate-800 active:scale-95"
            )}
          >
            {isDone ? 'Completed' : 'Start Task'}
          </button>
        )}
      </div>
    </motion.div>
  );
};
