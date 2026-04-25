import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/pages/mock_login_page.dart';
import '../../features/products/presentation/pages/product_list_page.dart';
import '../../features/products/presentation/pages/product_detail_page.dart';
import '../../features/favorites/presentation/pages/favorites_page.dart';

final appRouter = GoRouter(
  initialLocation: "/",
  routes: [
    GoRoute(path: "/", builder: (_, __) => const MockLoginPage()),
    GoRoute(path: "/login", builder: (_, __) => const MockLoginPage()),
    GoRoute(path: "/products", builder: (_, __) => const ProductListPage()),
    GoRoute(
      path: "/products/:id",
      builder: (_, state) => ProductDetailPage(productId: int.parse(state.pathParameters["id"]!)),
    ),
    GoRoute(path: "/favorites", builder: (_, __) => const FavoritesPage()),
  ],
);
