class EventModel {
  const EventModel({
    this.id,
    required this.title,
    this.description,
    required this.category,
    required this.venue,
    required this.eventDate,
    this.posterPath,
    required this.capacity,
    required this.organizerId,
    this.organizerName,
    this.registeredCount = 0,
  });

  final int? id;
  final String title;
  final String? description;
  final String category;
  final String venue;
  final String eventDate;
  final String? posterPath;
  final int capacity;
  final int organizerId;
  final String? organizerName;
  final int registeredCount;

  factory EventModel.fromMap(Map<String, Object?> map) => EventModel(
    id: map['id'] as int?,
    title: map['title'] as String,
    description: map['description'] as String?,
    category: map['category'] as String,
    venue: map['venue'] as String,
    eventDate: map['event_date'] as String,
    posterPath: map['poster_path'] as String?,
    capacity: map['capacity'] as int,
    organizerId: map['organizer_id'] as int,
    organizerName: map['organizer_name'] as String?,
    registeredCount: map['registered_count'] as int? ?? 0,
  );

  Map<String, Object?> toMap() => {
    'id': id,
    'title': title,
    'description': description,
    'category': category,
    'venue': venue,
    'event_date': eventDate,
    'poster_path': posterPath,
    'capacity': capacity,
    'organizer_id': organizerId,
  };

  EventModel copyWith({int? id}) => EventModel(
    id: id ?? this.id,
    title: title,
    description: description,
    category: category,
    venue: venue,
    eventDate: eventDate,
    posterPath: posterPath,
    capacity: capacity,
    organizerId: organizerId,
    organizerName: organizerName,
    registeredCount: registeredCount,
  );
}
