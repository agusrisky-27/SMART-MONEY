class DebtModel {
  final int? id;
  final int contactId;
  final String type; // 'payable' (utang kita), 'receivable' (piutang kita)
  final double amount;
  final DateTime? dueDate;
  final bool isPaid;
  final String? note;
  final DateTime createdAt;

  // Joined contact details
  final String? contactName;
  final String? contactPhone;
  final String? contactPhoto;

  DebtModel({
    this.id,
    required this.contactId,
    required this.type,
    required this.amount,
    this.dueDate,
    this.isPaid = false,
    this.note,
    required this.createdAt,
    this.contactName,
    this.contactPhone,
    this.contactPhoto,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'contact_id': contactId,
      'type': type,
      'amount': amount,
      'due_date': dueDate?.toIso8601String(),
      'is_paid': isPaid ? 1 : 0,
      'note': note,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory DebtModel.fromMap(Map<String, dynamic> map) {
    return DebtModel(
      id: map['id'],
      contactId: map['contact_id'],
      type: map['type'],
      amount: (map['amount'] as num).toDouble(),
      dueDate: map['due_date'] != null ? DateTime.parse(map['due_date']) : null,
      isPaid: (map['is_paid'] ?? 0) == 1,
      note: map['note'],
      createdAt: map['created_at'] != null ? DateTime.parse(map['created_at']) : DateTime.now(),
      contactName: map['contact_name'],
      contactPhone: map['contact_phone'],
      contactPhoto: map['contact_photo'],
    );
  }

  DebtModel copyWith({
    int? id,
    int? contactId,
    String? type,
    double? amount,
    DateTime? dueDate,
    bool? isPaid,
    String? note,
    DateTime? createdAt,
    String? contactName,
    String? contactPhone,
    String? contactPhoto,
  }) {
    return DebtModel(
      id: id ?? this.id,
      contactId: contactId ?? this.contactId,
      type: type ?? this.type,
      amount: amount ?? this.amount,
      dueDate: dueDate ?? this.dueDate,
      isPaid: isPaid ?? this.isPaid,
      note: note ?? this.note,
      createdAt: createdAt ?? this.createdAt,
      contactName: contactName ?? this.contactName,
      contactPhone: contactPhone ?? this.contactPhone,
      contactPhoto: contactPhoto ?? this.contactPhoto,
    );
  }
}
