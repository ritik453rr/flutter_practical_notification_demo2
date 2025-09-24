import 'package:go_router/go_router.dart';
import 'package:notification_demo2/pages/home/home_provider.dart';
import 'package:notification_demo2/pages/home/home_view.dart';
import 'package:notification_demo2/routing/app_routes.dart';
import 'package:provider/provider.dart';

class AppRouter {
  static final pages = GoRouter(
    initialLocation: AppRoutes.home,
    routes: [
      GoRoute(
        path: AppRoutes.home,
        builder: (context, state) {
          return ChangeNotifierProvider(
            create: (context) => HomeProvider(),
            child: HomeView(),
          );
        },
      ),
    ],
  );
}
