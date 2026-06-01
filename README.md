# 🏦 JointBank — Digital Joint Account Banking System

A complete, full-stack multi-signatory joint account system built for academic study with real-world banking architecture.

---

## 🗂️ Project Structure

```
joint-account-system/
├── backend/          ← Spring Boot REST API
├── frontend/         ← React Admin Dashboard (Banker)
└── mobile/           ← Flutter Mobile App (Signatories)
```

---

## 🧱 Tech Stack

| Layer    | Technology                              |
|----------|-----------------------------------------|
| Backend  | Java 17, Spring Boot 3.2, Spring Security, JWT |
| Database | PostgreSQL 15                           |
| Frontend | React 18, Vite, Axios, Recharts         |
| Mobile   | Flutter 3.x, Dart, Provider, HTTP       |

---

## 🔐 Business Rules

1. A joint account has N signatories; requires M approvals (M ≤ N)
2. Transactions are PENDING until M signatories approve
3. **The initiator CANNOT approve their own transaction**
4. **Any single REJECT immediately CANCELS the transaction**
5. Each signatory must verify a 6-digit OTP (expires in 5 min) before approving/rejecting
6. Cash withdrawals generate an 8-digit code (expires in 24h) — visible ONLY to the initiator
7. Bankers verify the 8-digit code and mark the physical withdrawal as WITHDRAWN

---

## ⚡ Quick Start

### Prerequisites

| Tool       | Version   | Install                              |
|------------|-----------|--------------------------------------|
| Java       | 17+       | https://adoptium.net                 |
| Maven      | 3.8+      | https://maven.apache.org             |
| PostgreSQL | 15+       | https://www.postgresql.org           |
| Node.js    | 18+       | https://nodejs.org                   |
| Flutter    | 3.10+     | https://flutter.dev                  |

---

## 🗄️ Step 1 — Database Setup

```sql
-- Connect to PostgreSQL and run:
CREATE DATABASE joint_account_db;
CREATE USER postgres WITH PASSWORD 'password';
GRANT ALL PRIVILEGES ON DATABASE joint_account_db TO postgres;
```

Or with psql:
```bash
psql -U postgres -c "CREATE DATABASE joint_account_db;"
```

---

## 🚀 Step 2 — Run the Backend

```bash
cd joint-account-system/backend

# (Optional) Edit DB credentials in:
# src/main/resources/application.properties

# Build and run
./mvnw spring-boot:run
# Windows:
mvnw.cmd spring-boot:run
```

Backend starts at: **http://localhost:8080**

On first startup, the `DataSeeder` automatically creates:

| Role      | Email                    | Password    |
|-----------|--------------------------|-------------|
| BANKER    | banker@jointbank.com     | password123 |
| SIGNATORY | kwame@jointbank.com      | password123 |
| SIGNATORY | abena@jointbank.com      | password123 |
| SIGNATORY | kofi@jointbank.com       | password123 |

**Test account:** `JNT000000001` — KTA Operating Fund — Balance: GHS 50,000 (requires 2 of 3 approvals)

---

## 🌐 Step 3 — Run the Web Dashboard (Banker)

```bash
cd joint-account-system/frontend

npm install
npm run dev
```

Dashboard at: **http://localhost:3000**

Login with: `banker@jointbank.com` / `password123`

### Dashboard Features:
- 📊 Transaction stats overview
- 📋 Filter transactions by status / type
- 🔍 View transaction details and approval trail
- ✅ Verify 8-digit withdrawal codes
- 🏦 Manage organizations and accounts
- 👥 View all signatories

---

## 📱 Step 4 — Run the Flutter Mobile App

```bash
cd joint-account-system/mobile

flutter pub get

# For Android emulator:
flutter run

# For iOS simulator:
flutter run -d iPhone

# For physical device — update kBaseUrl in lib/utils/theme.dart:
# const String kBaseUrl = 'http://YOUR_MACHINE_IP:8080/api';
```

### Mobile App Features:
- 🏠 Dashboard with account balances
- 💸 Create MoMo or Cash transactions
- 📋 View your transaction history
- 🔔 Pending approvals queue
- 🔒 OTP verification before approve/reject
- 💵 View withdrawal code (initiator only)
- 👤 Profile screen

---

## 🔗 API Reference

### Auth
```
POST /api/auth/login    — Login (returns JWT)
POST /api/auth/register — Register new user
```

### Accounts
```
GET  /api/accounts      — My accounts (signatory) or all (banker)
GET  /api/accounts/{id} — Single account
POST /api/accounts      — Create account [BANKER only]
```

