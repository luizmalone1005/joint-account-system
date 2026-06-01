import { useEffect, useState } from 'react'
import { useParams, useNavigate } from 'react-router-dom'
import { transactionAPI } from '../services/api'
import { StatusBadge, TypeBadge, formatAmount, formatDate, PageLoader } from '../components'
import { ArrowLeft, CheckCircle2, XCircle, Clock, User } from 'lucide-react'

const ApprovalIcon = ({ status }) => {
  if (status === 'APPROVED') return <CheckCircle2 size={16} color="var(--green-500)" />
  if (status === 'REJECTED') return <XCircle size={16} color="var(--red-500)" />
  return <Clock size={16} color="var(--amber-500)" />
}

export default function TransactionDetailPage() {
  const { id } = useParams()
  const navigate = useNavigate()
  const [tx, setTx] = useState(null)
  const [loading, setLoading] = useState(true)

  useEffect(() => {
    transactionAPI.getById(id).then(res => setTx(res.data)).finally(() => setLoading(false))
  }, [id])

  if (loading) return <PageLoader />
  if (!tx) return <div style={{ padding: 32, color: 'var(--text-muted)' }}>Transaction not found.</div>

  return (
    <div className="page-container" style={{ maxWidth: 800 }}>
      <button
        className="btn btn-ghost btn-sm"
        onClick={() => navigate(-1)}
        style={{ marginBottom: 24 }}
      >
        <ArrowLeft size={16} /> Back
      </button>

      <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'flex-start', marginBottom: 24 }}>
        <div>
          <h1 style={{ fontSize: 22, fontWeight: 700 }}>Transaction Details</h1>
          <div style={{ fontFamily: 'JetBrains Mono', fontSize: 12, color: 'var(--text-muted)', marginTop: 4 }}>{tx.id}</div>
        </div>
        <div style={{ display: 'flex', gap: 8 }}>
          <TypeBadge type={tx.type} />
          <StatusBadge status={tx.status} />
        </div>
      </div>

      <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 20 }}>
        {/* Main info */}
        <div className="card" style={{ gridColumn: '1 / -1' }}>
          <h3 style={{ fontSize: 14, fontWeight: 600, color: 'var(--text-muted)', marginBottom: 20, textTransform: 'uppercase', letterSpacing: '0.08em' }}>
            Transaction Info
          </h3>
          <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 20 }}>
            <InfoRow label="Amount" value={<span style={{ fontFamily: 'JetBrains Mono', fontSize: 22, fontWeight: 700, color: 'var(--gold-400)' }}>{formatAmount(tx.amount)}</span>} />
            <InfoRow label="Account" value={<><div>{tx.accountName}</div><div style={{ fontFamily: 'JetBrains Mono', fontSize: 12, color: 'var(--text-muted)' }}>{tx.accountNumber}</div></>} />
            <InfoRow label="Initiator" value={tx.initiatorName} />
            <InfoRow label="Created" value={formatDate(tx.createdAt)} />
            {tx.description && <InfoRow label="Description" value={tx.description} />}
            {tx.executedAt && <InfoRow label="Executed" value={formatDate(tx.executedAt)} />}
          </div>
        </div>

        {/* MoMo details */}
        {tx.type === 'MOMO_TRANSFER' && (
          <div className="card">
            <h3 style={{ fontSize: 14, fontWeight: 600, color: 'var(--text-muted)', marginBottom: 20, textTransform: 'uppercase', letterSpacing: '0.08em' }}>
              MoMo Details
            </h3>
            <InfoRow label="Mobile Number" value={<span style={{ fontFamily: 'JetBrains Mono' }}>{tx.momoNumber}</span>} />
            {tx.momoRecipientName && <InfoRow label="Recipient" value={tx.momoRecipientName} />}
            {tx.momoNetwork && <InfoRow label="Network" value={tx.momoNetwork} />}
          </div>
        )}

        {/* Cash withdrawal details */}
        {tx.type === 'CASH_WITHDRAWAL' && (
          <div className="card">
            <h3 style={{ fontSize: 14, fontWeight: 600, color: 'var(--text-muted)', marginBottom: 20, textTransform: 'uppercase', letterSpacing: '0.08em' }}>
              Withdrawal Info
            </h3>
            {tx.withdrawalCode ? (
              <>
                <InfoRow label="Code (Banker Copy)" value={
                  <span style={{ fontFamily: 'JetBrains Mono', fontSize: 20, fontWeight: 700, letterSpacing: '0.2em', color: 'var(--gold-400)' }}>
                    {tx.withdrawalCode}
                  </span>
                } />
                <InfoRow label="Code Expires" value={formatDate(tx.withdrawalCodeExpiresAt)} />
              </>
            ) : (
              <div style={{ color: 'var(--text-muted)', fontSize: 13 }}>
                Withdrawal code will be generated once approved.
              </div>
            )}
          </div>
        )}

        {/* Approval progress */}
        <div className="card" style={{ gridColumn: '1 / -1' }}>
          <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: 20 }}>
            <h3 style={{ fontSize: 14, fontWeight: 600, color: 'var(--text-muted)', textTransform: 'uppercase', letterSpacing: '0.08em' }}>
              Approvals
            </h3>
            <span style={{ fontSize: 13, color: 'var(--text-secondary)' }}>
              {tx.approvedCount} of {tx.requiredApprovals} required
            </span>
          </div>

          {/* Progress bar */}
          <div style={{ marginBottom: 24, background: 'var(--surface-3)', borderRadius: 999, height: 6, overflow: 'hidden' }}>
            <div style={{
              width: `${Math.min(100, (tx.approvedCount / tx.requiredApprovals) * 100)}%`,
              height: '100%', background: 'var(--green-500)',
              borderRadius: 999, transition: 'width 0.4s'
            }} />
          </div>

          {tx.approvals?.map(a => (
            <div key={a.id} style={{
              display: 'flex', alignItems: 'center', gap: 14,
              padding: '14px 0', borderBottom: '1px solid var(--border)'
            }}>
              <div style={{
                width: 36, height: 36, borderRadius: '50%',
                background: 'var(--surface-3)',
                display: 'flex', alignItems: 'center', justifyContent: 'center'
              }}>
                <User size={16} color="var(--text-muted)" />
              </div>
              <div style={{ flex: 1 }}>
                <div style={{ fontWeight: 600, fontSize: 14 }}>{a.signatoryName}</div>
                {a.rejectionReason && (
                  <div style={{ fontSize: 12, color: 'var(--red-500)', marginTop: 2 }}>
                    Reason: {a.rejectionReason}
                  </div>
                )}
                {a.decidedAt && (
                  <div style={{ fontSize: 12, color: 'var(--text-muted)' }}>{formatDate(a.decidedAt)}</div>
                )}
              </div>
              <div style={{ display: 'flex', alignItems: 'center', gap: 6 }}>
                <ApprovalIcon status={a.status} />
                <span style={{ fontSize: 13, fontWeight: 500 }}>{a.status}</span>
              </div>
            </div>
          ))}
        </div>
      </div>
    </div>
  )
}

function InfoRow({ label, value }) {
  return (
    <div style={{ marginBottom: 16 }}>
      <div style={{ fontSize: 11, fontWeight: 600, color: 'var(--text-muted)', textTransform: 'uppercase', letterSpacing: '0.08em', marginBottom: 4 }}>
        {label}
      </div>
      <div style={{ fontSize: 15, color: 'var(--text-primary)' }}>{value}</div>
    </div>
  )
}
