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
  });
}
