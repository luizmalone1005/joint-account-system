import { useEffect, useState } from 'react'
import { useNavigate } from 'react-router-dom'
import { adminAPI, userAPI } from '../services/api'
import { formatDate, PageLoader, EmptyState, Modal } from '../components'
import { Plus, Building2 } from 'lucide-react'

export function OrganizationsPage() {
  const navigate = useNavigate()
  const [orgs, setOrgs] = useState([])
  const [loading, setLoading] = useState(true)
  const [showCreate, setShowCreate] = useState(false)
  const [form, setForm] = useState({ name: '', description: '', registrationNumber: '' })
  const [creating, setCreating] = useState(false)

  useEffect(() => {
    adminAPI.getOrganizations().then(res => setOrgs(res.data)).finally(() => setLoading(false))
  }, [])

  const handleCreate = async (e) => {
    e.preventDefault()
    setCreating(true)
    try {
      const res = await adminAPI.createOrganization(form)
      setOrgs(prev => [res.data, ...prev])
      setShowCreate(false)
      setForm({ name: '', description: '', registrationNumber: '' })
    } finally { setCreating(false) }
  }

  if (loading) return <PageLoader />

  return (
    <div className="page-container">
      <div className="page-header" style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'flex-start' }}>
        <div>
          <h1>Organizations</h1>
          <p>Manage organizations that hold joint accounts</p>
        </div>
        <button className="btn btn-primary" onClick={() => setShowCreate(true)}>
          <Plus size={16} /> Add Organization
        </button>
      </div>

      {orgs.length === 0 ? (
        <EmptyState icon="🏢" title="No organizations yet" message="Add an organization to start creating joint accounts." />
      ) : (
        <div className="card" style={{ padding: 0 }}>
          <div className="table-wrapper" style={{ border: 'none', borderRadius: 'var(--radius-lg)' }}>
            <table>
              <thead>
                <tr>
                  <th>Organization</th>
                  <th>Reg. Number</th>
                  <th>Accounts</th>
                  <th>Created</th>
                </tr>
              </thead>
              <tbody>
                {orgs.map(o => (
                  <tr key={o.id} className="clickable-row" onClick={() => navigate(`/organizations/${o.id}`)}>
                    <td>
                      <div style={{ display: 'flex', alignItems: 'center', gap: 10 }}>
                        <div style={{ width: 32, height: 32, borderRadius: 8, background: 'var(--surface-3)', display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
                          <Building2 size={16} color="var(--gold-400)" />
                        </div>
                        <div>
                          <div style={{ fontWeight: 600 }}>{o.name}</div>
                          {o.description && <div style={{ fontSize: 12, color: 'var(--text-muted)' }}>{o.description}</div>}
                        </div>
                      </div>
                    </td>
                    <td style={{ fontFamily: 'JetBrains Mono', fontSize: 13 }}>{o.registrationNumber || '—'}</td>
                    <td>{o.accountCount}</td>
                    <td style={{ fontSize: 13, color: 'var(--text-muted)' }}>{formatDate(o.createdAt)}</td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        </div>
      )}

      <Modal open={showCreate} onClose={() => setShowCreate(false)} title="Add Organization">
        <form onSubmit={handleCreate}>
          <div className="form-group">
            <label className="form-label">Organization Name</label>
            <input className="form-control" value={form.name} onChange={e => setForm({...form, name: e.target.value})} placeholder="e.g. Kumasi Traders Association" required />
          </div>
          <div className="form-group">
            <label className="form-label">Description</label>
            <input className="form-control" value={form.description} onChange={e => setForm({...form, description: e.target.value})} placeholder="Brief description..." />
          </div>
          <div className="form-group">
            <label className="form-label">Registration Number</label>
            <input className="form-control" value={form.registrationNumber} onChange={e => setForm({...form, registrationNumber: e.target.value})} placeholder="e.g. KTA-2024-001" />
          </div>
          <div style={{ display: 'flex', gap: 12, justifyContent: 'flex-end' }}>
            <button type="button" className="btn btn-outline" onClick={() => setShowCreate(false)}>Cancel</button>
            <button type="submit" className="btn btn-primary" disabled={creating}>
              {creating ? 'Saving...' : 'Create Organization'}
            </button>
          </div>
        </form>
      </Modal>
    </div>
  )
}

export function UsersPage() {
  const navigate = useNavigate()
  const [users, setUsers] = useState([])
  const [loading, setLoading] = useState(true)

  useEffect(() => {
    userAPI.getAll().then(res => setUsers(res.data)).finally(() => setLoading(false))
  }, [])

  if (loading) return <PageLoader />

  return (
    <div className="page-container">
      <div className="page-header">
        <h1>Users</h1>
        <p>All registered banker and signatory users in the system</p>
      </div>

      {users.length === 0 ? (
        <EmptyState icon="👥" title="No users yet" message="Users will appear here after registration." />
      ) : (
        <div className="card" style={{ padding: 0 }}>
          <div className="table-wrapper" style={{ border: 'none', borderRadius: 'var(--radius-lg)' }}>
            <table>
              <thead>
                <tr>
                  <th>Name</th>
                  <th>Email</th>
                  <th>Phone</th>
                  <th>Role</th>
                  <th>Status</th>
                </tr>
              </thead>
              <tbody>
                {users.map(s => (
                  <tr key={s.id} className="clickable-row" onClick={() => navigate(`/users/${s.id}`)}>
                    <td>
                      <div style={{ display: 'flex', alignItems: 'center', gap: 10 }}>
                        <div style={{
                          width: 32, height: 32, borderRadius: '50%',
                          background: 'var(--gold-500)', color: 'var(--navy-950)',
                          display: 'flex', alignItems: 'center', justifyContent: 'center',
                          fontWeight: 700, fontSize: 13
                        }}>
                          {s.fullName?.charAt(0)}
                        </div>
                        {s.fullName}
                      </div>
                    </td>
                    <td>{s.email}</td>
                    <td style={{ fontFamily: 'JetBrains Mono', fontSize: 13 }}>{s.phoneNumber || '—'}</td>
                    <td>{s.role}</td>
                    <td>{s.enabled ? 'Enabled' : 'Disabled'}</td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        </div>
      )}
    </div>
  )
}
