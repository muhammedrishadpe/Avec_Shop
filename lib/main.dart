import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'config.dart';
import 'providers/cart.dart';
import 'providers/orders.dart';
import 'providers/products_provider.dart';
import 'screens/cart_screen.dart';
import 'screens/edit_product_screen.dart';
import 'screens/home_shell.dart';
import 'screens/orders_screen.dart';
import 'screens/product_detail_screen.dart';
import 'screens/user_product_screen.dart';
import 'theme/app_theme.dart';

void main() => runApp(MyApp(baseUrl: backendUrl));

class MyApp extends StatelessWidget {
  const MyApp({super.key, this.baseUrl});

  /// Firebase Realtime Database URL, or null for demo mode.
  final String? baseUrl;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ProductsProvider(baseUrl: baseUrl)),
        ChangeNotifierProvider(create: (_) => Cart()),
        ChangeNotifierProvider(create: (_) => Orders(baseUrl: baseUrl)),
      ],
      child: MaterialApp(
        title: 'Avec',
        debugShowCheckedModeBanner: false,
        theme: buildAppTheme(),
        home: const HomeShell(),
        routes: {
          ProductDetailScreen.routeName: (_) => const ProductDetailScreen(),
          CartScreen.routeName: (_) => const CartScreen(),
          EditProductScreen.routeName: (_) => const EditProductScreen(),
          // Kept so old deep links still work; both open inside the shell.
          OrdersScreen.routeName: (_) => const HomeShell(initialIndex: 1),
          UserProductScreen.routeName: (_) => const HomeShell(initialIndex: 2),
        },
      ),
    );
  }
}
