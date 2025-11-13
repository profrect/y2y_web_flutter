import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import './routes/app_routes.dart';
import './providers/auth_provider.dart';
import './providers/cart_provider.dart';
import './providers/payment_provider.dart';
import './providers/search_provider.dart';
import './providers/theme_provider.dart';
import './providers/app_settings_provider.dart';
import './providers/order_provider.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => CartProvider()),
        ChangeNotifierProvider(create: (_) => PaymentProvider()),
        ChangeNotifierProvider(create: (_) => SearchProvider()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => AppSettingsProvider()),
        ChangeNotifierProvider(create: (_) => OrderProvider()),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, child) {
          // 在Provider构建后初始化
          // WidgetsBinding.instance.addPostFrameCallback((_) {
          //   Provider.of<AuthProvider>(context, listen: false).init();
          //   Provider.of<PaymentProvider>(context, listen: false).initializePaymentMethods();
          // });
          
          return MaterialApp.router(
            title: 'Y2Y商城',
            themeMode: themeProvider.themeMode,
            theme: themeProvider.lightTheme,
            darkTheme: themeProvider.darkTheme,
            routerConfig: AppRoutes.router,
            debugShowCheckedModeBanner: false,
          );
        },
      ),
    );
  }
}
