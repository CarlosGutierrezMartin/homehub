import React, { createContext, useContext, useState, ReactNode, useEffect } from 'react';
import { User, Task, Reward, TaskStatus } from '../types';
import { toast } from 'sonner';

interface AppState {
  currentUser: User | null;
  users: User[];
  tasks: Task[];
  rewards: Reward[];
  login: (userId: string) => void;
  logout: () => void;
  completeTask: (taskId: string) => void;
  redeemReward: (rewardId: string) => void;
  addTask: (task: Omit<Task, 'id' | 'status'>) => void;
  deleteTask: (taskId: string) => void;
  isAddingTask: boolean;
  setIsAddingTask: (isAdding: boolean) => void;
}

const initialUsers: User[] = [
  { id: '1', name: 'Sarah', role: 'parent', avatar: '👩', points: 245, streak: 5 },
  { id: '2', name: 'James', role: 'parent', avatar: '👨', points: 210, streak: 3 },
  { id: '3', name: 'Emma', role: 'child', avatar: '👧', points: 185, level: 3, streak: 2, badges: [
    { id: 'b1', name: 'Star', icon: '⭐', unlocked: true },
    { id: 'b2', name: 'Streak', icon: '🔥', unlocked: true },
    { id: 'b3', name: 'Cleaner', icon: '🧹', unlocked: false },
  ]},
  { id: '4', name: 'Tommy', role: 'child', avatar: '👦', points: 120, level: 5, streak: 1, badges: [
    { id: 'b1', name: 'Star', icon: '⭐', unlocked: true },
    { id: 'b2', name: 'Streak', icon: '🔥', unlocked: false },
  ]},
];

const initialTasks: Task[] = [
  {
    id: 't1',
    title: 'Clean kitchen counters',
    dueDate: new Date().toISOString(),
    tag: 'Kitchen',
    priority: 'Medium',
    points: 50,
    status: 'pending',
    assignedTo: '3',
    estimatedTime: 20,
  },
  {
    id: 't2',
    title: 'Take out trash',
    dueDate: new Date().toISOString(),
    tag: 'General',
    priority: 'High',
    points: 30,
    status: 'done',
    assignedTo: '4',
    estimatedTime: 10,
  },
  {
    id: 't3',
    title: 'Vacuum living room',
    dueDate: new Date(Date.now() + 86400000).toISOString(),
    tag: 'Living Room',
    priority: 'Low',
    points: 40,
    status: 'pending',
    assignedTo: '3',
    estimatedTime: 15,
  },
  {
    id: 't4',
    title: 'Make your bed',
    dueDate: new Date().toISOString(),
    tag: 'Bedroom',
    priority: 'Medium',
    points: 20,
    status: 'pending',
    assignedTo: '4',
    estimatedTime: 5,
  },
];

const initialRewards: Reward[] = [
  { id: 'r1', title: '30min Gaming Time', cost: 100, icon: '🎮' },
  { id: 'r2', title: 'Ice Cream Trip', cost: 200, icon: '🍦' },
  { id: 'r3', title: 'Choose Movie Night', cost: 150, icon: '🍿' },
];

const AppContext = createContext<AppState | undefined>(undefined);

