class ParticipantDetail {
  const ParticipantDetail({
    required this.name,
    required this.email,
    required this.status,
    required this.registeredAt,
    this.checkedInAt,
  });

  final String name;
  final String email;
  final String status;
  final String registeredAt;
  final String? checkedInAt;

  factory ParticipantDetail.fromMap(Map<String, Object?> map) =>
      ParticipantDetail(
        name: map['name'] as String,
        email: map['email'] as String,
        status: map['status'] as String,
        registeredAt: map['registered_at'] as String,
        checkedInAt: map['checked_in_at'] as String?,
      );
}
