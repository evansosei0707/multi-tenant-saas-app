import React, { useState, useEffect } from 'react';
import { useNavigate } from 'react-router-dom';
import { getCurrentUser, logout } from '../services/auth';
import { taskAPI } from '../services/api';
import { getLogoutUrl } from '../config';
import '../styles/Dashboard.css';

const Dashboard = () => {
  const navigate = useNavigate();
  const [user, setUser] = useState(null);
  const [tasks, setTasks] = useState([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState(null);
  const [showCreateForm, setShowCreateForm] = useState(false);
  const [editingTask, setEditingTask] = useState(null);
  
  const [formData, setFormData] = useState({
    title: '',
    description: '',
    status: 'OPEN'
  });

  useEffect(() => {
    const currentUser = getCurrentUser();
    setUser(currentUser);
    fetchTasks();
  }, []);

  const fetchTasks = async () => {
    try {
      setLoading(true);
      const data = await taskAPI.getTasks();
      setTasks(data.tasks || []);
      setError(null);
    } catch (err) {
      setError('Failed to fetch tasks');
      console.error(err);
    } finally {
      setLoading(false);
    }
  };

  const handleInputChange = (e) => {
    const { name, value } = e.target;
    setFormData(prev => ({
      ...prev,
      [name]: value
    }));
  };

  const handleCreateTask = async (e) => {
    e.preventDefault();
    try {
      await taskAPI.createTask(formData);
      setFormData({ title: '', description: '', status: 'OPEN' });
      setShowCreateForm(false);
      fetchTasks();
    } catch (err) {
      setError('Failed to create task');
      console.error(err);
    }
  };

  const handleUpdateTask = async (e) => {
    e.preventDefault();
    try {
      await taskAPI.updateTask(editingTask.task_id, formData);
      setFormData({ title: '', description: '', status: 'OPEN' });
      setEditingTask(null);
      fetchTasks();
    } catch (err) {
      setError('Failed to update task');
      console.error(err);
    }
  };

  const handleEditClick = (task) => {
    setEditingTask(task);
    setFormData({
      title: task.title,
      description: task.description,
      status: task.status
    });
    setShowCreateForm(false);
  };

  const handleDeleteTask = async (taskId) => {
    if (!window.confirm('Are you sure you want to delete this task?')) return;
    
    try {
      await taskAPI.deleteTask(taskId);
      fetchTasks();
    } catch (err) {
      setError('Failed to delete task');
      console.error(err);
    }
  };

  const handleLogout = () => {
    logout();
    window.location.href = getLogoutUrl();
  };

  const getStatusColor = (status) => {
    switch (status) {
      case 'OPEN': return '#3498db';
      case 'IN_PROGRESS': return '#f39c12';
      case 'DONE': return '#2ecc71';
      default: return '#95a5a6';
    }
  };

  return (
    <div className="dashboard-container">
      {/* Header */}
      <header className="dashboard-header">
        <div className="header-content">
          <h1>Task Manager</h1>
          <div className="user-info">
            <div className="user-details">
              <span className="user-email">{user?.email}</span>
              <span className="tenant-badge">Tenant: {user?.tenantId}</span>
            </div>
            <button className="logout-button" onClick={handleLogout}>
              Logout
            </button>
          </div>
        </div>
      </header>

      {/* Main Content */}
      <main className="dashboard-main">
        <div className="container">
          {/* Actions Bar */}
          <div className="actions-bar">
            <button 
              className="create-task-button"
              onClick={() => {
                setShowCreateForm(!showCreateForm);
                setEditingTask(null);
                setFormData({ title: '', description: '', status: 'OPEN' });
              }}
            >
              + Create New Task
            </button>
            <button className="refresh-button" onClick={fetchTasks}>
              🔄 Refresh
            </button>
          </div>

          {/* Error Message */}
          {error && (
            <div className="error-banner">
              <span>⚠️ {error}</span>
              <button onClick={() => setError(null)}>✕</button>
            </div>
          )}

          {/* Create/Edit Form */}
          {(showCreateForm || editingTask) && (
            <div className="task-form-card">
              <h3>{editingTask ? 'Edit Task' : 'Create New Task'}</h3>
              <form onSubmit={editingTask ? handleUpdateTask : handleCreateTask}>
                <div className="form-group">
                  <label htmlFor="title">Title *</label>
                  <input
                    type="text"
                    id="title"
                    name="title"
                    value={formData.title}
                    onChange={handleInputChange}
                    required
                    placeholder="Enter task title"
                  />
                </div>

                <div className="form-group">
                  <label htmlFor="description">Description</label>
                  <textarea
                    id="description"
                    name="description"
                    value={formData.description}
                    onChange={handleInputChange}
                    rows="3"
                    placeholder="Enter task description"
                  />
                </div>

                <div className="form-group">
                  <label htmlFor="status">Status</label>
                  <select
                    id="status"
                    name="status"
                    value={formData.status}
                    onChange={handleInputChange}
                  >
                    <option value="OPEN">Open</option>
                    <option value="IN_PROGRESS">In Progress</option>
                    <option value="DONE">Done</option>
                  </select>
                </div>

                <div className="form-actions">
                  <button type="submit" className="submit-button">
                    {editingTask ? 'Update Task' : 'Create Task'}
                  </button>
                  <button 
                    type="button" 
                    className="cancel-button"
                    onClick={() => {
                      setShowCreateForm(false);
                      setEditingTask(null);
                      setFormData({ title: '', description: '', status: 'OPEN' });
                    }}
                  >
                    Cancel
                  </button>
                </div>
              </form>
            </div>
          )}

          {/* Tasks List */}
          <div className="tasks-section">
            <h2>Your Tasks ({tasks.length})</h2>
            
            {loading ? (
              <div className="loading-state">
                <div className="spinner"></div>
                <p>Loading tasks...</p>
              </div>
            ) : tasks.length === 0 ? (
              <div className="empty-state">
                <span className="empty-icon">📝</span>
                <h3>No tasks yet</h3>
                <p>Create your first task to get started!</p>
              </div>
            ) : (
              <div className="tasks-grid">
                {tasks.map((task) => (
                  <div key={task.task_id} className="task-card">
                    <div className="task-header">
                      <h3 className="task-title">{task.title}</h3>
                      <span 
                        className="task-status"
                        style={{ backgroundColor: getStatusColor(task.status) }}
                      >
                        {task.status.replace('_', ' ')}
                      </span>
                    </div>
                    
                    <p className="task-description">
                      {task.description || 'No description'}
                    </p>
                    
                    <div className="task-meta">
                      <span className="task-date">
                        Created: {new Date(task.created_at).toLocaleDateString()}
                      </span>
                    </div>
                    
                    <div className="task-actions">
                      <button 
                        className="edit-button"
                        onClick={() => handleEditClick(task)}
                      >
                        ✏️ Edit
                      </button>
                      <button 
                        className="delete-button"
                        onClick={() => handleDeleteTask(task.task_id)}
                      >
                        🗑️ Delete
                      </button>
                    </div>
                  </div>
                ))}
              </div>
            )}
          </div>
        </div>
      </main>
    </div>
  );
};

export default Dashboard;
