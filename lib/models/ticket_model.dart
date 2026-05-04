class TicketModel {
  final String ticketId;
  final String routeId;
  final int seatNumber;
  final double price;
  final String status;
  final String? origin;
  final String? destination;
  final String? departureTime;

  const TicketModel({
    required this.ticketId,
    required this.routeId,
    required this.seatNumber,
    required this.price,
    required this.status,
    this.origin,
    this.destination,
    this.departureTime,
  });

  factory TicketModel.fromJson(Map<String, dynamic> json) => TicketModel(
        ticketId: json['ticketId'] as String,
        routeId: json['routeId'] as String,
        seatNumber: json['seatNumber'] as int,
        price: (json['price'] as num).toDouble(),
        status: json['status'] as String? ?? 'Reserved',
        origin: json['origin'] as String?,
        destination: json['destination'] as String?,
        departureTime: json['departureTime'] as String?,
      );
}
