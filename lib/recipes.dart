import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class RecipesApp extends StatelessWidget {
  RecipesApp({super.key});

  final _router = GoRouter(
    routes: [GoRoute(name: 'home', path: '/')],
  );

  @override
  Widget build(BuildContext context) =>
      MaterialApp.router(routerConfig: _router);
}
