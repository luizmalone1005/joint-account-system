import { Link, useLocation } from 'react-router-dom'
import { useState } from 'react'
import { useAuth } from '../context/AuthContext'
import {
  LayoutDashboard, CreditCard, ArrowLeftRight,
  ShieldCheck, LogOut, Building2, Users, CheckSquare, X,
  CheckCircle2, AlertCircle, Info, UserCircle, Settings, ChevronDown
} from 'lucide-react'

// ============================================================
//  SIDEBAR
// ============================================================
export function Sidebar() {
  const { user, logout } = useAuth()
  const location = useLocation()
  const [profileOpen, setProfileOpen] = useState(false)

  const navItems = [
    { to: '/',             icon: LayoutDashboard, label: 'Dashboard' },
    { to: '/transactions', icon: ArrowLeftRight,  label: 'Transactions' },
    { to: '/accounts',     icon: CreditCard,      label: 'Accounts' },
    { to: '/withdrawals',  icon: ShieldCheck,     label: 'Verify Withdrawal' },
    { to: '/organizations',icon: Building2,       label: 'Organizations' },
    { to: '/users',        icon: Users,           label: 'Users' },
  ]

  const isActive = (path) => location.pathname === path

  return (
    <aside className="sidebar">
      {/* Logo */}
      <div style={{ padding: '28px 24px 20px', borderBottom: '1px solid var(--border)' }}>
        <div style={{ display: 'flex', alignItems: 'center', gap: 10 }}>
          <div style={{
            width: 36, height: 36, borderRadius: 10,
            background: 'var(--gold-500)',
            display: 'flex', alignItems: 'center', justifyContent: 'center'
          }}>
            <span style={{ color: 'var(--navy-950)', fontWeight: 800, fontSize: 16 }}>J</span>
          </div>
          <div>
            <div style={{ fontWeight: 700, fontSize: 15, color: 'var(--text-primary)' }}>JointBank</div>
            <div style={{ fontSize: 11, color: 'var(--text-muted)', textTransform: 'uppercase', letterSpacing: '0.08em' }}>Admin Panel</div>
          </div>
        </div>
      </div>

      {/* User info */}
      <div style={{ padding: '16px 16px', borderBottom: '1px solid var(--border)', position: 'relative' }}>
        <button
          type="button"
          onClick={() => setProfileOpen(open => !open)}
          className="profile-trigger"
          aria-expanded={profileOpen}
        >
          <div style={{
            width: 34, height: 34, borderRadius: '50%',
            background: 'var(--gold-500)', color: 'var(--navy-950)',
            display: 'flex', alignItems: 'center', justifyContent: 'center',
            fontWeight: 800
          }}>
            {user?.fullName?.charAt(0) || 'U'}
          </div>
          <div style={{ flex: 1, minWidth: 0, textAlign: 'left' }}>
            <div style={{ fontSize: 13, fontWeight: 700, color: 'var(--text-primary)', overflow: 'hidden', textOverflow: 'ellipsis', whiteSpace: 'nowrap' }}>
              {user?.fullName}
            </div>
            <div style={{ fontSize: 11, color: 'var(--gold-400)', textTransform: 'uppercase', letterSpacing: '0.08em' }}>
              {user?.role}
            </div>
          </div>
          <ChevronDown size={15} color="var(--text-muted)" />
        </button>

        {profileOpen && (
          <div className="profile-menu">
            <Link to="/profile" onClick={() => setProfileOpen(false)}>
              <UserCircle size={16} /> Profile
            </Link>
            <Link to="/settings" onClick={() => setProfileOpen(false)}>
              <Settings size={16} /> Settings
            </Link>
            <button type="button" onClick={logout}>
              <LogOut size={16} /> Logout
            </button>
          </div>
        )}
      </div>

      {/* Nav */}
      <nav style={{ padding: '12px 12px', flex: 1 }}>
        {navItems.map(({ to, icon: Icon, label }) => (
          <Link
            key={to}
            to={to}
            style={{
              display: 'flex', alignItems: 'center', gap: 12,
              padding: '11px 14px', borderRadius: 'var(--radius-sm)',
              marginBottom: 2, textDecoration: 'none',
              fontSize: 14, fontWeight: 500,
              color: isActive(to) ? 'var(--gold-400)' : 'var(--text-secondary)',
              background: isActive(to) ? 'rgba(212,168,67,0.1)' : 'transparent',
              transition: 'var(--transition)'
            }}
          >
            <Icon size={18} />
            {label}
          </Link>
        ))}
      </nav>

      {/* Logout */}
      <div style={{ padding: '16px 12px', borderTop: '1px solid var(--border)' }}>
        <button
          onClick={logout}
          className="btn btn-ghost"
          style={{ width: '100%', justifyContent: 'flex-start' }}
        >
          <LogOut size={16} />
          Sign Out
        </button>
      </div>
    </aside>
  )
}

