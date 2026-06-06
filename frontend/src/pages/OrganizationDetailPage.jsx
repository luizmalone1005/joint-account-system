import { useEffect, useState } from 'react'
import { Link, useNavigate, useParams } from 'react-router-dom'
import { accountAPI, adminAPI, userAPI } from '../services/api'
import { EmptyState, ErrorMessage, formatAmount, formatDate, Modal, PageLoader, SuccessMessage } from '../components'
import { ArrowLeft, Edit, Building2 } from 'lucide-react'

export default function OrganizationDetailPage() {
  const { id } = useParams()
  const navigate = useNavigate()
  const [organization, setOrganization] = useState(null)
  const [accounts, setAccounts] = useState([])
  const [users, setUsers] = useState([])
  const [form, setForm] = useState({ name: '', description: '', registrationNumber: '' })
  const [loading, setLoading] = useState(true)
  const [saving, setSaving] = useState(false)
  const [showEdit, setShowEdit] = useState(false)
  const [error, setError] = useState('')
  const [message, setMessage] = useState('')

  const load = async () => {
    setLoading(true)
    setError('')
    try {
      const [orgRes, accRes, usersRes] = await Promise.all([
        adminAPI.getOrganization(id),
        accountAPI.getAll(),
        userAPI.getAll()
      ])
      const org = orgRes.data
      const orgAccounts = accRes.data.filter(acc => acc.organizationId === id)
      const userIds = new Set(orgAccounts.flatMap(acc => acc.signatories?.map(s => s.id) || []))
      setOrganization(org)
      setAccounts(orgAccounts)
      setUsers(usersRes.data.filter(user => userIds.has(user.id)))
      setForm({
        name: org.name || '',
        description: org.description || '',
        registrationNumber: org.registrationNumber || ''
      })
    } catch (err) {
      setError(err.response?.data?.message || 'Could not load organization.')
    } finally {
      setLoading(false)
    }
  }

  useEffect(() => { load() }, [id])

  const saveOrganization = async (e) => {
    e.preventDefault()
    setSaving(true)
    setError('')
    try {
      const res = await adminAPI.updateOrganization(id, form)
      setOrganization(res.data)
      setShowEdit(false)
      setMessage('Organization updated successfully.')
    } catch (err) {
      setError(err.response?.data?.message || 'Failed to update organization.')
    } finally {
      setSaving(false)
    }
  }

  if (loading) return <PageLoader />
  if (!organization) return <div className="page-container"><ErrorMessage message={error || 'Organization not found.'} /></div>

  return (
    <div className="page-container">
      <button className="btn btn-ghost btn-sm" onClick={() => navigate(-1)} style={{ marginBottom: 24 }}>
        <ArrowLeft size={16} /> Back
      </button>

      <div className="page-header" style={{ display: 'flex', justifyContent: 'space-between', gap: 20 }}>
        <div>
          <h1>{organization.name}</h1>
          <p>{organization.description || 'No description provided'}</p>
        </div>
        <button className="btn btn-outline" onClick={() => setShowEdit(true)}><Edit size={16} /> Edit</button>
      </div>

      <SuccessMessage message={message} />
      <ErrorMessage message={error} />

      <div style={{ display: 'grid', gridTemplateColumns: 'repeat(auto-fit, minmax(220px, 1fr))', gap: 20, marginBottom: 24 }}>
        <Metric label="Registration Number" value={organization.registrationNumber || '—'} />
        <Metric label="Created" value={formatDate(organization.createdAt)} />
        <Metric label="Accounts" value={accounts.length} />
        <Metric label="Users" value={users.length} />
      </div>

      <Section title="Accounts">
        {accounts.length === 0 ? (
          <EmptyState title="No accounts" message="Accounts belonging to this organization will appear here." />
        ) : (
          <div style={{ display: 'grid', gridTemplateColumns: 'repeat(auto-fill, minmax(280px, 1fr))', gap: 16 }}>
            {accounts.map(acc => (
              <Link key={acc.id} to={`/accounts/${acc.id}`} className="card clickable-card" style={{ textDecoration: 'none' }}>
                <div style={{ fontWeight: 700, color: 'var(--text-primary)' }}>{acc.accountName}</div>
                <div className="mono" style={{ fontSize: 12, color: 'var(--text-muted)' }}>{acc.accountNumber}</div>
                <div style={{ fontSize: 22, fontWeight: 700, color: 'var(--gold-400)', marginTop: 14 }}>{formatAmount(acc.balance)}</div>
                <div style={{ fontSize: 12, color: 'var(--text-secondary)', marginTop: 8 }}>{acc.requiredApprovals}/{acc.totalSignatories} approvals</div>
              </Link>
            ))}
          </div>
        )}
      </Section>

      <Section title="Users">
        {users.length === 0 ? (
          <EmptyState title="No linked users" message="Users are inferred from signatories on this organization's accounts." />
        ) : (
          <div className="table-wrapper">
            <table>
              <thead><tr><th>Name</th><th>Email</th><th>Phone</th><th>Role</th></tr></thead>
              <tbody>
                {users.map(user => (
                  <tr key={user.id} className="clickable-row" onClick={() => navigate(`/users/${user.id}`)}>
                    <td>{user.fullName}</td>
                    <td>{user.email}</td>
                    <td className="mono">{user.phoneNumber || '—'}</td>
                    <td>{user.role}</td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        )}
      </Section>

      <Modal open={showEdit} onClose={() => setShowEdit(false)} title="Edit Organization">
        <form onSubmit={saveOrganization}>
          <div className="form-group">
            <label className="form-label">Organization Name</label>
            <input className="form-control" value={form.name} onChange={e => setForm({...form, name: e.target.value})} required />
          </div>
          <div className="form-group">
            <label className="form-label">Description</label>
            <input className="form-control" value={form.description} onChange={e => setForm({...form, description: e.target.value})} />
          </div>
          <div className="form-group">
            <label className="form-label">Registration Number</label>
            <input className="form-control" value={form.registrationNumber} onChange={e => setForm({...form, registrationNumber: e.target.value})} />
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

function Section({ title, children }) {
  return (
    <div className="card" style={{ marginBottom: 24 }}>
      <h2 style={{ fontSize: 16, marginBottom: 16 }}>{title}</h2>
      {children}
    </div>
  )
}

function Metric({ label, value }) {
  return (
    <div className="card">
      <Building2 size={18} color="var(--gold-400)" />
      <div className="stat-label" style={{ marginTop: 12 }}>{label}</div>
      <div style={{ fontSize: 18, fontWeight: 700, marginTop: 6 }}>{value}</div>
    </div>
  )
}
