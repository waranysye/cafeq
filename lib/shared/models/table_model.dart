class TableModel {
  final int id;
  final int number;
  final int capacity;
  final String area;
  final String status; // 'available', 'occupied', 'reserved'
  final int? branchId;

  TableModel({
    required this.id,
    required this.number,
    required this.capacity,
    required this.area,
    required this.status,
    this.branchId,
  });

  factory TableModel.fromJson(Map<String, dynamic> json) {
    return TableModel(
      id: json['id'] ?? 0,
      number: json['number'] ?? 0,
      capacity: json['capacity'] ?? 0,
      area: json['area'] ?? '',
      status: json['status'] ?? 'available',
      branchId: json['branchId'],
    );
  }
}
