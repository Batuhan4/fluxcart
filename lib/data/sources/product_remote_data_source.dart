import '../models/product_model.dart';

/// Contract for retrieving product information from remote services.
abstract class ProductRemoteDataSource {
  Future<List<ProductModel>> fetchProducts();
}

/// Temporary placeholder implementation that returns mocked data.
class ProductRemoteDataSourcePlaceholder implements ProductRemoteDataSource {
  @override
  Future<List<ProductModel>> fetchProducts() async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    return _mockedProducts.map(ProductModel.fromMap).toList();
  }
}

const _mockedProducts = [
  {
    'id': 'p-001',
    'name': 'Plain White T-Shirt',
    'description':
        'Premium cotton crewneck finished with a clean neckline and tailored drape.',
    'price': 38.0,
    'imageUrl': 'lib/images/plain-white-tshirt.jpg',
    'category': 'apparel',
    'rating': 4.6,
  },
  {
    'id': 'p-002',
    'name': 'Skeleton Peace Sign Graphic Tee',
    'description':
        'Relaxed fit tee featuring a vintage skeleton peace sign graphic.',
    'price': 44.0,
    'imageUrl': 'lib/images/skeleton-peace-sign-graphic-tee.jpg',
    'category': 'apparel',
    'rating': 4.8,
  },
  {
    'id': 'p-003',
    'name': 'Atomic Alphas Baseball Club T-Shirt',
    'description':
        'Retro club tee featuring the Atomic Alphas badge on breathable jersey cotton.',
    'price': 62.0,
    'imageUrl': 'lib/images/atomic-alphas-baseball-club-tshirt.jpg',
    'category': 'apparel',
    'rating': 4.5,
  },
  {
    'id': 'p-005',
    'name': 'Midnight Madness Marathon T-Shirt',
    'description':
        'Lightweight performance tee celebrating the Midnight Madness night run.',
    'price': 48.0,
    'imageUrl': 'lib/images/midnight-madness-marathon-tshirt.jpg',
    'category': 'apparel',
    'rating': 4.5,
  },
  {
    'id': 'p-006',
    'name': 'Plain Gray Casual T-Shirt',
    'description':
        'Soft heather gray crewneck with everyday fit and tag-free comfort.',
    'price': 42.0,
    'imageUrl': 'lib/images/plain-gray-casual-tshirt.jpg',
    'category': 'apparel',
    'rating': 4.3,
  },
];