// ============================================================
//  TOAST CONTAINER
// ============================================================
const icons = {
  success: <CheckCircle2 size={18} color="var(--green-500)" />,
  error:   <AlertCircle size={18} color="var(--red-500)" />,
  info:    <Info size={18} color="var(--blue-500)" />,
}

export function ToastContainer({ toasts }) {
  if (!toasts.length) return null
  return (
    <div className="toast-container">
      {toasts.map(t => (
        <div key={t.id} className={`toast ${t.type}`}>
          {icons[t.type]}
          <span style={{ fontSize: 14, color: 'var(--text-primary)' }}>{t.message}</span>
        </div>
      ))}
    </div>
  )
}

// ============================================================
//  STATUS BADGE
// ============================================================
const statusMap = {
  PENDING:   'badge-pending',
  APPROVED:  'badge-approved',
  COMPLETED: 'badge-completed',
  CANCELLED: 'badge-cancelled',
  WITHDRAWN: 'badge-withdrawn',
}

export function StatusBadge({ status }) {
  return (
    <span className={`badge ${statusMap[status] || 'badge-pending'}`}>
      {status}
    </span>
  )
}

// ============================================================
//  TYPE BADGE
// ============================================================
export function TypeBadge({ type }) {
  const styles = type === 'MOMO_TRANSFER'
    ? { bg: '#e0f2fe', color: '#0369a1' }
    : { bg: '#f3e8ff', color: '#7e22ce' }
  return (
    <span className="badge" style={{ background: styles.bg, color: styles.color }}>
      {type === 'MOMO_TRANSFER' ? '📱 MoMo' : '💵 Cash'}
    </span>
  )
}

// ============================================================
//  SPINNER
// ============================================================
export function Spinner({ size = 'sm' }) {
  return <div className={`spinner${size === 'lg' ? ' spinner-lg' : ''}`} />
}

// ============================================================
//  PAGE LOADER
// ============================================================
export function PageLoader() {
  return (
    <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'center', height: '60vh' }}>
      <div style={{ textAlign: 'center' }}>
        <Spinner size="lg" />
        <div style={{ color: 'var(--text-muted)', marginTop: 16, fontSize: 14 }}>Loading...</div>
      </div>
    </div>
  )
}

// ============================================================
//  MODAL
// ============================================================
export function Modal({ open, onClose, title, children, maxWidth = 480 }) {
  if (!open) return null
  return (
    <div className="modal-overlay" onClick={e => e.target === e.currentTarget && onClose()}>
      <div className="modal" style={{ maxWidth }}>
        <div className="modal-header">
          <h3 className="modal-title">{title}</h3>
          <button className="btn btn-ghost btn-sm" onClick={onClose}>
            <X size={18} />
          </button>
        </div>
        {children}
      </div>
    </div>
  )
}

// ============================================================
//  AMOUNT FORMATTER
// ============================================================
export function formatAmount(amount) {
  return new Intl.NumberFormat('en-GH', {
    style: 'currency', currency: 'GHS', minimumFractionDigits: 2
  }).format(amount)
}

export function formatDate(dateStr) {
  if (!dateStr) return '—'
  return new Date(dateStr).toLocaleString('en-GH', {
    day: '2-digit', month: 'short', year: 'numeric',
    hour: '2-digit', minute: '2-digit'
  })
}

// ============================================================
//  EMPTY STATE
// ============================================================
export function EmptyState({ icon, title, message }) {
  return (
    <div className="empty-state">
      {icon && <div style={{ fontSize: 48, marginBottom: 16 }}>{icon}</div>}
      <h3>{title}</h3>
      <p>{message}</p>
    </div>
  )
}

export function ErrorMessage({ message }) {
  if (!message) return null
  return (
    <div className="message message-error">
      <AlertCircle size={16} />
      {message}
    </div>
  )
}

export function SuccessMessage({ message }) {
  if (!message) return null
  return (
    <div className="message message-success">
      <CheckCircle2 size={16} />
      {message}
    </div>
  )
}
