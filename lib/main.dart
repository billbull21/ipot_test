import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'api/api_client.dart';
import 'api/services.dart';
import 'l10n/app_localizations.dart';
import 'navigation/app_router.dart';
import 'state/cart_provider.dart';
import 'state/menu_provider.dart';
import 'state/order_provider.dart';

void main() async {
  await dotenv.load();
  runApp(const IpotApp());
}

class IpotApp extends StatelessWidget {
  const IpotApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    final apiClient = ApiClient();
    final menuService = MenuService(apiClient);
    final orderService = OrderService(apiClient);

    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => CartProvider()),
        ChangeNotifierProvider(create: (_) => MenuProvider(menuService)),
        ChangeNotifierProvider(create: (_) => OrderProvider(orderService)),
      ],
      child: MaterialApp.router(
        title: 'IPOT — Table Ordering',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFFE85D04),
          ),
          useMaterial3: true,
        ),
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: appRouter,
      ),
    );
  }
}
