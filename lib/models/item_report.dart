class ItemReport {
  final String id;
  final String ownerId;
  final String ownerName;
  final String title;
  final String description;
  final String category;
  final String location;
  final String type;
  final String contact;
  final DateTime date;
  final String? imageUrl;
  final String? imagePath;

  const ItemReport({
    required this.id,
    required this.ownerId,
    required this.ownerName,
    required this.title,
    required this.description,
    required this.category,
    required this.location,
    required this.type,
    required this.contact,
    required this.date,
    this.imageUrl,
    this.imagePath,
  });

  Map<String, dynamic> toMap() => {
        'owner_id': ownerId,
        'owner_name': ownerName,
        'title': title,
        'description': description,
        'category': category,
        'location': location,
        'type': type,
        'contact': contact,
        'date': date.toIso8601String(),
        'image_path': imagePath,
      };

  factory ItemReport.fromMap(
    Map<String, dynamic> data, {
    String? imageUrl,
  }) =>
      ItemReport(
        id: data['id'] as String,
        ownerId: data['owner_id'] as String,
        ownerName: data['owner_name'] as String,
        title: data['title'] as String,
        description: data['description'] as String,
        category: data['category'] as String,
        location: data['location'] as String,
        type: data['type'] as String,
        contact: data['contact'] as String,
        date: DateTime.parse(data['date'] as String),
        imageUrl: imageUrl,
        imagePath: data['image_path'] as String?,
      );
}