export const AppProvider: React.FC<{ children: ReactNode }> = ({ children }) => {
  const [currentUser, setCurrentUser] = useState<User | null>(() => {
    const saved = localStorage.getItem('homehub_currentUser');
    return saved ? JSON.parse(saved) : null;
  });
  const [users, setUsers] = useState<User[]>(() => {
    const saved = localStorage.getItem('homehub_users');
    return saved ? JSON.parse(saved) : initialUsers;
  });
  const [tasks, setTasks] = useState<Task[]>(() => {
    const saved = localStorage.getItem('homehub_tasks');
    return saved ? JSON.parse(saved) : initialTasks;
  });
  const [rewards] = useState<Reward[]>(initialRewards);
  const [isAddingTask, setIsAddingTask] = useState(false);

  useEffect(() => {
    localStorage.setItem('homehub_currentUser', JSON.stringify(currentUser));
  }, [currentUser]);

  useEffect(() => {
    localStorage.setItem('homehub_users', JSON.stringify(users));
  }, [users]);

  useEffect(() => {
    localStorage.setItem('homehub_tasks', JSON.stringify(tasks));
  }, [tasks]);

  const login = (userId: string) => {
    const user = users.find((u) => u.id === userId);
    if (user) setCurrentUser(user);
  };

  const logout = () => setCurrentUser(null);

  const completeTask = (taskId: string) => {
    setTasks((prev) =>
      prev.map((t) => (t.id === taskId ? { ...t, status: 'done' } : t))
    );
    
    // Find task to award points
    const task = tasks.find(t => t.id === taskId);
    if (task && task.assignedTo) {
      setUsers(prev => prev.map(u => {
        if (u.id === task.assignedTo) {
          const newPoints = u.points + task.points;
          const newLevel = Math.floor(newPoints / 100) + 1;
          
          // Badge logic (simple example)
          const newBadges = u.badges ? [...u.badges] : [];
          if (newPoints >= 200) {
            const streakBadge = newBadges.find(b => b.name === 'Streak');
            if (streakBadge && !streakBadge.unlocked) {
              streakBadge.unlocked = true;
              toast.success(`Badge Unlocked: ${streakBadge.name} ${streakBadge.icon}!`);
            }
          }
          if (newPoints >= 300) {
            const cleanerBadge = newBadges.find(b => b.name === 'Cleaner');
            if (cleanerBadge && !cleanerBadge.unlocked) {
              cleanerBadge.unlocked = true;
              toast.success(`Badge Unlocked: ${cleanerBadge.name} ${cleanerBadge.icon}!`);
            }
          }
          
          if (newLevel > (u.level || 1)) {
            toast.success(`Level Up! You are now level ${newLevel}!`);
          }

          return { ...u, points: newPoints, level: newLevel, badges: newBadges };
        }
        return u;
      }));
      
      toast.success(`Task completed! +${task.points} points`);
      
      // Update current user if it's them
      if (currentUser?.id === task.assignedTo) {
        setCurrentUser(prev => {
          if (!prev) return null;
          const newPoints = prev.points + task.points;
          const newLevel = Math.floor(newPoints / 100) + 1;
          const newBadges = prev.badges ? [...prev.badges] : [];
          if (newPoints >= 200) {
            const streakBadge = newBadges.find(b => b.name === 'Streak');
            if (streakBadge && !streakBadge.unlocked) {
              streakBadge.unlocked = true;
            }
          }
          if (newPoints >= 300) {
            const cleanerBadge = newBadges.find(b => b.name === 'Cleaner');
            if (cleanerBadge && !cleanerBadge.unlocked) {
              cleanerBadge.unlocked = true;
            }
          }
          return { ...prev, points: newPoints, level: newLevel, badges: newBadges };
        });
      }
    }
  };

  const redeemReward = (rewardId: string) => {
    const reward = rewards.find(r => r.id === rewardId);
    if (reward && currentUser && currentUser.points >= reward.cost) {
      setUsers(prev => prev.map(u => 
        u.id === currentUser.id ? { ...u, points: u.points - reward.cost } : u
      ));
      setCurrentUser(prev => prev ? { ...prev, points: prev.points - reward.cost } : null);
      toast.success(`Redeemed ${reward.title}!`);
    } else {
      toast.error("Not enough points!");
    }
  };

  const addTask = (task: Omit<Task, 'id' | 'status'>) => {
    const newTask: Task = {
      ...task,
      id: `t${Date.now()}`,
      status: 'pending',
    };
    setTasks((prev) => [...prev, newTask]);
    toast.success("Task added successfully!");
  };

  const deleteTask = (taskId: string) => {
    setTasks((prev) => prev.filter(t => t.id !== taskId));
    toast.info("Task deleted.");
  };

  return (
    <AppContext.Provider
      value={{
        currentUser,
        users,
        tasks,
        rewards,
        login,
        logout,
        completeTask,
        redeemReward,
        addTask,
        deleteTask,
        isAddingTask,
        setIsAddingTask,
      }}
    >
      {children}
    </AppContext.Provider>
  );
};

export const useAppContext = () => {
  const context = useContext(AppContext);
  if (!context) {
    throw new Error('useAppContext must be used within an AppProvider');
  }
  return context;
};
