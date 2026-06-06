import { useEffect, useState } from 'react'
import { Link, useNavigate, useParams } from 'react-router-dom'
import { accountAPI, adminAPI, transactionAPI } from '../services/api'
import { EmptyState, ErrorMessage, formatAmount, formatDate, Modal, PageLoader, StatusBadge, SuccessMessage, TypeBadge } from '../components'
import { ArrowLeft, Edit, Snowflake, Lock, RotateCcw, Users } from 'lucide-react'

export default function AccountDetailPage() {
  const { id } = useParams()
  const navigate = useNavigate()
  const [account, setAccount] = useState(null)
  const [transactions, setTransactions] = useState([])
  const [signatories, setSignatories] = useState([])
  const [loading, setLoading] = useState(true)
  const [showEdit, setShowEdit] = useState(false)
  const [form, setForm] = useState({ accountName: '', requiredApprovals: 1, signatoryIds: [] })
  const [saving, setSaving] = useState(false)
  const [message, setMessage] = useState('')
  const [error, setError] = useState('')

  const load = async () => {
    setLoading(true)
    setError('')
    try {
      const [accRes, txRes, sigRes] = await Promise.all([
        accountAPI.getById(id),
        transactionAPI.getAll(),
        adminAPI.getSignatories()
      ])
      setAccount(accRes.data)
      setTransactions(txRes.data.filter(tx => tx.accountId === id))
      setSignatories(sigRes.data)
      setForm({
        accountName: accRes.data.accountName || '',
        requiredApprovals: accRes.data.requiredApprovals || 1,
        signatoryIds: accRes.data.signatories?.map(s => s.id) || []
      })
    } catch (err) {
      setError(err.response?.data?.message || 'Could not load account.')
    } finally {
      setLoading(false)
    }
  }

  useEffect(() => { load() }, [id])

  const toggleSignatory = (sid) => {
    setForm(f => ({
      ...f,
      signatoryIds: f.signatoryIds.includes(sid) ? f.signatoryIds.filter(id => id !== sid) : [...f.signatoryIds, sid]
    }))
  }

  const saveAccount = async (e) => {
    e.preventDefault()
    setSaving(true)
    setError('')
    try {
      const res = await accountAPI.update(id, form)
      setAccount(res.data)
      setShowEdit(false)
      setMessage('Account updated successfully.')
    } catch (err) {
      setError(err.response?.data?.message || 'Failed to update account.')
    } finally {
      setSaving(false)
    }
  }

  const setStatus = async (status) => {
    setError('')
    try {
      const res = await accountAPI.updateStatus(id, status)
      setAccount(res.data)
      setMessage(`Account status changed to ${status}.`)
    } catch (err) {
      setError(err.response?.data?.message || 'Failed to update account status.')
    }
  }

  if (loading) return <PageLoader />
  if (!account) return <div className="page-container"><ErrorMessage message={error || 'Account not found.'} /></div>

  return (
    <div className="page-container">
      <button className="btn btn-ghost btn-sm" onClick={() => navigate(-1)} style={{ marginBottom: 24 }}>
        <ArrowLeft size={16} /> Back
      </button>

      <div className="page-header" style={{ display: 'flex', justifyContent: 'space-between', gap: 20 }}>
        <div>
          <h1>{account.accountName}</h1>
          <p className="mono">{account.accountNumber}</p>
        </div>
        <div style={{ display: 'flex', gap: 10, flexWrap: 'wrap' }}>
          <button className="btn btn-outline" onClick={() => setShowEdit(true)}><Edit size={16} /> Edit</button>
          {account.status !== 'FROZEN' && <button className="btn btn-outline" onClick={() => setStatus('FROZEN')}><Snowflake size={16} /> Freeze</button>}
          {account.status !== 'ACTIVE' && <button className="btn btn-outline" onClick={() => setStatus('ACTIVE')}><RotateCcw size={16} /> Reopen</button>}
          {account.status !== 'CLOSED' && <button className="btn btn-danger" onClick={() => setStatus('CLOSED')}><Lock size={16} /> Close</button>}
        </div>
      </div>

      <SuccessMessage message={message} />
      <ErrorMessage message={error} />

      <div style={{ display: 'grid', gridTemplateColumns: 'repeat(auto-fit, minmax(220px, 1fr))', gap: 20, marginBottom: 24 }}>
        <Metric label="Balance" value={formatAmount(account.balance)} />
        <Metric label="Organization" value={account.organizationName} />
        <Metric label="Approvals" value={`${account.requiredApprovals}/${account.totalSignatories}`} />
        <Metric label="Status" value={account.status || 'ACTIVE'} />
      </div>

      <div className="card" style={{ marginBottom: 24 }}>
        <h2 style={{ fontSize: 16, marginBottom: 16 }}>Signatories</h2>
        <div style={{ display: 'flex', flexWrap: 'wrap', gap: 8 }}>
          {account.signatories?.map(s => (
            <Link key={s.id} to={`/users/${s.id}`} className="btn btn-ghost btn-sm">
              <Users size={14} /> {s.fullName}
            </Link>
          ))}
        </div>
      </div>

      <div className="card" style={{ padding: 0 }}>
        <div style={{ padding: '18px 22px', borderBottom: '1px solid var(--border)' }}>
          <h2 style={{ fontSize: 16 }}>Transactions</h2>
        </div>
        {transactions.length === 0 ? (
          <EmptyState title="No transactions" message="Transactions for this account will appear here." />
        ) : (
          <div className="table-wrapper" style={{ border: 0 }}>
            <table>
              <thead><tr><th>Type</th><th>Amount</th><th>Status</th><th>Initiator</th><th>Created</th></tr></thead>
              <tbody>
                {transactions.map(tx => (
                  <tr key={tx.id} className="clickable-row" onClick={() => navigate(`/transactions/${tx.id}`)}>
                    <td><TypeBadge type={tx.type} /></td>
                    <td className="mono">{formatAmount(tx.amount)}</td>
                    <td><StatusBadge status={tx.status} /></td>
                    <td>{tx.initiatorName}</td>
                    <td>{formatDate(tx.createdAt)}</td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        )}
      </div>

      <Modal open={showEdit} onClose={() => setShowEdit(false)} title="Edit Account" maxWidth={620}>
        <form onSubmit={saveAccount}>
          <div className="form-group">
            <label className="form-label">Account Name</label>
            <input className="form-control" value={form.accountName} onChange={e => setForm({...form, accountName: e.target.value})} required />
          </div>
          <div className="form-group">
            <label className="form-label">Required Approvals</label>
            <input type="number" min={1} className="form-control" value={form.requiredApprovals} onChange={e => setForm({...form, requiredApprovals: parseInt(e.target.value)})} required />
          </div>
          <div className="form-group">
            <label className="form-label">Signatories</label>
            <div style={{ maxHeight: 180, overflowY: 'auto', border: '1px solid var(--border)', borderRadius: 'var(--radius-sm)' }}>
              {signatories.map(s => (
                <label key={s.id} style={{ display: 'flex', gap: 10, padding: 10, borderBottom: '1px solid var(--border)', cursor: 'pointer' }}>
                  <input type="checkbox" checked={form.signatoryIds.includes(s.id)} onChange={() => toggleSignatory(s.id)} />
                  <span>{s.fullName}</span>
                </label>
              ))}
            </div>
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
      <div style={{ fontSize: 20, fontWeight: 700, marginTop: 8 }}>{value}</div>
    </div>
  )
}
