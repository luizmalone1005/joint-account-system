import { useEffect, useState } from 'react'
import { Link } from 'react-router-dom'
import { transactionAPI } from '../services/api'
import { StatusBadge, TypeBadge, formatAmount, formatDate, PageLoader, EmptyState } from '../components'
import { TrendingUp, Clock, CheckCircle, XCircle, Banknote, ArrowLeftRight } from 'lucide-react'

export default function DashboardPage() {
  const [stats, setStats] = useState(null)
  const [transactions, setTransactions] = useState([])
  const [loading, setLoading] = useState(true)

  useEffect(() => {
    Promise.all([
      transactionAPI.getStats(),
      transactionAPI.getAll()
    ]).then(([statsRes, txRes]) => {
      setStats(statsRes.data)
      setTransactions(txRes.data.slice(0, 8))
    }).finally(() => setLoading(false))
  }, [])

  if (loading) return <PageLoader />

  const statCards = [
    { label: 'Total Transactions', value: stats?.totalTransactions ?? 0, icon: ArrowLeftRight, color: 'gold' },
    { label: 'Pending Approval', value: stats?.pendingTransactions ?? 0, icon: Clock, color: 'amber' },
    { label: 'Completed (MoMo)', value: stats?.completedTransactions ?? 0, icon: CheckCircle, color: 'green' },
    { label: 'Withdrawn (Cash)', value: stats?.withdrawnTransactions ?? 0, icon: Banknote, color: 'blue' },
    { label: 'Cancelled', value: stats?.cancelledTransactions ?? 0, icon: XCircle, color: 'red' },
    { label: 'Total Volume', value: formatAmount(stats?.totalVolume ?? 0), icon: TrendingUp, color: 'gold', isAmount: true },
  ]

  return (
    <div className="page-container">
      <div className="page-header">
        <h1>Dashboard</h1>
        <p>Overview of all joint account activity</p>
      </div>

      {/* Stat cards */}
      <div className="stat-grid">
        {statCards.map(({ label, value, icon: Icon, color, isAmount }) => (
          <div key={label} className={`stat-card ${color}`}>
            <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'flex-start' }}>
              <div className="stat-label">{label}</div>
              <Icon size={18} color="var(--text-muted)" />
            </div>
            <div className="stat-value" style={{ fontSize: isAmount ? 22 : 32 }}>{value}</div>
          </div>
        ))}
      </div>

      {/* Recent Transactions */}
      <div className="card" style={{ padding: 0 }}>
        <div style={{ padding: '20px 24px', borderBottom: '1px solid var(--border)', display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
          <h2 style={{ fontSize: 16, fontWeight: 700 }}>Recent Transactions</h2>
          <Link to="/transactions" className="btn btn-ghost btn-sm">View all →</Link>
        </div>

        {transactions.length === 0 ? (
          <EmptyState icon="📋" title="No transactions yet" message="Transactions will appear here once signatories start creating them." />
        ) : (
          <div className="table-wrapper" style={{ border: 'none', borderRadius: 0 }}>
            <table>
              <thead>
                <tr>
                  <th>Account</th>
                  <th>Type</th>
                  <th>Amount</th>
                  <th>Initiator</th>
                  <th>Approvals</th>
                  <th>Status</th>
                  <th>Date</th>
                </tr>
              </thead>
              <tbody>
                {transactions.map(tx => (
                  <tr key={tx.id}>
                    <td>
                      <Link to={`/transactions/${tx.id}`} style={{ color: 'var(--gold-400)', textDecoration: 'none' }}>
                        {tx.accountName}
                      </Link>
                      <div style={{ fontSize: 12, color: 'var(--text-muted)', fontFamily: 'JetBrains Mono' }}>
                        {tx.accountNumber}
                      </div>
                    </td>
                    <td><TypeBadge type={tx.type} /></td>
                    <td style={{ fontFamily: 'JetBrains Mono', fontWeight: 600 }}>{formatAmount(tx.amount)}</td>
                    <td>{tx.initiatorName}</td>
                    <td>
                      <span style={{ fontSize: 13 }}>
                        {tx.approvedCount} / {tx.requiredApprovals}
                      </span>
                    </td>
                    <td><StatusBadge status={tx.status} /></td>
                    <td style={{ fontSize: 12, color: 'var(--text-muted)' }}>{formatDate(tx.createdAt)}</td>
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
