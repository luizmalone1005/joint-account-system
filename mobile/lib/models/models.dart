// ============================================================
//  DATA MODELS
// ============================================================

class User {
  final String id;
  final String email;
  final String fullName;
  final String role;
  final String? phoneNumber;

  User({required this.id, required this.email, required this.fullName, required this.role, this.phoneNumber});

  factory User.fromJson(Map<String, dynamic> j) => User(
    id: j['userId'] ?? j['id'] ?? '',
    email: j['email'] ?? '',
    fullName: j['fullName'] ?? '',
    role: j['role'] ?? '',
    phoneNumber: j['phoneNumber'],
  );
}

class Account {
  final String id;
  final String accountNumber;
  final String accountName;
  final double balance;
  final int requiredApprovals;
  final int totalSignatories;
  final String organizationName;
  final List<Signatory> signatories;

  Account({
    required this.id, required this.accountNumber, required this.accountName,
    required this.balance, required this.requiredApprovals, required this.totalSignatories,
    required this.organizationName, required this.signatories,
  });

  factory Account.fromJson(Map<String, dynamic> j) => Account(
    id: j['id'] ?? '',
    accountNumber: j['accountNumber'] ?? '',
    accountName: j['accountName'] ?? '',
    balance: (j['balance'] ?? 0).toDouble(),
    requiredApprovals: j['requiredApprovals'] ?? 1,
    totalSignatories: j['totalSignatories'] ?? 0,
    organizationName: j['organizationName'] ?? '',
    signatories: (j['signatories'] as List? ?? []).map((s) => Signatory.fromJson(s)).toList(),
  );
}

class Signatory {
  final String id;
  final String fullName;
  final String email;
  final String? phoneNumber;

  Signatory({required this.id, required this.fullName, required this.email, this.phoneNumber});

  factory Signatory.fromJson(Map<String, dynamic> j) => Signatory(
    id: j['id'] ?? '',
    fullName: j['fullName'] ?? '',
    email: j['email'] ?? '',
    phoneNumber: j['phoneNumber'],
  );
}

class Transaction {
  final String id;
  final String type;
  final String status;
  final double amount;
  final String? description;
  final String? momoNumber;
  final String? momoRecipientName;
  final String? momoNetwork;
  final String? withdrawalCode;
  final String? withdrawalCodeExpiresAt;
  final String accountId;
  final String accountNumber;
  final String accountName;
  final String initiatorName;
  final String initiatorId;
  final int requiredApprovals;
  final int approvedCount;
  final List<Approval> approvals;
  final String createdAt;
  final String? executedAt;
  final bool canApprove;
  final bool hasApproved;

  Transaction({
    required this.id, required this.type, required this.status, required this.amount,
    this.description, this.momoNumber, this.momoRecipientName, this.momoNetwork,
    this.withdrawalCode, this.withdrawalCodeExpiresAt,
    required this.accountId, required this.accountNumber, required this.accountName,
    required this.initiatorName, required this.initiatorId,
    required this.requiredApprovals, required this.approvedCount,
    required this.approvals, required this.createdAt, this.executedAt,
    this.canApprove = false, this.hasApproved = false,
  });

  factory Transaction.fromJson(Map<String, dynamic> j) => Transaction(
    id: j['id'] ?? '',
    type: j['type'] ?? '',
    status: j['status'] ?? '',
    amount: (j['amount'] ?? 0).toDouble(),
    description: j['description'],
    momoNumber: j['momoNumber'],
    momoRecipientName: j['momoRecipientName'],
    momoNetwork: j['momoNetwork'],
    withdrawalCode: j['withdrawalCode'],
    withdrawalCodeExpiresAt: j['withdrawalCodeExpiresAt'],
    accountId: j['accountId'] ?? '',
    accountNumber: j['accountNumber'] ?? '',
    accountName: j['accountName'] ?? '',
    initiatorName: j['initiatorName'] ?? '',
    initiatorId: j['initiatorId'] ?? '',
    requiredApprovals: j['requiredApprovals'] ?? 1,
    approvedCount: j['approvedCount'] ?? 0,
    approvals: (j['approvals'] as List? ?? []).map((a) => Approval.fromJson(a)).toList(),
    createdAt: j['createdAt'] ?? '',
    executedAt: j['executedAt'],
    canApprove: j['canApprove'] ?? false,
    hasApproved: j['hasApproved'] ?? false,
  );

  bool get isPending => status == 'PENDING';
  bool get isCompleted => status == 'COMPLETED';
  bool get isCancelled => status == 'CANCELLED';
  bool get isMomo => type == 'MOMO_TRANSFER';
  bool get isCash => type == 'CASH_WITHDRAWAL';
}

class Approval {
  final String id;
  final String signatoryId;
  final String signatoryName;
  final String status;
  final String? rejectionReason;
  final String? decidedAt;

  Approval({
    required this.id, required this.signatoryId, required this.signatoryName,
    required this.status, this.rejectionReason, this.decidedAt,
  });

  factory Approval.fromJson(Map<String, dynamic> j) => Approval(
    id: j['id'] ?? '',
    signatoryId: j['signatoryId'] ?? '',
    signatoryName: j['signatoryName'] ?? '',
    status: j['status'] ?? 'PENDING',
    rejectionReason: j['rejectionReason'],
    decidedAt: j['decidedAt'],
  );
}

class OtpResponse {
  final String transactionId;
  final String message;
  final String expiresAt;
  final String otpCode; // Dev/demo only

  OtpResponse({required this.transactionId, required this.message, required this.expiresAt, required this.otpCode});

  factory OtpResponse.fromJson(Map<String, dynamic> j) => OtpResponse(
    transactionId: j['transactionId'] ?? '',
    message: j['message'] ?? '',
    expiresAt: j['expiresAt'] ?? '',
    otpCode: j['otpCode'] ?? '',
  );
}
