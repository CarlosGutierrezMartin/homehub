import React, { useState } from 'react';
import { motion, AnimatePresence } from 'motion/react';
import { X, Sparkles } from 'lucide-react';
import { useAppContext } from '../context/AppContext';
import { TaskPriority } from '../types';
import { GoogleGenAI, Type } from '@google/genai';
import { toast } from 'sonner';

interface AddTaskModalProps {
  isOpen: boolean;
  onClose: () => void;
}

export const AddTaskModal: React.FC<AddTaskModalProps> = ({ isOpen, onClose }) => {
  const { users, addTask } = useAppContext();
  const children = users.filter(u => u.role === 'child');

  const [title, setTitle] = useState('');
  const [tag, setTag] = useState('General');
  const [priority, setPriority] = useState<TaskPriority>('Medium');
  const [points, setPoints] = useState(10);
  const [assignedTo, setAssignedTo] = useState('');
  const [dueDate, setDueDate] = useState(new Date().toISOString().split('T')[0]);
  const [isGenerating, setIsGenerating] = useState(false);

  const handleGenerate = async () => {
    setIsGenerating(true);
    try {
      const ai = new GoogleGenAI({ apiKey: process.env.GEMINI_API_KEY });
      const response = await ai.models.generateContent({
        model: 'gemini-3-flash-preview',
        contents: 'Suggest a single, fun, age-appropriate household chore for a child. Return ONLY a JSON object with: title (string), tag (string: General, Bedroom, Kitchen, Bathroom, Living Room, or Homework), priority (string: Low, Medium, High), points (number between 10 and 50).',
        config: {
          responseMimeType: 'application/json',
          responseSchema: {
            type: Type.OBJECT,
            properties: {
              title: { type: Type.STRING },
              tag: { type: Type.STRING },
              priority: { type: Type.STRING },
              points: { type: Type.NUMBER },
            },
            required: ['title', 'tag', 'priority', 'points'],
          },
        },
      });
      
      if (response.text) {
        const data = JSON.parse(response.text);
        setTitle(data.title);
        setTag(data.tag);
        setPriority(data.priority as TaskPriority);
        setPoints(data.points);
        toast.success("AI suggested a task!");
      }
    } catch (error) {
      console.error(error);
      toast.error("Failed to generate task.");
    } finally {
      setIsGenerating(false);
    }
  };

  const handleSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    if (!title.trim()) return;

    addTask({
      title,
      tag,
      priority,
      points,
      assignedTo: assignedTo || undefined,
      dueDate: new Date(dueDate).toISOString(),
    });

    // Reset and close
    setTitle('');
    setTag('General');
    setPriority('Medium');
    setPoints(10);
    setAssignedTo('');
    onClose();
  };

  return (
    <AnimatePresence>
      {isOpen && (
        <>
          <motion.div
            initial={{ opacity: 0 }}
            animate={{ opacity: 1 }}
            exit={{ opacity: 0 }}
            onClick={onClose}
            className="fixed inset-0 bg-black/40 z-[60] backdrop-blur-sm"
          />
          <motion.div
            initial={{ opacity: 0, y: '100%' }}
            animate={{ opacity: 1, y: 0 }}
            exit={{ opacity: 0, y: '100%' }}
            transition={{ type: 'spring', damping: 25, stiffness: 200 }}
            className="fixed bottom-0 left-0 right-0 bg-white rounded-t-3xl z-[70] p-6 pb-safe max-h-[90vh] overflow-y-auto shadow-2xl"
          >
            <div className="flex justify-between items-center mb-6">
              <h2 className="text-2xl font-bold text-slate-800">New Task</h2>
              <div className="flex items-center gap-2">
                <button 
                  onClick={handleGenerate} 
                  disabled={isGenerating}
                  className="flex items-center gap-1 px-3 py-1.5 bg-indigo-50 text-indigo-600 rounded-full text-sm font-medium hover:bg-indigo-100 transition-colors disabled:opacity-50"
                >
                  <Sparkles className="w-4 h-4" />
                  {isGenerating ? 'Thinking...' : 'AI Suggest'}
                </button>
                <button onClick={onClose} className="p-2 bg-slate-100 rounded-full text-slate-500 hover:bg-slate-200">
                  <X className="w-5 h-5" />
                </button>
              </div>
            </div>

            <form onSubmit={handleSubmit} className="space-y-4">
              <div>
                <label className="block text-sm font-medium text-slate-700 mb-1">Task Title</label>
                <input
                  type="text"
                  value={title}
                  onChange={(e) => setTitle(e.target.value)}
                  placeholder="e.g., Clean your room"
                  className="w-full px-4 py-3 bg-slate-50 border border-slate-200 rounded-xl focus:outline-none focus:ring-2 focus:ring-indigo-500 transition-all"
                  required
                />
              </div>

              <div className="grid grid-cols-2 gap-4">
                <div>
                  <label className="block text-sm font-medium text-slate-700 mb-1">Category</label>
                  <select
                    value={tag}
                    onChange={(e) => setTag(e.target.value)}
                    className="w-full px-4 py-3 bg-slate-50 border border-slate-200 rounded-xl focus:outline-none focus:ring-2 focus:ring-indigo-500 appearance-none"
                  >
                    <option value="General">General</option>
                    <option value="Bedroom">Bedroom</option>
                    <option value="Kitchen">Kitchen</option>
                    <option value="Bathroom">Bathroom</option>
                    <option value="Living Room">Living Room</option>
                    <option value="Homework">Homework</option>
                  </select>
                </div>
                <div>
                  <label className="block text-sm font-medium text-slate-700 mb-1">Priority</label>
                  <select
                    value={priority}
                    onChange={(e) => setPriority(e.target.value as TaskPriority)}
                    className="w-full px-4 py-3 bg-slate-50 border border-slate-200 rounded-xl focus:outline-none focus:ring-2 focus:ring-indigo-500 appearance-none"
                  >
                    <option value="Low">Low</option>
                    <option value="Medium">Medium</option>
                    <option value="High">High</option>
                  </select>
                </div>
              </div>

              <div className="grid grid-cols-2 gap-4">
                <div>
                  <label className="block text-sm font-medium text-slate-700 mb-1">Points</label>
                  <input
                    type="number"
                    value={points}
                    onChange={(e) => setPoints(Number(e.target.value))}
                    min="5"
                    step="5"
                    className="w-full px-4 py-3 bg-slate-50 border border-slate-200 rounded-xl focus:outline-none focus:ring-2 focus:ring-indigo-500"
                  />
                </div>
                <div>
                  <label className="block text-sm font-medium text-slate-700 mb-1">Due Date</label>
                  <input
                    type="date"
                    value={dueDate}
                    onChange={(e) => setDueDate(e.target.value)}
                    className="w-full px-4 py-3 bg-slate-50 border border-slate-200 rounded-xl focus:outline-none focus:ring-2 focus:ring-indigo-500"
                  />
                </div>
              </div>

              <div>
                <label className="block text-sm font-medium text-slate-700 mb-1">Assign To (Optional)</label>
                <div className="flex gap-2 overflow-x-auto pb-2 hide-scrollbar">
                  <button
                    type="button"
                    onClick={() => setAssignedTo('')}
                    className={`flex-shrink-0 px-4 py-2 rounded-full border text-sm font-medium transition-colors ${
                      assignedTo === '' ? 'bg-indigo-500 text-white border-indigo-500' : 'bg-white text-slate-600 border-slate-200'
                    }`}
                  >
                    Anyone
                  </button>
                  {children.map(child => (
                    <button
                      key={child.id}
                      type="button"
                      onClick={() => setAssignedTo(child.id)}
                      className={`flex-shrink-0 px-4 py-2 rounded-full border text-sm font-medium flex items-center gap-2 transition-colors ${
                        assignedTo === child.id ? 'bg-indigo-500 text-white border-indigo-500' : 'bg-white text-slate-600 border-slate-200'
                      }`}
                    >
                      <span>{child.avatar}</span>
                      {child.name}
                    </button>
                  ))}
                </div>
              </div>

              <button
                type="submit"
                className="w-full mt-6 bg-indigo-600 text-white font-bold py-4 rounded-xl shadow-lg shadow-indigo-200 hover:bg-indigo-700 active:scale-95 transition-all"
              >
                Create Task
              </button>
            </form>
          </motion.div>
        </>
      )}
    </AnimatePresence>
  );
};
