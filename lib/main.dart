import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase
  // NOTE: Run `flutterfire configure` to generate firebase_options.dart
  // Then uncomment the line below:
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Temporary: initialize with no options for testing without Firebase config
  try {
    await Firebase.initializeApp();
  } catch (_) {
    // Will fail until firebase_options.dart is generated - see README
  }

  runApp(const ProviderScope(child: EnterpriseFormsApp()));
}

class EnterpriseFormsApp extends ConsumerWidget {
  const EnterpriseFormsApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    return MaterialApp.router(
      title: 'Enterprise Forms',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      routerConfig: router,
    );
  }
}
