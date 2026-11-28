import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../controllers/auth_controller.dart';

/// Clears an expired session and returns to the root route.
///
/// The bootstrap gate will render the login page once the auth state becomes
/// unauthenticated. Popping secondary routes first ensures a pushed notebook or
/// word page does not stay above the login screen.
Future<void> handleAuthFailure(BuildContext context, WidgetRef ref) async {
  final authController = ref.read(authControllerProvider.notifier);
  await authController.handleUnauthorized();
  if (!context.mounted) {
    return;
  }
  Navigator.of(context).popUntil((route) => route.isFirst);
}
