import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/router/coco_routes.dart';
import 'core/theme/coco_theme.dart';
import 'features/auth/presentation/controllers/coco_auth_flow_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  const supabaseUrl = String.fromEnvironment("SUPABASE_URL");
  const supabasePublishableKey =
      String.fromEnvironment("SUPABASE_PUBLISHABLE_KEY");

  if (supabaseUrl.isEmpty || supabasePublishableKey.isEmpty) {
    throw StateError("Supabase configuration is missing.");
  }

  await Supabase.initialize(
    url: supabaseUrl,
    publishableKey: supabasePublishableKey,
  );

  runApp(const CocoAuthApp());
}

class CocoAuthApp extends StatefulWidget {
  const CocoAuthApp({super.key});

  @override
  State<CocoAuthApp> createState() => _CocoAuthAppState();
}

class _CocoAuthAppState extends State<CocoAuthApp> {
  final CocoAuthFlowController _controller = CocoAuthFlowController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "COCO",
      debugShowCheckedModeBanner: false,
      theme: CocoTheme.darkTheme,
      initialRoute: CocoRoutes.register,
      onGenerateRoute: (RouteSettings settings) =>
          CocoRoutes.onGenerateRoute(settings, _controller),
    );
  }
}
