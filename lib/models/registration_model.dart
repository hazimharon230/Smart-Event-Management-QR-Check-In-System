class RegistrationModel {
  const RegistrationModel({
    this.id,
    required this.eventId,
    required this.userId,
    required this.qrToken,
    this.status = 'registered',
    required this.registeredAt,
    this.checkedInAt,
  });

  final int? id;
  final int eventId;
  final int userId;
  final String qrToken;
  final String status;
  final String registeredAt;
  final String? checkedInAt;

  factory RegistrationModel.fromMap(Map<String, Object?> map) =>
      RegistrationModel(
        id: map['id'] as int?,
        eventId: map['event_id'] as int,
        userId: map['user_id'] as int,
        qrToken: map['qr_token'] as String,
        status: map['status'] as String? ?? 'registered',
        registeredAt: map['registered_at'] as String,
        checkedInAt: map['checked_in_at'] as String?,
      );

  Map<String, Object?> toMap() => {
    'id': id,
    'event_id': eventId,
    'user_id': userId,
    'qr_token': qrToken,
    'status': status,
    'registered_at': registeredAt,
    'checked_in_at': checkedInAt,
  };
}
