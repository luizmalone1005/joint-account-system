import { useEffect, useState } from 'react'
import { useAuth } from '../context/AuthContext'
import { userAPI } from '../services/api'
import { formatDate, PageLoader, ErrorMessage } from '../components'
import { UserCircle } from 'lucide-react'

export default function ProfilePage() {
  const { user } = useAuth()
  const [profile, setProfile] = useState(null)
  const [loading, setLoading] = useState(true)
  const [error, setError] = useState('')

  useEffect(() => {
    userAPI.getMe()
      .then(res => setProfile(res.data))
      .catch(err => setError(err.response?.data?.message || 'Could not load profile.'))
      .finally(() => setLoading(false))
  }, [])

  if (loading) return <PageLoader />

  const data = profile || user

  return (
    <div className="page-container" style={{ maxWidth: 760 }}>
      <div className="page-header">
        <h1>Profile</h1>
        <p>Your banker account details</p>
      </div>

      <ErrorMessage message={error} />

      <div className="card">
        <div style={{ display: 'flex', alignItems: 'center', gap: 18, marginBottom: 28 }}>
          <div style={{
            width: 56, height: 56, borderRadius: '50%', background: 'var(--gold-500)',
            color: 'var(--navy-950)', display: 'flex', alignItems: 'center',
            justifyContent: 'center', fontWeight: 800, fontSize: 22
          }}>
            {data?.fullName?.charAt(0) || <UserCircle size={24} />}
          </div>
          <div>
            <h2 style={{ fontSize: 20, fontWeight: 700 }}>{data?.fullName}</h2>
            <div style={{ color: 'var(--text-muted)', fontSize: 13 }}>{data?.role}</div>
          </div>
        </div>

        <InfoRow label="Full Name" value={data?.fullName} />
        <InfoRow label="Email" value={data?.email} />
        <InfoRow label="Phone Number" value={data?.phoneNumber || 'Not provided'} />
        <InfoRow label="Role" value={data?.role} />
        <InfoRow label="Account Created" value={formatDate(data?.createdAt)} />
      </div>
    </div>
  )
}

export function SettingsPage() {
  return (
    <div className="page-container" style={{ maxWidth: 760 }}>
      <div className="page-header">
        <h1>Settings</h1>
        <p>Account and dashboard preferences</p>
      </div>
      <div className="card">
        <InfoRow label="Session" value="JWT authentication is active for this browser." />
        <InfoRow label="Dashboard" value="Admin routes are available for banker users." />
      </div>
    </div>
  )
}

function InfoRow({ label, value }) {
  return (
    <div style={{ display: 'grid', gridTemplateColumns: '180px 1fr', gap: 16, padding: '14px 0', borderBottom: '1px solid var(--border)' }}>
      <div style={{ fontSize: 12, color: 'var(--text-muted)', textTransform: 'uppercase', letterSpacing: '0.08em' }}>{label}</div>
      <div style={{ color: 'var(--text-primary)', fontWeight: 500 }}>{value || '—'}</div>
    </div>
  )
}
