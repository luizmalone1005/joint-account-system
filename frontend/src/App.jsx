import { BrowserRouter, Routes, Route, Navigate } from 'react-router-dom'
import { AuthProvider, useAuth } from './context/AuthContext'
import { useToast } from './hooks/useToast'
import { ToastContainer, Sidebar } from './components'

import LoginPage            from './pages/LoginPage'
import DashboardPage        from './pages/DashboardPage'
import TransactionsPage     from './pages/TransactionsPage'
import TransactionDetailPage from './pages/TransactionDetailPage'
import AccountsPage         from './pages/AccountsPage'
import WithdrawalVerifyPage from './pages/WithdrawalVerifyPage'
import { OrganizationsPage, UsersPage } from './pages/AdminPages'

// Protected route wrapper
function ProtectedRoute({ children }) {
  const { user, loading } = useAuth()
  if (loading) return null
  if (!user) return <Navigate to="/login" replace />
  if (user.role !== 'BANKER') return <Navigate to="/login" replace />
  return children
}

// Main layout with sidebar
function Layout({ children }) {
  const { toasts } = useToast()
  return (
    <div className="layout">
      <Sidebar />
      <main className="main-content">
        {children}
      </main>
      <ToastContainer toasts={toasts} />
    </div>
  )
}

function AppRoutes() {
  const { user, loading } = useAuth()
  if (loading) return null

  return (
    <Routes>
      <Route path="/login" element={user ? <Navigate to="/" replace /> : <LoginPage />} />

      <Route path="/" element={
        <ProtectedRoute>
          <Layout><DashboardPage /></Layout>
        </ProtectedRoute>
      } />
      <Route path="/transactions" element={
        <ProtectedRoute>
          <Layout><TransactionsPage /></Layout>
        </ProtectedRoute>
      } />
      <Route path="/transactions/:id" element={
        <ProtectedRoute>
          <Layout><TransactionDetailPage /></Layout>
        </ProtectedRoute>
      } />
      <Route path="/accounts" element={
        <ProtectedRoute>
          <Layout><AccountsPage /></Layout>
        </ProtectedRoute>
      } />
      <Route path="/withdrawals" element={
        <ProtectedRoute>
          <Layout><WithdrawalVerifyPage /></Layout>
        </ProtectedRoute>
      } />
      <Route path="/organizations" element={
        <ProtectedRoute>
          <Layout><OrganizationsPage /></Layout>
        </ProtectedRoute>
      } />
      <Route path="/users" element={
        <ProtectedRoute>
          <Layout><UsersPage /></Layout>
        </ProtectedRoute>
      } />

      <Route path="*" element={<Navigate to="/" replace />} />
    </Routes>
  )
}

export default function App() {
  return (
    <BrowserRouter>
      <AuthProvider>
        <AppRoutes />
      </AuthProvider>
    </BrowserRouter>
  )
}
