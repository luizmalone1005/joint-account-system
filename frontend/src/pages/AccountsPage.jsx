import { useEffect, useState } from 'react'
import { useNavigate } from 'react-router-dom'
import { accountAPI, adminAPI } from '../services/api'
import { formatAmount, formatDate, PageLoader, EmptyState, Modal } from '../components'
import { Plus, Users } from 'lucide-react'

export default function AccountsPage() {
  const navigate = useNavigate()
  const [accounts, setAccounts] = useState([])
  const [loading, setLoading] = useState(true)
  const [showCreate, setShowCreate] = useState(false)
  const [orgs, setOrgs] = useState([])
  const [signatories, setSignatories] = useState([])
  const [form, setForm] = useState({ accountName: '', organizationId: '', requiredApprovals: 2, signatoryIds: [], initialBalance: 0 })
  const [creating, setCreating] = useState(false)
  const [error, setError] = useState('')

  useEffect(() => {
    Promise.all([
      accountAPI.getAll(),
      adminAPI.getOrganizations(),
      adminAPI.getSignatories()
    ]).then(([accRes, orgRes, sigRes]) => {
      setAccounts(accRes.data)
      setOrgs(orgRes.data)
      setSignatories(sigRes.data)
    }).finally(() => setLoading(false))
  }, [])

  const toggleSignatory = (id) => {
    setForm(f => ({
      ...f,
      signatoryIds: f.signatoryIds.includes(id)
        ? f.signatoryIds.filter(s => s !== id)
        : [...f.signatoryIds, id]
    }))
  }

  const handleCreate = async (e) => {
    e.preventDefault()
    setError('')
    if (form.signatoryIds.length < form.requiredApprovals) {
      setError(`You need at least ${form.requiredApprovals} signatories selected.`)
      return
    }
    setCreating(true)
    try {
      const res = await accountAPI.create(form)
      setAccounts(prev => [res.data, ...prev])
      setShowCreate(false)
      setForm({ accountName: '', organizationId: '', requiredApprovals: 2, signatoryIds: [], initialBalance: 0 })
    } catch (err) {
      setError(err.response?.data?.message || 'Failed to create account.')
    } finally {
      setCreating(false)
    }
  }

  if (loading) return <PageLoader />

  return (
    <div className="page-container">
      <div className="page-header" style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'flex-start' }}>
        <div>
          <h1>Joint Accounts</h1>
          <p>All registered joint accounts and their signatories</p>
        </div>
        <button className="btn btn-primary" onClick={() => setShowCreate(true)}>
          <Plus size={16} /> New Account
        </button>
      </div>

      {accounts.length === 0 ? (
        <EmptyState icon="🏦" title="No accounts yet" message="Create the first joint account to get started." />
      ) : (
        <div style={{ display: 'grid', gridTemplateColumns: 'repeat(auto-fill, minmax(340px, 1fr))', gap: 20 }}>
          {accounts.map(acc => (
            <div key={acc.id} className="card clickable-card" onClick={() => navigate(`/accounts/${acc.id}`)}>
              <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'flex-start', marginBottom: 16 }}>
                <div>
                  <div style={{ fontWeight: 700, fontSize: 16 }}>{acc.accountName}</div>
                  <div style={{ fontFamily: 'JetBrains Mono', fontSize: 12, color: 'var(--text-muted)', marginTop: 2 }}>
                    {acc.accountNumber}
                  </div>
                </div>
                <div style={{
                  background: 'rgba(212,168,67,0.12)', color: 'var(--gold-400)',
                  borderRadius: 'var(--radius-sm)', padding: '4px 10px', fontSize: 12, fontWeight: 600
                }}>
                  {acc.status || 'ACTIVE'}
                </div>
              </div>

              <div style={{ fontSize: 28, fontWeight: 700, fontFamily: 'JetBrains Mono', color: 'var(--text-primary)', marginBottom: 4 }}>
                {formatAmount(acc.balance)}
              </div>
              <div style={{ fontSize: 12, color: 'var(--text-muted)', marginBottom: 16 }}>{acc.organizationName}</div>

              <div style={{ borderTop: '1px solid var(--border)', paddingTop: 14 }}>
                <div style={{ display: 'flex', alignItems: 'center', gap: 6, marginBottom: 8 }}>
                  <Users size={13} color="var(--text-muted)" />
                  <span style={{ fontSize: 12, color: 'var(--text-muted)' }}>Signatories</span>
                </div>
                <div style={{ display: 'flex', flexWrap: 'wrap', gap: 6 }}>
                  {acc.signatories?.map(s => (
                    <span key={s.id} style={{
                      background: 'var(--surface-3)', borderRadius: 999,
                      padding: '3px 10px', fontSize: 12, color: 'var(--text-secondary)'
                    }}>
                      {s.fullName}
                    </span>
                  ))}
                </div>
              </div>

              <div style={{ fontSize: 11, color: 'var(--text-muted)', marginTop: 12 }}>
                Created {formatDate(acc.createdAt)} · {acc.requiredApprovals}/{acc.totalSignatories} approvals
              </div>
            </div>
          ))}
        </div>
      )}

      {/* Create Account Modal */}
      <Modal open={showCreate} onClose={() => setShowCreate(false)} title="Create Joint Account" maxWidth={560}>
        {error && (
          <div style={{ background: 'rgba(229,62,62,0.1)', border: '1px solid var(--red-500)', borderRadius: 'var(--radius-sm)', padding: '10px 14px', color: 'var(--red-500)', fontSize: 13, marginBottom: 16 }}>
            {error}
          </div>
        )}
        <form onSubmit={handleCreate}>
          <div className="form-group">
            <label className="form-label">Account Name</label>
            <input className="form-control" value={form.accountName} onChange={e => setForm({...form, accountName: e.target.value})} placeholder="e.g. KTA Operating Fund" required />
          </div>
          <div className="form-group">
            <label className="form-label">Organization</label>
            <select className="form-control" value={form.organizationId} onChange={e => setForm({...form, organizationId: e.target.value})} required>
              <option value="">Select organization...</option>
              {orgs.map(o => <option key={o.id} value={o.id}>{o.name}</option>)}
            </select>
          </div>
          <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 16 }}>
            <div className="form-group">
              <label className="form-label">Required Approvals</label>
              <input type="number" className="form-control" min={1} value={form.requiredApprovals} onChange={e => setForm({...form, requiredApprovals: parseInt(e.target.value)})} required />
            </div>
            <div className="form-group">
              <label className="form-label">Initial Balance (GHS)</label>
              <input type="number" className="form-control" min={0} step="0.01" value={form.initialBalance} onChange={e => setForm({...form, initialBalance: parseFloat(e.target.value)})} />
            </div>
          </div>
          <div className="form-group">
            <label className="form-label">Signatories ({form.signatoryIds.length} selected)</label>
            <div style={{ maxHeight: 160, overflowY: 'auto', background: 'var(--surface-3)', borderRadius: 'var(--radius-sm)', border: '1px solid var(--border)' }}>
              {signatories.map(s => (
                <label key={s.id} style={{ display: 'flex', alignItems: 'center', gap: 12, padding: '10px 14px', cursor: 'pointer', borderBottom: '1px solid var(--border)' }}>
                  <input type="checkbox" checked={form.signatoryIds.includes(s.id)} onChange={() => toggleSignatory(s.id)} />
                  <div>
                    <div style={{ fontSize: 14, fontWeight: 500 }}>{s.fullName}</div>
                    <div style={{ fontSize: 12, color: 'var(--text-muted)' }}>{s.email}</div>
                  </div>
                </label>
              ))}
            </div>
          </div>
          <div style={{ display: 'flex', gap: 12, justifyContent: 'flex-end', marginTop: 8 }}>
            <button type="button" className="btn btn-outline" onClick={() => setShowCreate(false)}>Cancel</button>
            <button type="submit" className="btn btn-primary" disabled={creating}>
              {creating ? 'Creating...' : 'Create Account'}
            </button>
          </div>
        </form>
      </Modal>
    </div>
  )
}
