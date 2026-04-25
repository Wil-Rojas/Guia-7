import 'package:dio/dio.dart';
import '../../../../core/errors/exceptions.dart';
import '../../domain/entities/product_entity.dart';

abstract class ProductRemoteDataSource {
  Future<List<ProductEntity>> fetchProducts();
}

class ProductRemoteDataSourceImpl implements ProductRemoteDataSource {
  final Dio client;
  const ProductRemoteDataSourceImpl({required this.client});

  @override
  Future<List<ProductEntity>> fetchProducts() async {
    try {
      final response = await client.get("/products");
      if (response.statusCode == 200) {
        return (response.data as List).map((json) => ProductEntity(
          id: json["id"] ?? 0,
          name: json["title"] ?? "",
          description: json["description"] ?? "",
          price: (json["price"] as num?)?.toDouble() ?? 0,
          category: ProductCategory.otro,
          imageUrl: json["image"] ?? "",
          stock: 10,
          artisan: "Artesano",
          origin: "Cusco",
        )).toList();
      }
      throw ServerException("Error al obtener productos");
    } on DioException catch (e) {
      throw ServerException(e.message ?? "Error de red");
    }
  }
}
