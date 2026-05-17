class MenuModel {
  final int id;
  final String category;
  final String subCategory;
  final String name;
  final String? description;
  final int price;
  final String? image;
  final bool available;

  MenuModel({
    required this.id,
    required this.category,
    required this.subCategory,
    required this.name,
    this.description,
    required this.price,
    this.image,
    required this.available,
  });

  factory MenuModel.fromJson(Map<String, dynamic> json) {
    return MenuModel(
      id: json['id'],
      category: json['category'],
      subCategory: json['subCategory'],
      name: json['name'],
      description: json['description'],
      price: (json['price'] as num).toInt(),
      image: json['image'],
      available: json['available'],
    );
  }
}
