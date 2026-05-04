import 'package:flutter/material.dart';
import '../models/route_model.dart';
import '../models/ticket_model.dart';
import '../services/ticket_service.dart';

class BuyTicketScreen extends StatefulWidget {
  const BuyTicketScreen({super.key});

  @override
  State<BuyTicketScreen> createState() => _BuyTicketScreenState();
}

class _BuyTicketScreenState extends State<BuyTicketScreen> {
  final _ticketService = TicketService();
  int _seatNumber = 1;
  bool _loading = false;
  String? _error;

  Future<void> _confirmPurchase(RouteModel route) async {
    // Show confirmation dialog first
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirm Purchase'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _InfoRow(
                label: 'Route',
                value: '${route.origin} → ${route.destination}'),
            const SizedBox(height: 8),
            _InfoRow(label: 'Seat', value: '$_seatNumber'),
            const SizedBox(height: 8),
            _InfoRow(
                label: 'Price',
                value: '\$${route.price.toStringAsFixed(2)}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Confirm & Pay'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final ticket = await _ticketService.buyTicket(
        routeId: route.id,
        seatNumber: _seatNumber,
      );
      if (mounted) {
        Navigator.pushReplacementNamed(
          context,
          '/confirmation',
          arguments: ticket,
        );
      }
    } catch (e) {
      setState(
          () => _error = e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final route = ModalRoute.of(context)!.settings.arguments as RouteModel;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Buy Ticket')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Route summary card ────────────────────────────────────────
            Card(
              elevation: 0,
              color: theme.colorScheme.surfaceContainerHighest,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Route Details',
                        style: theme.textTheme.titleSmall
                            ?.copyWith(color: theme.colorScheme.primary)),
                    const SizedBox(height: 12),
                    _InfoRow(
                        label: 'From', value: route.origin),
                    const SizedBox(height: 6),
                    _InfoRow(
                        label: 'To', value: route.destination),
                    if (route.departureTime.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      _InfoRow(
                          label: 'Departs',
                          value: _formatDateTime(route.departureTime)),
                    ],
                    const SizedBox(height: 6),
                    _InfoRow(
                        label: 'Price',
                        value: '\$${route.price.toStringAsFixed(2)}'),
                    const SizedBox(height: 6),
                    _InfoRow(
                        label: 'Available seats',
                        value: '${route.availableSeats}'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 28),

            // ── Seat selection ────────────────────────────────────────────
            Text('Select Seat Number', style: theme.textTheme.titleMedium),
            const SizedBox(height: 12),
            Row(
              children: [
                IconButton.filledTonal(
                  icon: const Icon(Icons.remove),
                  onPressed: _seatNumber > 1
                      ? () => setState(() => _seatNumber--)
                      : null,
                ),
                const SizedBox(width: 16),
                Text('$_seatNumber',
                    style: theme.textTheme.headlineMedium
                        ?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(width: 16),
                IconButton.filledTonal(
                  icon: const Icon(Icons.add),
                  onPressed: _seatNumber < route.availableSeats
                      ? () => setState(() => _seatNumber++)
                      : null,
                ),
              ],
            ),
            const SizedBox(height: 28),

            // ── Error ─────────────────────────────────────────────────────
            if (_error != null) ...[
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: theme.colorScheme.errorContainer,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(Icons.error_outline,
                        color: theme.colorScheme.onErrorContainer),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _error!,
                        style: TextStyle(
                            color: theme.colorScheme.onErrorContainer),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],

            // ── Total & buy button ────────────────────────────────────────
            Divider(color: theme.colorScheme.outlineVariant),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Total', style: theme.textTheme.bodySmall),
                    Text(
                      '\$${route.price.toStringAsFixed(2)}',
                      style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: theme.colorScheme.primary),
                    ),
                  ],
                ),
                SizedBox(
                  height: 52,
                  child: FilledButton.icon(
                    icon: _loading
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                                strokeWidth: 2, color: Colors.white))
                        : const Icon(Icons.payment),
                    label: Text(_loading ? 'Processing…' : 'Buy Ticket'),
                    onPressed:
                        _loading ? null : () => _confirmPurchase(route),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _formatDateTime(String iso) {
    try {
      final dt = DateTime.parse(iso).toLocal();
      return '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}/${dt.year}  '
          '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
    } catch (_) {
      return iso;
    }
  }
}

// ── Shared info row widget ─────────────────────────────────────────────────────

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 110,
          child: Text('$label:',
              style: theme.textTheme.bodyMedium
                  ?.copyWith(color: Colors.grey.shade600)),
        ),
        Expanded(
          child: Text(value,
              style: theme.textTheme.bodyMedium
                  ?.copyWith(fontWeight: FontWeight.w500)),
        ),
      ],
    );
  }
}
