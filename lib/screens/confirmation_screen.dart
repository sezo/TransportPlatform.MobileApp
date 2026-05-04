import 'package:flutter/material.dart';
import '../models/ticket_model.dart';

class ConfirmationScreen extends StatelessWidget {
  const ConfirmationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ticket =
        ModalRoute.of(context)!.settings.arguments as TicketModel;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Booking Confirmed'),
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 24),

              // ── Success icon ────────────────────────────────────────────
              Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(
                  color: Colors.green.shade50,
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.check_circle_outline_rounded,
                    size: 64, color: Colors.green.shade600),
              ),
              const SizedBox(height: 20),

              Text('Ticket Purchased!',
                  style: theme.textTheme.headlineSmall
                      ?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text(
                'Your ticket has been reserved and payment processed.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium
                    ?.copyWith(color: Colors.grey.shade600),
              ),
              const SizedBox(height: 32),

              // ── Ticket details card ──────────────────────────────────────
              Card(
                elevation: 3,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      // Ticket QR-like header
                      Row(
                        children: [
                          const Icon(Icons.confirmation_number,
                              color: Colors.deepPurple),
                          const SizedBox(width: 8),
                          Text('Ticket Details',
                              style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.deepPurple)),
                        ],
                      ),
                      const Divider(height: 24),

                      _DetailRow(
                        icon: Icons.tag,
                        label: 'Ticket ID',
                        value: _shortId(ticket.ticketId),
                      ),
                      const SizedBox(height: 12),
                      if (ticket.origin != null && ticket.destination != null)
                        _DetailRow(
                          icon: Icons.route,
                          label: 'Route',
                          value:
                              '${ticket.origin} → ${ticket.destination}',
                        ),
                      const SizedBox(height: 12),
                      _DetailRow(
                        icon: Icons.event_seat,
                        label: 'Seat',
                        value: '${ticket.seatNumber}',
                      ),
                      const SizedBox(height: 12),
                      _DetailRow(
                        icon: Icons.attach_money,
                        label: 'Amount Paid',
                        value: '\$${ticket.price.toStringAsFixed(2)}',
                      ),
                      const SizedBox(height: 12),
                      _DetailRow(
                        icon: Icons.info_outline,
                        label: 'Status',
                        value: ticket.status,
                        valueColor: Colors.green.shade700,
                      ),
                    ],
                  ),
                ),
              ),
              const Spacer(),

              // ── Actions ──────────────────────────────────────────────────
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.confirmation_number_outlined),
                      label: const Text('My Tickets'),
                      onPressed: () =>
                          Navigator.pushReplacementNamed(context, '/my-tickets'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.icon(
                      icon: const Icon(Icons.directions_bus),
                      label: const Text('Browse Routes'),
                      onPressed: () =>
                          Navigator.pushReplacementNamed(context, '/routes'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _shortId(String id) {
    if (id.length > 8) return '…${id.substring(id.length - 8)}';
    return id;
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
    this.valueColor,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Icon(icon, size: 20, color: Colors.grey.shade500),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style: theme.textTheme.bodySmall
                      ?.copyWith(color: Colors.grey.shade500)),
              Text(value,
                  style: theme.textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: valueColor)),
            ],
          ),
        ),
      ],
    );
  }
}
