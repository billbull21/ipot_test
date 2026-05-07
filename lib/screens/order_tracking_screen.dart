import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../state/order_provider.dart';
import '../models/order.dart';

class OrderTrackingScreen extends StatelessWidget {
  final String orderId;

  const OrderTrackingScreen({super.key, required this.orderId});

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          context.go('/');
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Order Status'),
          leading: IconButton(
            icon: const Icon(Icons.home_outlined),
            tooltip: 'Back to Home',
            onPressed: () {
              context.read<OrderProvider>().reset();
              context.go('/');
            },
          ),
        ),
        body: Consumer<OrderProvider>(
          builder: (context, orderProvider, _) {
            final order = orderProvider.currentOrder;
            if (order == null) {
              return const Center(child: CircularProgressIndicator());
            }
            return _TrackingContent(order: order);
          },
        ),
      ),
    );
  }
}

class _TrackingContent extends StatelessWidget {
  final Order order;

  static const _statusSteps = [
    OrderStatus.pending,
    OrderStatus.confirmed,
    OrderStatus.preparing,
    OrderStatus.ready,
    OrderStatus.served,
  ];

  const _TrackingContent({required this.order});

  int get _currentStepIndex => _statusSteps.indexOf(order.status);

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Confirmation banner
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                Icon(
                  Icons.check_circle_rounded,
                  size: 56,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(height: 12),
                Text(
                  'Order Placed!',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.onPrimaryContainer,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Order #${order.id}',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onPrimaryContainer.withValues(alpha: 0.7),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),

          if (order.estimatedPrepTimeMinutes != null) ...[
            Row(
              children: [
                const Icon(Icons.access_time_rounded),
                const SizedBox(width: 8),
                Text(
                  'Estimated time: ~${order.estimatedPrepTimeMinutes} min',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ],
            ),
            const SizedBox(height: 24),
          ],

          Text(
            'Order Progress',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 16),

          // Status stepper
          ..._statusSteps.asMap().entries.map((entry) {
            final stepIndex = entry.key;
            final status = entry.value;
            final isCurrent = stepIndex == _currentStepIndex;
            final isCompleted = stepIndex < _currentStepIndex;
            final isPending = stepIndex > _currentStepIndex;

            return _StatusStep(
              status: status,
              isCurrent: isCurrent,
              isCompleted: isCompleted,
              isPending: isPending,
              isLast: stepIndex == _statusSteps.length - 1,
            );
          }),

          const SizedBox(height: 32),

          if (order.status != OrderStatus.served)
            Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Auto-refreshing…',
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                ],
              ),
            )
          else
            Center(
              child: FilledButton.icon(
                icon: const Icon(Icons.restaurant_menu),
                label: const Text('Order Again'),
                onPressed: () {
                  final tableId =
                      context.read<OrderProvider>().currentOrder?.tableId ?? '';
                  context.read<OrderProvider>().reset();
                  context.go('/menu/$tableId');
                },
              ),
            ),
        ],
      ),
    );
  }
}

class _StatusStep extends StatelessWidget {
  final OrderStatus status;
  final bool isCurrent;
  final bool isCompleted;
  final bool isPending;
  final bool isLast;

  const _StatusStep({
    required this.status,
    required this.isCurrent,
    required this.isCompleted,
    required this.isPending,
    required this.isLast,
  });

  IconData get _icon {
    switch (status) {
      case OrderStatus.pending:
        return Icons.hourglass_empty;
      case OrderStatus.confirmed:
        return Icons.check_circle_outline;
      case OrderStatus.preparing:
        return Icons.soup_kitchen_outlined;
      case OrderStatus.ready:
        return Icons.restaurant;
      case OrderStatus.served:
        return Icons.done_all;
      default:
        return Icons.circle_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = isCompleted || isCurrent
        ? Theme.of(context).colorScheme.primary
        : Colors.grey.shade300;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isCompleted || isCurrent ? color : Colors.grey.shade200,
                ),
                child: Icon(
                  _icon,
                  color: isCompleted || isCurrent ? Colors.white : Colors.grey,
                  size: 20,
                ),
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 2,
                    color: isCompleted ? color : Colors.grey.shade300,
                    margin: const EdgeInsets.symmetric(vertical: 4),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 16),
          Padding(
            padding: const EdgeInsets.only(top: 8, bottom: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  status.displayLabel,
                  style: TextStyle(
                    fontWeight:
                        isCurrent ? FontWeight.bold : FontWeight.normal,
                    fontSize: 15,
                    color: isPending ? Colors.grey : null,
                  ),
                ),
                if (isCurrent)
                  const Text(
                    'Current status',
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
