import React, { useState } from 'react';
import { AppProvider, useAppContext } from './context/AppContext';
import { Login } from './pages/Login';
import { Home } from './pages/Home';
import { Tasks } from './pages/Tasks';
import { Leaderboard } from './pages/Leaderboard';
import { Profile } from './pages/Profile';
import { BottomNav } from './components/BottomNav';
import { AddTaskModal } from './components/AddTaskModal';
import { motion, AnimatePresence } from 'motion/react';
import { Toaster } from 'sonner';

const MainApp: React.FC = () => {
  const { currentUser, isAddingTask, setIsAddingTask } = useAppContext();
  const [currentTab, setCurrentTab] = useState('home');

  if (!currentUser) {
    return <Login />;
  }

  const renderTab = () => {
    switch (currentTab) {
      case 'home': return <Home />;
      case 'tasks': return <Tasks />;
      case 'leaderboard': return <Leaderboard />;
      case 'profile': return <Profile />;
      default: return <Home />;
    }
  };

  return (
    <div className="relative min-h-screen bg-slate-50 overflow-hidden font-sans">
      <AnimatePresence mode="wait">
        <motion.div
          key={currentTab}
          initial={{ opacity: 0, x: 20 }}
          animate={{ opacity: 1, x: 0 }}
          exit={{ opacity: 0, x: -20 }}
          transition={{ duration: 0.2 }}
          className="h-full"
        >
          {renderTab()}
        </motion.div>
      </AnimatePresence>
      <BottomNav 
        currentTab={currentTab} 
        onTabChange={setCurrentTab} 
        role={currentUser.role} 
      />
      <AddTaskModal isOpen={isAddingTask} onClose={() => setIsAddingTask(false)} />
      <Toaster position="top-center" richColors />
    </div>
  );
};

export default function App() {
  return (
    <AppProvider>
      <MainApp />
    </AppProvider>
  );
}
