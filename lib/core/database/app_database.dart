import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

part '../../providers/database/app_database.g.dart';

// Tabla de productos
class CachedProducts extends Table {
  IntColumn get id => integer()();
  TextColumn get name => text()();
  TextColumn get description => text()();
  RealColumn get price => real()();
  TextColumn get category => text()();
  TextColumn get imageUrl => text()();
  IntColumn get stock => integer()();
  TextColumn get artisan => text()();
  TextColumn get origin => text()();
  IntColumn get cachedAt => integer()();
}

// Tabla de favoritos
class Favorites extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get productId => integer()();
  TextColumn get productName => text()();
  IntColumn get addedAt => integer()();
}

// Tabla de cola de sincronización
class SyncQueue extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get operation => text()();
  TextColumn get entityType => text()();
  IntColumn get entityId => integer()();
  TextColumn get payload => text()();
  TextColumn get status => text()();
  IntColumn get createdAt => integer()();
}

@DriftDatabase(tables: [CachedProducts, Favorites, SyncQueue])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 1;

  static QueryExecutor _openConnection() {
    if (kIsWeb) {
      return driftDatabase(inMemory: true);
    }
    return driftDatabase(
      dartDriftRuntime: true,
      directoryProvider: () async {
        final dir = await getApplicationDocumentsDirectory();
        return p.join(dir.path, 'artesanias.db');
      },
    );
  }

  static AppDatabase forTesting(QueryExecutor executor) {
    return AppDatabase._open(executor);
  }

  AppDatabase._open(QueryExecutor executor) : super(executor);
}

// ── DAOs ────────────────────────────────────────────────────────────────────
class ProductsDao {
  final AppDatabase db;
  ProductsDao(this.db);

  Future<List<CachedProduct>> watchProducts() async {
    return await db.select(db.cachedProducts).get();
  }

  Future<void> upsertProducts(List<CachedProductsCompanion> products) async {
    await db.batch((batch) {
      batch.insertAllOnConflictUpdate(db.cachedProducts, products);
    });
  }
}

class FavoritesDao {
  final AppDatabase db;
  FavoritesDao(this.db);

  Future<List<Favorite>> getAll() async {
    return await db.select(db.favorites).get();
  }

  Future<void> addFavorite(int productId, String productName) async {
    await db.into(db.favorites).insert(
      FavoritesCompanion.insert(
        productId: productId,
        productName: productName,
        addedAt: DateTime.now().millisecondsSinceEpoch,
      ),
    );
  }

  Future<void> removeFavorite(int productId) async {
    await (db.delete(db.favorites)..where((t) => t.productId.equals(productId))).go();
  }

  Future<bool> isFavorite(int productId) async {
    final result = await (db.select(db.favorites)
          ..where((t) => t.productId.equals(productId)))
        .get();
    return result.isNotEmpty;
  }
}

class SyncQueueDao {
  final AppDatabase db;
  SyncQueueDao(this.db);

  Future<void> enqueue({
    required String operation,
    required String entityType,
    required int entityId,
    String? payload,
  }) async {
    await db.into(db.syncQueue).insert(
      SyncQueueCompanion.insert(
        operation: operation,
        entityType: entityType,
        entityId: entityId,
        payload: payload ?? '',
        status: 'pending',
        createdAt: DateTime.now().millisecondsSinceEpoch,
      ),
    );
  }
}