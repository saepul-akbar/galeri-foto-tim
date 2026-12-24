class Photo {

  final int id;
  final String title;
  final String? description;
  final String imageUrl;
  final String imagePath;
  final DateTime createdAt;
  int id;
  String title;
  String? description;
  String imageUrl;  // tampil
  String imagePath; // hapus
  DateTime createdAt;

  Photo({
    required this.id,
    required this.title,
    this.description,
    required this.imageUrl,
    required this.imagePath,
    required this.createdAt,
  });
}