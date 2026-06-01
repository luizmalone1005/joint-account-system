import { useEffect, useState } from 'react'
import { Link } from 'react-router-dom'
import { transactionAPI } from '../services/api'
import { StatusBadge, TypeBadge, formatAmount, formatDate, PageLoader, EmptyState } from '../components'
import { Filter } from 'lucide-react'

const STATUS_FILTERS = ['ALL', 'PENDING', 'APPROVED', 'COMPLETED', 'CANCELLED', 'WITHDRAWN']

export default function TransactionsPage() {
  const [transactions, setTransactions] = useState([])
  const [filtered, setFiltered] = useState([])
  const [loading, setLoading] = useState(true)
  const [statusFilter, setStatusFilter] = useState('ALL')
  const [typeFilter, setTypeFilter] = useState('ALL')

  useEffect(() => {
    transactionAPI.getAll().then(res => {
      setTransactions(res.data)
      setFiltered(res.data)
    }).finally(() => setLoading(false))
  }, [])

  useEffect(() => {
    let result = transactions
    if (statusFilter !== 'ALL') result = result.filter(t => t.status === statusFilter)
    if (typeFilter !== 'ALL') result = result.filter(t => t.type === typeFilter)
    setFiltered(result)
  }, [statusFilter, typeFilter, transactions])

  if (loading) return <PageLoader />

  return (
    <div className="page-container">
      <div className="page-header">
        <h1>Transactions</h1>
        <p>All transactions across all joint accounts</p>
      </div>

      {/* Filters */}
      <div className="card" style={{ padding: '16px 20px', marginBottom: 24 }}>
        <div style={{ display: 'flex', alignItems: 'center', gap: 16, flexWrap: 'wrap' }}>
          <div style={{ display: 'flex', alignItems: 'center', gap: 8, color: 'var(--text-muted)', fontSize: 13 }}>
            <Filter size={15} /> Filters:
          </div>

          {/* Status filter */}
          <div style={{ display: 'flex', gap: 6, flexWrap: 'wrap' }}>
            {STATUS_FILTERS.map(s => (
              <button
                key={s}
                onClick={() => setStatusFilter(s)}
                className="btn btn-sm"
                style={{
                  background: statusFilter === s ? 'var(--gold-500)' : 'var(--surface-3)',
                  color: statusFilter === s ? 'var(--navy-950)' : 'var(--text-secondary)',
                  border: 'none'
                }}
              >{s}</button>
            ))}
          </div>

          <div style={{ width: 1, height: 20, background: 'var(--border)' }} />

          {/* Type filter */}
          <select
            className="form-control"
            style={{ width: 180 }}
            value={typeFilter}
            onChange={e => setTypeFilter(e.target.value)}
          >
            <option value="ALL">All Types</option>
            <option value="MOMO_TRANSFER">MoMo Transfer</option>
            <option value="CASH_WITHDRAWAL">Cash Withdrawal</option>
          </select>

          <div style={{ marginLeft: 'auto', color: 'var(--text-muted)', fontSize: 13 }}>
            {filtered.length} result{filtered.length !== 1 ? 's' : ''}
          </div>
        </div>
      </div>

      {/* Table */}
      <div className="card" style={{ padding: 0 }}>
        {filtered.length === 0 ? (
          <EmptyState icon="📋" title="No transactions found" message="Try adjusting the filters above." />
        ) : (
          <div className="table-wrapper" style={{ border: 'none', borderRadius: 'var(--radius-lg)' }}>
            <table>
              <thead>
                <tr>
                  <th>Account</th>
                  <th>Type</th>
                  <th>Amount</th>
                  <th>Initiator</th>
                  <th>Approvals</th>
                  <th>Status</th>
                  <th>Created</th>
                  <th></th>
                </tr>
              </thead>
              <tbody>
                {filtered.map(tx => (
                  <tr key={tx.id}>
                    <td>
                      <div style={{ fontWeight: 600 }}>{tx.accountName}</div>
                      <div style={{ fontSize: 12, color: 'var(--text-muted)', fontFamily: 'JetBrains Mono' }}>
                        {tx.accountNumber}
                      </div>
                    </td>
                    <td><TypeBadge type={tx.type} /></td>
                    <td>
                      <span style={{ fontFamily: 'JetBrains Mono', fontWeight: 600, color: 'var(--text-primary)' }}>
                        {formatAmount(tx.amount)}
                      </span>
                    </td>
                    <td>{tx.initiatorName}</td>
                    <td>
                      <div style={{ display: 'flex', alignItems: 'center', gap: 6 }}>
                        <div style={{
                          width: 60, height: 4, borderRadius: 2,
                          background: 'var(--surface-3)', overflow: 'hidden'
                        }}>
                          <div style={{
                            width: `${Math.min(100, (tx.approvedCount / tx.requiredApprovals) * 100)}%`,
                            height: '100%', background: 'var(--green-500)', borderRadius: 2,
                            transition: 'width 0.3s'
                          }} />
                        </div>
                        <span style={{ fontSize: 12, color: 'var(--text-muted)' }}>
                          {tx.approvedCount}/{tx.requiredApprovals}
                        </span>
                      </div>
                    </td>
                    <td><StatusBadge status={tx.status} /></td>
                    <td style={{ fontSize: 12, color: 'var(--text-muted)' }}>{formatDate(tx.createdAt)}</td>
                    <td>
                      <Link
                        to={`/transactions/${tx.id}`}
                        className="btn btn-ghost btn-sm"
                        style={{ fontSize: 12 }}
                      >
                        View →
                      </Link>
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        )}
      </div>
    </div>
  )
}
