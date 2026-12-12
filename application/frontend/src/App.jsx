import { useEffect, useState } from 'react'
import './App.css'

const API = '/api/tasks'

function App() {
  const [tasks, setTasks] = useState([])
  const [title, setTitle] = useState('')
  const [description, setDescription] = useState('')
  const [loading, setLoading] = useState(true)
  const [error, setError] = useState('')

  async function loadTasks() {
    try {
      setError('')
      const response = await fetch(API)

      if (!response.ok) {
        throw new Error('Unable to load tasks')
      }

      setTasks(await response.json())
    } catch (err) {
      setError(err.message)
    } finally {
      setLoading(false)
    }
  }

  useEffect(() => {
    loadTasks()
  }, [])

  async function createTask(event) {
    event.preventDefault()

    if (!title.trim()) return

    try {
      const response = await fetch(API, {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json'
        },
        body: JSON.stringify({
          title,
          description,
          status: 'PENDING'
        })
      })

      if (!response.ok) {
        throw new Error('Task creation failed')
      }

      setTitle('')
      setDescription('')
      await loadTasks()
    } catch (err) {
      setError(err.message)
    }
  }

  async function updateStatus(task) {
    const nextStatus =
      task.status === 'PENDING'
        ? 'IN_PROGRESS'
        : task.status === 'IN_PROGRESS'
          ? 'COMPLETED'
          : 'PENDING'

    try {
      const response = await fetch(`${API}/${task.id}`, {
        method: 'PUT',
        headers: {
          'Content-Type': 'application/json'
        },
        body: JSON.stringify({
          title: task.title,
          description: task.description,
          status: nextStatus
        })
      })

      if (!response.ok) {
        throw new Error('Status update failed')
      }

      await loadTasks()
    } catch (err) {
      setError(err.message)
    }
  }

  async function deleteTask(id) {
    try {
      const response = await fetch(`${API}/${id}`, {
        method: 'DELETE'
      })

      if (!response.ok) {
        throw new Error('Task deletion failed')
      }

      await loadTasks()
    } catch (err) {
      setError(err.message)
    }
  }

  return (
    <main className="container">
      <header>
        <h1>TaskFlow</h1>
        <p>Manage your work. Track your progress.</p>
      </header>

      <section className="form-card">
        <h2>Create a new task</h2>

        <form onSubmit={createTask}>
          <input
            value={title}
            onChange={e => setTitle(e.target.value)}
            placeholder="Task title"
            required
          />

          <textarea
            value={description}
            onChange={e => setDescription(e.target.value)}
            placeholder="Task description"
          />

          <button type="submit">Create Task</button>
        </form>
      </section>

      <section>
        <h2>My Tasks ({tasks.length})</h2>

        {loading && <p>Loading tasks...</p>}
        {error && <p className="error">{error}</p>}

        <div className="task-list">
          {tasks.map(task => (
            <article className="task-card" key={task.id}>
              <h3>{task.title}</h3>
              <p>{task.description}</p>

              <span className={`status ${task.status}`}>
                {task.status.replace('_', ' ')}
              </span>

              <div className="actions">
                <button onClick={() => updateStatus(task)}>
                  Next Status
                </button>

                <button
                  className="delete"
                  onClick={() => deleteTask(task.id)}
                >
                  Delete
                </button>
              </div>
            </article>
          ))}
        </div>
      </section>
    </main>
  )
}

export default App