import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/app_config.dart';
import '../models/route_model.dart';
import '../models/ticket_model.dart';
import 'auth_service.dart';

class TicketService {
  static final TicketService _instance = TicketService._internal();
  factory TicketService() => _instance;
  TicketService._internal();

  final _auth = AuthService();

  // ── Helper: authorised headers ────────────────────────────────────────────

  Future<Map<String, String>> _authHeaders() async {
    final token = await _auth.getAccessToken();
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  // ── Routes ────────────────────────────────────────────────────────────────

  /// GET /api/ticketing/routes  (public gateway → ticketing service)
  Future<List<RouteModel>> getAvailableRoutes() async {
    final uri = Uri.parse('$kBaseUrl/api/ticketing/routes');
    final response = await http.get(uri, headers: await _authHeaders());

    _assertOk(response);

    final list = jsonDecode(response.body) as List<dynamic>;
    return list
        .map((e) => RouteModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  // ── Tickets ───────────────────────────────────────────────────────────────

  /// POST /api/ticketing/tickets  → BuyTicketRequest { routeId, seatNumber }
  Future<TicketModel> buyTicket({
    required String routeId,
    required int seatNumber,
  }) async {
    final uri = Uri.parse('$kBaseUrl/api/ticketing/tickets');
    final response = await http.post(
      uri,
      headers: await _authHeaders(),
      body: jsonEncode({'routeId': routeId, 'seatNumber': seatNumber}),
    );

    _assertOk(response, expectedStatus: 201);

    return TicketModel.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
  }

  /// GET /api/ticketing/tickets/my
  Future<List<TicketModel>> getMyTickets({int page = 1, int pageSize = 20}) async {
    final uri = Uri.parse(
        '$kBaseUrl/api/ticketing/tickets/my?page=$page&pageSize=$pageSize');
    final response = await http.get(uri, headers: await _authHeaders());

    _assertOk(response);

    final body = jsonDecode(response.body);
    // Support both plain list and paged { items: [...] } shapes
    final list = (body is List) ? body : (body['items'] as List<dynamic>);
    return list
        .map((e) => TicketModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  // ── Private ───────────────────────────────────────────────────────────────

  void _assertOk(http.Response response, {int expectedStatus = 200}) {
    if (response.statusCode != expectedStatus) {
      String message = 'Request failed (${response.statusCode})';
      try {
        final body = jsonDecode(response.body) as Map<String, dynamic>;
        message = body['message'] as String? ??
            body['title'] as String? ??
            message;
      } catch (_) {}
      throw Exception(message);
    }
  }
}
