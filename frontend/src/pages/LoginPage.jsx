import { useState } from 'react'
import { useNavigate } from 'react-router-dom'
import { useAuth } from '../context/AuthContext'
import { Eye, EyeOff, Shield } from 'lucide-react'

export default function LoginPage() {
  const [form, setForm] = useState({ email: 'banker@jointbank.com', password: 'password123' })
  const [showPass, setShowPass] = useState(false)
  const [loading, setLoading] = useState(false)
  const [error, setError] = useState('')
  const { login } = useAuth()
  const navigate = useNavigate()

  const handleSubmit = async (e) => {
    e.preventDefault()
    setError('')
    setLoading(true)
    try {
      const user = await login(form.email, form.password)
      if (user.role !== 'BANKER') {
        setError('This portal is for bankers only. Please use the mobile app.')
        localStorage.clear()
        return
      }
      navigate('/')
    } catch (err) {
      setError(err.response?.data?.message || 'Invalid credentials. Please try again.')
    } finally {
      setLoading(false)
    }
  }

  return (
    <div style={{
      minHeight: '100vh', display: 'flex', alignItems: 'center', justifyContent: 'center',
      background: 'var(--navy-950)',
      backgroundImage: `
        radial-gradient(ellipse at 20% 50%, rgba(212,168,67,0.06) 0%, transparent 60%),
        radial-gradient(ellipse at 80% 20%, rgba(59,130,246,0.04) 0%, transparent 50%)
      `
    }}>
      <div style={{ width: '100%', maxWidth: 420, padding: '0 24px' }}>

        {/* Logo */}
        <div style={{ textAlign: 'center', marginBottom: 40 }}>
          <div style={{
            width: 64, height: 64, borderRadius: 18,
            background: 'var(--gold-500)',
            display: 'inline-flex', alignItems: 'center', justifyContent: 'center',
            marginBottom: 16, boxShadow: '0 8px 32px rgba(212,168,67,0.3)'
          }}>
            <span style={{ color: 'var(--navy-950)', fontWeight: 800, fontSize: 28 }}>J</span>
          </div>
          <h1 style={{ fontSize: 26, fontWeight: 700, color: 'var(--text-primary)' }}>JointBank</h1>
          <p style={{ color: 'var(--text-muted)', marginTop: 6, fontSize: 14 }}>Banker Administration Portal</p>
        </div>

        {/* Card */}
        <div className="card" style={{ padding: 32 }}>
          <div style={{ display: 'flex', alignItems: 'center', gap: 8, marginBottom: 24 }}>
            <Shield size={18} color="var(--gold-400)" />
            <span style={{ fontSize: 14, fontWeight: 600, color: 'var(--text-secondary)' }}>Secure Sign In</span>
          </div>

          {error && (
            <div style={{
              background: 'rgba(229,62,62,0.1)', border: '1px solid var(--red-500)',
              borderRadius: 'var(--radius-sm)', padding: '12px 16px',
              color: 'var(--red-500)', fontSize: 13, marginBottom: 20
            }}>
              {error}
            </div>
          )}

          <form onSubmit={handleSubmit}>
            <div className="form-group">
              <label className="form-label">Email Address</label>
              <input
                type="email"
                className="form-control"
                value={form.email}
                onChange={e => setForm({ ...form, email: e.target.value })}
                placeholder="banker@jointbank.com"
                required
              />
            </div>

            <div className="form-group">
              <label className="form-label">Password</label>
              <div style={{ position: 'relative' }}>
                <input
                  type={showPass ? 'text' : 'password'}
                  className="form-control"
                  value={form.password}
                  onChange={e => setForm({ ...form, password: e.target.value })}
                  placeholder="••••••••"
                  required
                  style={{ paddingRight: 44 }}
                />
                <button
                  type="button"
                  onClick={() => setShowPass(!showPass)}
                  style={{
                    position: 'absolute', right: 12, top: '50%', transform: 'translateY(-50%)',
                    background: 'none', border: 'none', cursor: 'pointer', color: 'var(--text-muted)'
                  }}
                >
                  {showPass ? <EyeOff size={16} /> : <Eye size={16} />}
                </button>
              </div>
            </div>

            <button
              type="submit"
              className="btn btn-primary btn-lg"
              style={{ width: '100%', justifyContent: 'center', marginTop: 8 }}
              disabled={loading}
            >
              {loading ? <><div className="spinner" style={{ width: 16, height: 16 }} /> Signing in...</> : 'Sign In'}
            </button>
          </form>
        </div>

        {/* Test credentials hint */}
        <div style={{
          marginTop: 20, padding: '16px 20px',
          background: 'rgba(212,168,67,0.06)', border: '1px solid rgba(212,168,67,0.15)',
          borderRadius: 'var(--radius-md)'
        }}>
          <div style={{ fontSize: 12, color: 'var(--gold-400)', fontWeight: 600, marginBottom: 6 }}>
            DEMO CREDENTIALS
          </div>
          <div style={{ fontFamily: 'JetBrains Mono', fontSize: 12, color: 'var(--text-secondary)', lineHeight: 1.8 }}>
            <div>Email: banker@jointbank.com</div>
            <div>Pass:  password123</div>
          </div>
        </div>
      </div>
    </div>
  )
}
