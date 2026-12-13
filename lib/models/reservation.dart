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
}
