import React, { useState } from 'react';
import { useAppContext } from '../context/AppContext';
import { motion } from 'motion/react';
import { Home } from 'lucide-react';

export const Login: React.FC = () => {
  const { users, login } = useAppContext();
  const [tab, setTab] = useState<'parent' | 'child'>('parent');

  const filteredUsers = users.filter(u => u.role === tab);

  return (
    <div className="min-h-screen bg-slate-50 flex flex-col items-center justify-center p-6">
      <motion.div 
        initial={{ opacity: 0, y: 20 }}
        animate={{ opacity: 1, y: 0 }}
        className="w-full max-w-md bg-white rounded-[2rem] shadow-xl p-8 flex flex-col items-center"
      >
        <div className="flex items-center gap-2 mb-2">
          <Home className="w-8 h-8 text-slate-900" />
          <h1 className="text-4xl font-extrabold tracking-tight text-slate-900">home<br/>hub</h1>
        </div>
        <p className="text-slate-500 text-sm mb-8">Manage your home, together.</p>

        <div className="flex bg-slate-100 p-1 rounded-full w-full mb-8 relative">
          <button
            className={`flex-1 py-3 text-sm font-semibold rounded-full z-10 transition-colors ${tab === 'parent' ? 'text-white' : 'text-slate-600'}`}
            onClick={() => setTab('parent')}
          >
            Parent Login
          </button>
          <button
            className={`flex-1 py-3 text-sm font-semibold rounded-full z-10 transition-colors ${tab === 'child' ? 'text-white' : 'text-slate-600'}`}
            onClick={() => setTab('child')}
          >
            Child Login
          </button>
          <motion.div
            className="absolute top-1 bottom-1 w-[calc(50%-4px)] bg-slate-900 rounded-full"
            animate={{ left: tab === 'parent' ? '4px' : 'calc(50%)' }}
            transition={{ type: "spring", stiffness: 400, damping: 30 }}
          />
        </div>

        <div className="w-full space-y-4">
          <p className="text-center text-sm text-slate-500 mb-4">Select a demo user to continue</p>
          <div className="grid grid-cols-2 gap-4">
            {filteredUsers.map(user => (
              <button
                key={user.id}
                onClick={() => login(user.id)}
                className="flex flex-col items-center justify-center p-4 rounded-2xl border-2 border-slate-100 hover:border-indigo-500 hover:bg-indigo-50 transition-all active:scale-95"
              >
                <span className="text-4xl mb-2">{user.avatar}</span>
                <span className="font-semibold text-slate-800">{user.name}</span>
              </button>
            ))}
          </div>
        </div>

        <div className="mt-8 pt-6 border-t border-slate-100 w-full text-center">
          <p className="text-sm text-slate-500 mb-4">Don't have an account?</p>
          <button className="w-full py-3 border-2 border-slate-200 text-slate-700 font-semibold rounded-full hover:bg-slate-50 transition-colors">
            Create Family Account
          </button>
        </div>
      </motion.div>
    </div>
  );
};
