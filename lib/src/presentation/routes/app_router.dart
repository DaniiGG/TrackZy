import 'package:flutter/material.dart';
import '../pages/auth/login_page.dart';
import '../pages/home/home_page.dart';

class AppRouter {
  static const initialRoute = '/login';

  static Map<String, WidgetBuilder> routes = {
    '/login': (_) => const LoginPage(),
    '/home': (_) => const HomePage(),
  };
}
