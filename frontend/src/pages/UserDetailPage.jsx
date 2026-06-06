import { useEffect, useState } from 'react'
import { Link, useNavigate, useParams } from 'react-router-dom'
import { accountAPI, userAPI } from '../services/api'
import { EmptyState, ErrorMessage, formatAmount, formatDate, Modal, PageLoader, SuccessMessage } from '../components'
import { ArrowLeft, Edit, Power, UserCircle } from 'lucide-react'

export default function UserDetailPage() {
  const { id } = useParams()
  const navigate = useNavigate()
  const [user, setUser] = useState(null)
  const [accounts, setAccounts] = useState([])
  const [form, setForm] = useState({ fullName: '', email: '', phoneNumber: '' })
  const [loading, setLoading] = useState(true)
  const [saving, setSaving] = useState(false)
  const [showEdit, setShowEdit] = useState(false)
  const [error, setError] = useState('')
  const [message, setMessage] = useState('')

  const load = async () => {
    setLoading(true)
    setError('')
    try {
      const [userRes, accRes] = await Promise.all([userAPI.getById(id), accountAPI.getAll()])
      const current = userRes.data
      setUser(current)
      setAccounts(accRes.data.filter(acc => acc.signatories?.some(s => s.id === id)))
      setForm({
        fullName: current.fullName || '',
        email: current.email || '',
        phoneNumber: current.phoneNumber || ''
      })
    } catch (err) {
      setError(err.response?.data?.message || 'Could not load user.')
    } finally {
      setLoading(false)
    }
  }

  useEffect(() => { load() }, [id])

  const saveUser = async (e) => {
    e.preventDefault()
    setSaving(true)
    setError('')
    try {
      const res = await userAPI.update(id, form)
      setUser(res.data)
      setShowEdit(false)
      setMessage('User updated successfully.')
    } catch (err) {
      setError(err.response?.data?.message || 'Failed to update user.')
    } finally {
      setSaving(false)
    }
  }

  const toggleEnabled = async () => {
    setError('')
    try {
      const res = await userAPI.updateEnabled(id, !user.enabled)
      setUser(res.data)
      setMessage(res.data.enabled ? 'User enabled.' : 'User disabled.')
    } catch (err) {
      setError(err.response?.data?.message || 'Failed to update user status.')
    }
  }

  if (loading) return <PageLoader />
  if (!user) return <div className="page-container"><ErrorMessage message={error || 'User not found.'} /></div>

  return (
    <div className="page-container">
      <button className="btn btn-ghost btn-sm" onClick={() => navigate(-1)} style={{ marginBottom: 24 }}>
        <ArrowLeft size={16} /> Back
      </button>

      <div className="page-header" style={{ display: 'flex', justifyContent: 'space-between', gap: 20 }}>
        <div style={{ display: 'flex', gap: 16, alignItems: 'center' }}>
          <div style={{
            width: 54, height: 54, borderRadius: '50%', background: 'var(--gold-500)',
            color: 'var(--navy-950)', display: 'flex', alignItems: 'center',
            justifyContent: 'center', fontWeight: 800, fontSize: 22
          }}>
            {user.fullName?.charAt(0) || <UserCircle size={22} />}
          </div>
          <div>
            <h1>{user.fullName}</h1>
            <p>{user.role} · {user.enabled ? 'Enabled' : 'Disabled'}</p>
          </div>
        </div>
        <div style={{ display: 'flex', gap: 10 }}>
          <button className="btn btn-outline" onClick={() => setShowEdit(true)}><Edit size={16} /> Edit</button>
          <button className={user.enabled ? 'btn btn-danger' : 'btn btn-primary'} onClick={toggleEnabled}>
            <Power size={16} /> {user.enabled ? 'Disable' : 'Enable'}
          </button>
        </div>
      </div>

      <SuccessMessage message={message} />
      <ErrorMessage message={error} />

      <div style={{ display: 'grid', gridTemplateColumns: 'repeat(auto-fit, minmax(220px, 1fr))', gap: 20, marginBottom: 24 }}>
        <Metric label="Email" value={user.email} />
        <Metric label="Phone" value={user.phoneNumber || '—'} />
        <Metric label="Role" value={user.role} />
        <Metric label="Created" value={formatDate(user.createdAt)} />
      </div>

      <div className="card">
        <h2 style={{ fontSize: 16, marginBottom: 16 }}>Associated Accounts</h2>
        {accounts.length === 0 ? (
          <EmptyState title="No accounts" message="This user is not attached to any account." />
        ) : (
          <div style={{ display: 'grid', gridTemplateColumns: 'repeat(auto-fill, minmax(280px, 1fr))', gap: 16 }}>
            {accounts.map(acc => (
              <Link key={acc.id} to={`/accounts/${acc.id}`} className="card clickable-card" style={{ textDecoration: 'none' }}>
                <div style={{ fontWeight: 700, color: 'var(--text-primary)' }}>{acc.accountName}</div>
                <div className="mono" style={{ fontSize: 12, color: 'var(--text-muted)' }}>{acc.accountNumber}</div>
                <div style={{ color: 'var(--gold-400)', fontWeight: 700, marginTop: 12 }}>{formatAmount(acc.balance)}</div>
              </Link>
            ))}
          </div>
        )}
      </div>

      <Modal open={showEdit} onClose={() => setShowEdit(false)} title="Edit User">
        <form onSubmit={saveUser}>
          <div className="form-group">
            <label className="form-label">Full Name</label>
            <input className="form-control" value={form.fullName} onChange={e => setForm({...form, fullName: e.target.value})} required />
          </div>
          <div className="form-group">
            <label className="form-label">Email</label>
            <input type="email" className="form-control" value={form.email} onChange={e => setForm({...form, email: e.target.value})} required />
          </div>
          <div className="form-group">
            <label className="form-label">Phone</label>
            <input className="form-control" value={form.phoneNumber} onChange={e => setForm({...form, phoneNumber: e.target.value})} />
          </div>
          <div style={{ display: 'flex', justifyContent: 'flex-end', gap: 10 }}>
            <button type="button" className="btn btn-outline" onClick={() => setShowEdit(false)}>Cancel</button>
            <button type="submit" className="btn btn-primary" disabled={saving}>{saving ? 'Saving...' : 'Save'}</button>
          </div>
        </form>
      </Modal>
    </div>
  )
}

function Metric({ label, value }) {
  return (
    <div className="card">
      <div className="stat-label">{label}</div>
      <div style={{ fontSize: 16, fontWeight: 700, marginTop: 8, overflowWrap: 'anywhere' }}>{value}</div>
    </div>
  )
}
