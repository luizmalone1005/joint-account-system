import { useState } from 'react'
import { adminAPI } from '../services/api'
import { formatAmount, formatDate, StatusBadge } from '../components'
import { Search, ShieldCheck, CheckCircle } from 'lucide-react'

export default function WithdrawalVerifyPage() {
  const [code, setCode] = useState('')
  const [result, setResult] = useState(null)
  const [loading, setLoading] = useState(false)
  const [completing, setCompleting] = useState(false)
  const [error, setError] = useState('')
  const [success, setSuccess] = useState('')

  const handleVerify = async (e) => {
    e.preventDefault()
    setError('')
    setResult(null)
    setSuccess('')
    if (code.trim().length !== 8) {
      setError('Withdrawal code must be exactly 8 digits.')
      return
    }
    setLoading(true)
    try {
      const res = await adminAPI.verifyWithdrawalCode(code.trim())
      setResult(res.data)
    } catch (err) {
      setError(err.response?.data?.message || 'Invalid withdrawal code. Please check and try again.')
    } finally {
      setLoading(false)
    }
  }

  const handleComplete = async () => {
    setCompleting(true)
    try {
      await adminAPI.completeWithdrawal(code.trim())
      setSuccess('✅ Withdrawal marked as WITHDRAWN. Cash has been dispensed.')
      setResult({ ...result, status: 'WITHDRAWN' })
    } catch (err) {
      setError(err.response?.data?.message || 'Failed to complete withdrawal.')
    } finally {
      setCompleting(false)
    }
  }

  const canComplete = result &&
    result.status === 'APPROVED' &&
    !result.expired &&
    !success

  return (
    <div className="page-container" style={{ maxWidth: 600 }}>
      <div className="page-header">
        <h1>Verify Withdrawal</h1>
        <p>Enter the 8-digit code provided by the customer to verify and process a cash withdrawal.</p>
      </div>

      {/* Search */}
      <div className="card" style={{ marginBottom: 24 }}>
        <div style={{ display: 'flex', alignItems: 'center', gap: 8, marginBottom: 20 }}>
          <ShieldCheck size={20} color="var(--gold-400)" />
          <h2 style={{ fontSize: 16, fontWeight: 600 }}>Enter Withdrawal Code</h2>
        </div>

        <form onSubmit={handleVerify}>
          <div style={{ display: 'flex', gap: 12 }}>
            <input
              type="text"
              className="form-control"
              value={code}
              onChange={e => setCode(e.target.value.replace(/\D/g, '').slice(0, 8))}
              placeholder="e.g. 12345678"
              maxLength={8}
              style={{ fontFamily: 'JetBrains Mono', fontSize: 20, letterSpacing: '0.2em', flex: 1 }}
            />
            <button
              type="submit"
              className="btn btn-primary"
              disabled={loading || code.length !== 8}
            >
              <Search size={16} />
              {loading ? 'Verifying...' : 'Verify'}
            </button>
          </div>
          <div style={{ fontSize: 12, color: 'var(--text-muted)', marginTop: 8 }}>
            {code.length}/8 digits entered
          </div>
        </form>
      </div>

      {/* Error */}
      {error && (
        <div style={{
          background: 'rgba(229,62,62,0.1)', border: '1px solid var(--red-500)',
          borderRadius: 'var(--radius-md)', padding: '16px 20px', color: 'var(--red-500)',
          fontSize: 14, marginBottom: 20
        }}>
          {error}
        </div>
      )}

      {/* Success */}
      {success && (
        <div style={{
          background: 'rgba(26,171,95,0.1)', border: '1px solid var(--green-500)',
          borderRadius: 'var(--radius-md)', padding: '16px 20px', color: 'var(--green-500)',
          fontSize: 14, marginBottom: 20
        }}>
          {success}
        </div>
      )}

      {/* Result */}
      {result && (
        <div className="card card-gold">
          <h3 style={{ fontSize: 14, fontWeight: 600, color: 'var(--text-muted)', marginBottom: 20, textTransform: 'uppercase', letterSpacing: '0.08em' }}>
            Withdrawal Details
          </h3>

          {result.expired && (
            <div style={{
              background: 'rgba(229,62,62,0.1)', border: '1px solid var(--red-500)',
              borderRadius: 'var(--radius-sm)', padding: '10px 16px', color: 'var(--red-500)',
              fontSize: 13, marginBottom: 16
            }}>
              ⚠️ This withdrawal code has expired. Do NOT dispense cash.
            </div>
          )}

          {[
            ['Account', result.accountName],
            ['Account Number', result.accountNumber],
            ['Amount', <span style={{ fontFamily: 'JetBrains Mono', fontSize: 20, fontWeight: 700, color: 'var(--gold-400)' }}>{formatAmount(result.amount)}</span>],
            ['Initiator', result.initiatorName],
            ['Status', <StatusBadge status={result.status} />],
            ['Code Expires', formatDate(result.codeExpiresAt)],
          ].map(([label, value]) => (
            <div key={label} style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', padding: '12px 0', borderBottom: '1px solid var(--border)' }}>
              <span style={{ fontSize: 13, color: 'var(--text-muted)' }}>{label}</span>
              <span style={{ fontSize: 14, fontWeight: 500 }}>{value}</span>
            </div>
          ))}

          {canComplete && (
            <button
              className="btn btn-primary btn-lg"
              style={{ width: '100%', justifyContent: 'center', marginTop: 24 }}
              onClick={handleComplete}
              disabled={completing}
            >
              <CheckCircle size={18} />
              {completing ? 'Processing...' : 'Mark as Withdrawn — Dispense Cash'}
            </button>
          )}

          {result.status === 'WITHDRAWN' && (
            <div style={{ textAlign: 'center', padding: '20px 0 4px', color: 'var(--green-500)', fontWeight: 600 }}>
              ✅ Cash already dispensed for this transaction.
            </div>
          )}
        </div>
      )}
    </div>
  )
}
