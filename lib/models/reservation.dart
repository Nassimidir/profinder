class Reservation {
  final String id;
  final int professionalId;
  final String professionalName;
  final String category;
  final String clientName;
  final String phone;
  final String address;
  final String description;
  final DateTime date;
  final String time;
  String status;

  Reservation({
    required this.id,
    required this.professionalId,
    required this.professionalName,
    required this.category,
    required this.clientName,
    required this.phone,
    required this.address,
    required this.description,
    required this.date,
    required this.time,
    this.status = 'En attente',
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'professionalId': professionalId,
      'professionalName': professionalName,
      'category': category,
      'clientName': clientName,
      'phone': phone,
      'address': address,
      'description': description,
      'date': date.toIso8601String(),
      'time': time,
      'status': status,
    };
  }

  factory Reservation.fromJson(Map<String, dynamic> json) {
    return Reservation(
      id: json['id'],
      professionalId: json['professionalId'],
      professionalName: json['professionalName'],
      category: json['category'],
      clientName: json['clientName'],
      phone: json['phone'],
      address: json['address'],
      description: json['description'],
      date: DateTime.parse(json['date']),
      time: json['time'],
      status: json['status'],
    );
  }
}
