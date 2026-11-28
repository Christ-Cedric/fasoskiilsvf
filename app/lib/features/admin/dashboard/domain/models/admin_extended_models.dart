import 'package:equatable/equatable.dart';

class AdminUser extends Equatable {
  final String id;
  final String fullName;
  final String email;
  final String? phone;
  final String role; // client | artisan | admin
  final String? adminRole; // SUPER_ADMIN | ADMIN | MODERATOR | SUPPORT
  final List<String> permissions;
  final bool isVerified;
  final bool isSuspended;
  final String? suspendedReason;
  final DateTime? createdAt;
  final DateTime? lastLoginAt;

  const AdminUser({
    required this.id,
    required this.fullName,
    required this.email,
    this.phone,
    required this.role,
    this.adminRole,
    this.permissions = const [],
    this.isVerified = false,
    this.isSuspended = false,
    this.suspendedReason,
    this.createdAt,
    this.lastLoginAt,
  });

  factory AdminUser.fromJson(Map<String, dynamic> json) {
    return AdminUser(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      fullName: json['fullName'] ?? 'Sans nom',
      email: json['email'] ?? '',
      phone: json['phone'],
      role: json['role'] ?? 'client',
      adminRole: json['adminRole'],
      permissions: (json['permissions'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      isVerified: json['isVerified'] ?? false,
      isSuspended: json['isSuspended'] ?? false,
      suspendedReason: json['suspendedReason'],
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString())
          : null,
      lastLoginAt: json['lastLoginAt'] != null
          ? DateTime.tryParse(json['lastLoginAt'].toString())
          : null,
    );
  }

  @override
  List<Object?> get props =>
      [id, email, role, adminRole, isSuspended, isVerified];
}

class AdminClaim extends Equatable {
  final String id;
  final String claimNumber;
  final String subject;
  final String description;
  final String category;
  final String status; // OPEN | IN_PROGRESS | RESOLVED | REJECTED
  final String priority; // LOW | MEDIUM | HIGH | URGENT
  final String? requesterName;
  final String? requesterEmail;
  final String? targetUserName;
  final String? assignedAdminName;
  final String? decision;
  final String? sanctionApplied;
  final List<AdminClaimNote> internalNotes;
  final DateTime? createdAt;

  const AdminClaim({
    required this.id,
    required this.claimNumber,
    required this.subject,
    required this.description,
    required this.category,
    required this.status,
    required this.priority,
    this.requesterName,
    this.requesterEmail,
    this.targetUserName,
    this.assignedAdminName,
    this.decision,
    this.sanctionApplied,
    this.internalNotes = const [],
    this.createdAt,
  });

  factory AdminClaim.fromJson(Map<String, dynamic> json) {
    final reqObj = json['requesterId'];
    final reqName = reqObj is Map ? reqObj['fullName']?.toString() : null;
    final reqEmail = reqObj is Map ? reqObj['email']?.toString() : null;

    final targetObj = json['targetUserId'];
    final targetName =
        targetObj is Map ? targetObj['fullName']?.toString() : null;

    final notes = (json['internalNotes'] as List<dynamic>?)
            ?.map((e) => AdminClaimNote.fromJson(e as Map<String, dynamic>))
            .toList() ??
        const [];

    return AdminClaim(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      claimNumber: json['claimNumber'] ?? 'CLM-000',
      subject: json['subject'] ?? 'Sans objet',
      description: json['description'] ?? '',
      category: json['category'] ?? 'OTHER',
      status: json['status'] ?? 'OPEN',
      priority: json['priority'] ?? 'MEDIUM',
      requesterName: reqName,
      requesterEmail: reqEmail,
      targetUserName: targetName,
      assignedAdminName: json['assignedAdminName'],
      decision: json['decision'],
      sanctionApplied: json['sanctionApplied'],
      internalNotes: notes,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString())
          : null,
    );
  }

  @override
  List<Object?> get props => [id, claimNumber, status, priority, decision];
}

class AdminClaimNote extends Equatable {
  final String id;
  final String authorName;
  final String content;
  final DateTime? createdAt;

  const AdminClaimNote({
    required this.id,
    required this.authorName,
    required this.content,
    this.createdAt,
  });

  factory AdminClaimNote.fromJson(Map<String, dynamic> json) {
    return AdminClaimNote(
      id: (json['_id'] ?? '').toString(),
      authorName: json['authorName'] ?? 'Admin',
      content: json['content'] ?? '',
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString())
          : null,
    );
  }

  @override
  List<Object?> get props => [id, authorName, content, createdAt];
}

class AdminRequestItem extends Equatable {
  final String id;
  final String title;
  final String description;
  final String city;
  final String status;
  final String? clientName;
  final String? clientEmail;
  final String? categoryName;
  final DateTime? createdAt;

  const AdminRequestItem({
    required this.id,
    required this.title,
    required this.description,
    required this.city,
    required this.status,
    this.clientName,
    this.clientEmail,
    this.categoryName,
    this.createdAt,
  });

  factory AdminRequestItem.fromJson(Map<String, dynamic> json) {
    final clientObj = json['clientId'];
    final cName = clientObj is Map ? clientObj['fullName']?.toString() : null;
    final cEmail = clientObj is Map ? clientObj['email']?.toString() : null;

    final catObj = json['categoryId'];
    final catName = catObj is Map ? catObj['name']?.toString() : null;

    return AdminRequestItem(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      title: json['title'] ?? 'Demande sans titre',
      description: json['description'] ?? '',
      city: json['city'] ?? 'Ouagadougou',
      status: json['status'] ?? 'pending',
      clientName: cName,
      clientEmail: cEmail,
      categoryName: catName,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString())
          : null,
    );
  }

  @override
  List<Object?> get props => [id, title, status, city];
}

class AdminAuditLogItem extends Equatable {
  final String id;
  final String actorName;
  final String actorRole;
  final String action;
  final String module;
  final String description;
  final String? ip;
  final String status;
  final DateTime? createdAt;

  const AdminAuditLogItem({
    required this.id,
    required this.actorName,
    required this.actorRole,
    required this.action,
    required this.module,
    required this.description,
    this.ip,
    required this.status,
    this.createdAt,
  });

  factory AdminAuditLogItem.fromJson(Map<String, dynamic> json) {
    return AdminAuditLogItem(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      actorName: json['actorName'] ?? 'Inconnu',
      actorRole: json['actorRole'] ?? 'admin',
      action: json['action'] ?? '',
      module: json['module'] ?? '',
      description: json['description'] ?? '',
      ip: json['ip'],
      status: json['status'] ?? 'SUCCESS',
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString())
          : null,
    );
  }

  @override
  List<Object?> get props => [id, actorName, action, module, status, createdAt];
}
