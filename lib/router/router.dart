import 'package:go_router/go_router.dart';
import 'package:riverpod_mvc/features/auto_sms/auto_sms_screen.dart';
import 'package:riverpod_mvc/features/welcome/welcome_screen.dart';
import 'package:riverpod_mvc/features/sms_gateway/sms_gateway_screen.dart';

class RouteNames {
  RouteNames._();
  static const welcome = "welcome";
  static const mainMenu = "main-menu";
  static const autoSmsScreen = "auto-sms-screen";
  static const smsGateway = "sms-gateway";
}

final appRouter = GoRouter(routes: [
  GoRoute(
    name: RouteNames.welcome,
    path: "/",
    builder: (context, state) => const WelcomeScreen(),
  ),
  GoRoute(
    name: RouteNames.autoSmsScreen,
    path: "/auto-sms",
    builder: (context, state) => const AutoSmsScreen(),
  ),
  GoRoute(
    name: RouteNames.smsGateway,
    path: "/sms-gateway",
    builder: (context, state) => const SmsGatewayScreen(),
  ),
], initialLocation: "/");
