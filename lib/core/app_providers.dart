// =============================================================================
//  lib/core/providers/app_providers.dart
//
//  LAB 13 — TEMA 2.3: Gestión de Estado Avanzada con Riverpod
//  ─────────────────────────────────────────────────────────────────────────
//  CONCEPTO: Providers derivados y grafo de dependencias reactivo.
//
//  Este archivo centraliza los providers GLOBALES de la app que dependen
//  de múltiples fuentes de estado.
//
//  FLUJO REACTIVO:
//    selectedCategoryProvider ─┐
//                               ├──► filteredProductsProvider (auto-recalcula)
//    productListProvider       ─┘
//
//    searchQueryProvider ──────────► searchResultsProvider   (auto-recalcula)
// =============================================================================

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/products/domain/entities/product_entity.dart';
import '../../features/products/presentation/controllers/product_controller.dart';

// ── 1. ESTADO DE FILTRO DE CATEGORÍA ─────────────────────────────────────
/// Provider de estado simple: la categoría seleccionada en la UI.
/// null = mostrar todos los productos.
/// ⚡ StateProvider: estado mutable sin lógica de negocio.
final selectedCategoryProvider = StateProvider<ProductCategory?>(
  (ref) => null,
  // name útil para DevTools de Riverpod
);

// ── 2. PRODUCTOS FILTRADOS (provider derivado reactivo) ───────────────────
/// Provider derivado: se recalcula automáticamente cuando cambia
/// la categoría seleccionada O la lista de productos.
///
/// CONCEPTO CLAVE: ref.watch() dentro de un Provider crea una suscripción
/// reactiva. Este provider nunca necesita ser "refrescado" manualmente.
final filteredProductsProvider = Provider<List<ProductEntity>>((ref) {
  // Suscripción 1: categoría seleccionada
  final category = ref.watch(selectedCategoryProvider);
  // Suscripción 2: todos los productos (puede ser AsyncLoading/Error/Data)
  final allState = ref.watch(productListProvider);

  // Si los productos aún no cargaron, retornar lista vacía
  final all = allState.valueOrNull ?? [];

  // Filtrar según categoría
  if (category == null) return all;
  return all.where((p) => p.category == category).toList();
});

// ── 3. ESTADO DE BÚSQUEDA ─────────────────────────────────────────────────
/// Texto de búsqueda ingresado por el usuario en tiempo real.
final searchQueryProvider = StateProvider<String>((ref) => '');

// ── 4. CONTEO DE FAVORITOS (badge en AppBar) ──────────────────────────────
/// Derivado del estado de favoritos — solo escucha el largo de la lista.
/// Gracias a ref.select(), el widget solo reconstruye cuando CAMBIA el conteo,
/// no en cada cambio de la lista de favoritos.
final favoritesCountProvider = Provider<int>((ref) {
  final favoritesState = ref.watch(
    favoritesProviderRef.select((s) => s.valueOrNull?.length ?? 0),
  );
  return favoritesState;
});

// Referencia importada para el select
import '../../features/favorites/presentation/controllers/favorite_controller.dart'
    show favoritesProvider as favoritesProviderRef;
