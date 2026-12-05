import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_basic/app/routes/app_router.dart';
import 'package:flutter_basic/app/routes/app_routes.dart';

void main() {
  test('splash is the only route on the initial navigation stack', () {
    final routes = AppRouter.onGenerateInitialRoutes(AppRoutes.splash);

    expect(routes, hasLength(1));
    expect(routes.single.settings.name, AppRoutes.splash);
  });
}
