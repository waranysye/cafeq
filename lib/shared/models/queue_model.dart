class QueueModel {
  final String queueNumber;
  final int people;
  final String area;
  final String estimatedWait;
  final String currentServing;
  final String? tableNumber;
  final String status;
  final String? hostName;

  QueueModel({
    required this.queueNumber,
    required this.people,
    required this.area,
    required this.estimatedWait,
    required this.currentServing,
    required this.tableNumber,
    required this.status,
    this.hostName,
  });

  factory QueueModel.fromJson(Map<String, dynamic> json) {
    return QueueModel(
      queueNumber: json['queueNumber'] ?? '',
      people: json['people'] ?? 0,
      area: json['area'] ?? '',
      estimatedWait: json['estimatedWait'] ?? '',
      currentServing: json['currentServing'] ?? '',
      tableNumber: json['tableNumber'],
      status: json['status'] ?? '',
      hostName: json['hostName'],
    );
  }
}
