import 'package:flutter/material.dart';

import '../../../core/routing/app_router.dart';

class EmptyDestinationScreen extends StatelessWidget {
  const EmptyDestinationScreen({
    required this.destination,
    required this.message,
    super.key,
  });

  final AppDestination destination;
  final String message;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(destination.icon, size: 56),
                const SizedBox(height: 20),
                Text(
                  destination.label,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 8),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