### Transactions
```
GET  /api/transactions          — My txns or all (banker)
GET  /api/transactions?view=pending — Pending approvals for me
GET  /api/transactions/{id}     — Transaction detail
POST /api/transactions          — Create transaction [SIGNATORY]
POST /api/transactions/{id}/approve — Approve [SIGNATORY]
POST /api/transactions/{id}/reject  — Reject  [SIGNATORY]
GET  /api/transactions/stats    — Dashboard stats [BANKER]
```

### OTP
```
POST /api/otp/generate?transactionId={id} — Generate OTP for me
POST /api/otp/verify?transactionId={id}&otpCode={code} — Verify OTP
```

### Admin (Banker)
```
GET  /api/admin/organizations         — All organizations
POST /api/admin/organizations         — Create organization
GET  /api/admin/withdrawals/verify?code={code}   — Lookup withdrawal code
POST /api/admin/withdrawals/complete?code={code} — Mark as withdrawn
GET  /api/users/signatories           — All signatories
```

---

## 🧪 Full Test Walkthrough

### 1. Create a Transaction (Mobile App)
- Login as **kwame@jointbank.com**
- Tap "New Transaction" → Select KTA account
- Choose MoMo Transfer → Enter amount 500 → Enter MoMo number → Submit

### 2. Approve as Second Signatory (Mobile App)
- Login as **abena@jointbank.com**
- Tap "Approvals" tab → Open the pending transaction
- Tap "Send OTP to My Phone" (demo: OTP shown on screen)
- Enter the OTP → Tap "Approve"
- Transaction auto-executes (2 of 2 required approvals met) → Status: COMPLETED

### 3. Try a Cash Withdrawal
- Login as **kwame@jointbank.com** → Create Cash Withdrawal → Submit
- Login as **abena@jointbank.com** → Approve with OTP
- Back on kwame's account → View transaction → Copy the 8-digit withdrawal code
- Open banker dashboard → Go to "Verify Withdrawal" → Enter the code
- Banker sees details → Click "Mark as Withdrawn"

### 4. Test Rejection
- Create a transaction as kwame
- Login as **kofi@jointbank.com** → Approvals → Generate OTP → Enter OTP → Tap "Reject"
- Transaction immediately CANCELLED

---

## 📁 Backend File Structure

```
src/main/java/com/jointbank/
├── JointAccountApplication.java
├── config/
│   ├── SecurityConfig.java
│   └── DataSeeder.java
├── controller/
│   ├── AuthController.java
│   ├── AccountController.java
│   ├── TransactionController.java
│   ├── OTPController.java
│   ├── AdminController.java
│   └── UserController.java
├── service/
│   ├── AuthService.java
│   ├── AccountService.java
│   ├── TransactionService.java
│   ├── OTPService.java
│   └── AdminService.java
├── repository/
│   ├── UserRepository.java
│   ├── JointAccountRepository.java
│   ├── TransactionRepository.java
│   ├── TransactionApprovalRepository.java
│   └── TransactionOTPRepository.java
├── entity/
│   ├── User.java
│   ├── Organization.java
│   ├── JointAccount.java
│   ├── Transaction.java
│   ├── TransactionApproval.java
│   └── TransactionOTP.java
├── dto/           ← Request/Response DTOs
├── enums/         ← UserRole, TransactionType, TransactionStatus, ApprovalStatus
├── exception/     ← Custom exceptions + GlobalExceptionHandler
└── security/      ← JwtUtil, JwtAuthenticationFilter
```

---

## 🔒 Security Notes

- JWT tokens expire after 24 hours
- OTPs expire after **5 minutes**
- Withdrawal codes expire after **24 hours**
- Withdrawal code is **only returned** in the API if the requesting user is the initiator
- Banker endpoints require `ROLE_BANKER`
- Signatory endpoints require `ROLE_SIGNATORY`
- All actions validated server-side

---

## 🏭 Production Checklist

Before deploying to production:

1. **OTP SMS**: Replace the `log.info` OTP with a real SMS provider (Twilio, Africa's Talking, etc.)
2. **JWT Secret**: Use a strong 256-bit random secret in environment variables
3. **HTTPS**: Enable SSL/TLS on the backend
4. **Database**: Use environment variables for DB credentials
5. **CORS**: Restrict to your production frontend domain
6. **Password reset**: Implement email-based password reset flow
7. **Rate limiting**: Add rate limiting on login and OTP endpoints
8. **Audit log**: Add an audit trail entity for compliance

---

## 👨‍💻 Architecture Decisions

| Decision | Rationale |
|----------|-----------|
| JWT stateless auth | Scales easily; works for both web and mobile |
| OTP per signatory | Ensures only the intended person approves |
| Initiator cannot approve | Core banking control; prevents self-authorization |
| Reject = immediate cancel | Conservative policy; any dissent stops the transaction |
| Withdrawal code visibility | Server-side filtering; code never sent to non-initiators |
| Spring Security method-level auth | `@PreAuthorize` on controllers for fine-grained access |
