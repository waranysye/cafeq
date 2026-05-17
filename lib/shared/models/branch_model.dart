class BranchModel {
  final String id;
  final String name;
  final String distance;
  final String waitTime;
  final String seating;
  final String status;
  final String image;

  BranchModel({
    required this.id,
    required this.name,
    required this.distance,
    required this.waitTime,
    required this.seating,
    required this.status,
    required this.image,
  });

  factory BranchModel.fromJson(Map<String, dynamic> json) {
    return BranchModel(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      distance: json['distance'] ?? '',
      waitTime: json['wait_time'] ?? '',
      seating: json['seating'] ?? '',
      status: json['status'] ?? '',
      image: json['image'] ?? 'map.png',
    );
  }
}
