import axios from 'axios'

const BASE_URL = '/api'

// Create axios instance
const api = axios.create({
  baseURL: BASE_URL,
  headers: { 'Content-Type': 'application/json' }
})

// Attach JWT to every request
api.interceptors.request.use(config => {
  const token = localStorage.getItem('jb_token')
  if (token) config.headers.Authorization = `Bearer ${token}`
  return config
})

// Handle 401 globally — redirect to login
api.interceptors.response.use(
  res => res,
  err => {
    if (err.response?.status === 401) {
      localStorage.clear()
      window.location.href = '/login'
    }
    return Promise.reject(err)
  }
)

// ============================================================
//  AUTH
// ============================================================
export const authAPI = {
  login: (data) => api.post('/auth/login', data),
  register: (data) => api.post('/auth/register', data),
}

// ============================================================
//  ACCOUNTS
// ============================================================
export const accountAPI = {
  getAll: () => api.get('/accounts'),
  getById: (id) => api.get(`/accounts/${id}`),
  create: (data) => api.post('/accounts', data),
  update: (id, data) => api.put(`/accounts/${id}`, data),
  updateStatus: (id, status) => api.patch(`/accounts/${id}/status?status=${status}`),
}

// ============================================================
//  TRANSACTIONS
// ============================================================
export const transactionAPI = {
  getAll: (view = 'mine') => api.get(`/transactions?view=${view}`),
  getById: (id) => api.get(`/transactions/${id}`),
  create: (data) => api.post('/transactions', data),
  approve: (id, data) => api.post(`/transactions/${id}/approve`, data),
  reject: (id, data) => api.post(`/transactions/${id}/reject`, data),
  getStats: () => api.get('/transactions/stats'),
}

// ============================================================
//  OTP
// ============================================================
export const otpAPI = {
  generate: (transactionId) => api.post(`/otp/generate?transactionId=${transactionId}`),
  verify: (transactionId, otpCode) => api.post(`/otp/verify?transactionId=${transactionId}&otpCode=${otpCode}`),
}

// ============================================================
//  ADMIN
// ============================================================
export const adminAPI = {
  getOrganizations: () => api.get('/admin/organizations'),
  getOrganization: (id) => api.get(`/admin/organizations/${id}`),
  createOrganization: (data) => api.post('/admin/organizations', data),
  updateOrganization: (id, data) => api.put(`/admin/organizations/${id}`, data),
  getSignatories: () => api.get('/users/signatories'),
  verifyWithdrawalCode: (code) => api.get(`/admin/withdrawals/verify?code=${code}`),
  completeWithdrawal: (code) => api.post(`/admin/withdrawals/complete?code=${code}`),
}

// ============================================================
//  USERS
// ============================================================
export const userAPI = {
  getMe: () => api.get('/users/me'),
  getAll: () => api.get('/users'),
  getById: (id) => api.get(`/users/${id}`),
  update: (id, data) => api.put(`/users/${id}`, data),
  updateEnabled: (id, enabled) => api.patch(`/users/${id}/enabled?enabled=${enabled}`),
}

export default api
