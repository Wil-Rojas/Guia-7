import '../../../../core/errors/exceptions.dart';
import '../../domain/entities/product_entity.dart';

abstract class ProductLocalDataSource {
  Future<List<ProductEntity>> getCachedProducts();
  Future<void> cacheProducts(List<ProductEntity> products);
  Future<void> updateStock(int productId, int newStock);
}

class ProductLocalDataSourceImpl implements ProductLocalDataSource {
  const ProductLocalDataSourceImpl();

  @override
  Future<List<ProductEntity>> getCachedProducts() async {
    return [];
  }

  @override
  Future<void> cacheProducts(List<ProductEntity> products) async {
    // Implementación simple
  }

  @override
  Future<void> updateStock(int productId, int newStock) async {
    // Implementación simple
  }
}
