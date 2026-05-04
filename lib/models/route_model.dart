class RouteModel {
  final String id;
  final String origin;
  final String destination;
  final String departureTime;
  final String arrivalTime;
  final double price;
  final int availableSeats;

  const RouteModel({
    required this.id,
    required this.origin,
    required this.destination,
    required this.departureTime,
    required this.arrivalTime,
    required this.price,
    required this.availableSeats,
  });

  factory RouteModel.fromJson(Map<String, dynamic> json) => RouteModel(
        id: json['id'] as String,
        origin: json['origin'] as String,
        destination: json['destination'] as String,
        departureTime: json['departureTime'] as String? ?? '',
        arrivalTime: json['arrivalTime'] as String? ?? '',
        price: (json['price'] as num).toDouble(),
        availableSeats: json['availableSeats'] as int? ?? 0,
      );
}
