import 'package:flutter/material.dart';
import '../router/app_router.dart';

class App extends StatelessWidget {
  final AppRouter _appRouter;

  App({Key? key, required String token})
      : _appRouter = AppRouter(token: token),
        super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      routerConfig: _appRouter.router,
      title: 'Projektplaner',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.indigo,
        useMaterial3: true,
      ),
    );
  }
}
