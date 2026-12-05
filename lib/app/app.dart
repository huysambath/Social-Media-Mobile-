import 'package:flutter/material.dart';

import 'package:flutter_basic/app/routes/app_router.dart';
import 'package:flutter_basic/app/routes/app_routes.dart';

class KaifinApp extends StatelessWidget {
  const KaifinApp();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      initialRoute: AppRoutes.splash,
      // Generate only the requested initial route. Flutter's default initial
      // route handling expands "/splash" into "/" and "/splash", which leaves
      // an extra splash route underneath home after pushReplacementNamed.
      onGenerateInitialRoutes: AppRouter.onGenerateInitialRoutes,
      onGenerateRoute: AppRouter.onGenerateRoute,
    );
  }
}
