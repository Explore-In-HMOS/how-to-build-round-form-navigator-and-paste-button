// models/TaskData.ets
export interface TaskData {
  id: number;
  title: string;
  description: string;
  priority: 'High' | 'Medium' | 'Low';
  createdAt: string;
  isCompleted: boolean;
}

export function getPriorityColor(priority: string): string {
  switch (priority) {
    case 'High': return '#FF6B6B';
    case 'Medium': return '#FFD93D';
    case 'Low': return '#6BCB77';
    default: return '#AAA';
  }
}