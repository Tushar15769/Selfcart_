import '../models/product.dart';
import '../repository/product_repository.dart';

/// Orchestration layer between the UI / providers and [ProductRepository].
///
/// Keeping this layer separate means that, in a future phase, remote API calls
/// can be added here without touching the repository or the UI.
class ProductService {
  final ProductRepository _repository;

  ProductService({ProductRepository? repository})
      : _repository = repository ?? ProductRepository();

  /// Looks up a product by its scanned barcode.
  ///
  /// Returns `null` if the product is not found in the local database.
  /// Re-throws [ProductRepositoryException] so callers can show appropriate
  /// error messages.
  Future<Product?> getProductByBarcode(String barcode) async {
    if (barcode.trim().isEmpty) return null;
    return _repository.findProductByBarcode(barcode.trim());
  }

  /// Returns all available products (useful for debugging / search).
  Future<List<Product>> getAllProducts() => _repository.getAllProducts();
}
