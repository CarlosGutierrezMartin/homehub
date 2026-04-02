export type Role = 'parent' | 'child';

export interface User {
  id: string;
  name: string;
  role: Role;
  avatar: string;
  points: number;
  level?: number;
  streak?: number;
  badges?: Badge[];
}

export interface Badge {
  id: string;
  name: string;
  icon: string;
  unlocked: boolean;
}

export type TaskStatus = 'pending' | 'in-progress' | 'done';
export type TaskPriority = 'Low' | 'Medium' | 'High';

export interface Task {
  id: string;
  title: string;
  dueDate: string; // ISO string
  tag: string;
  priority: TaskPriority;
  points: number;
  status: TaskStatus;
  assignedTo?: string; // User ID
  estimatedTime?: number; // in minutes
}

export interface Reward {
  id: string;
  title: string;
  cost: number;
  icon: string;
}
