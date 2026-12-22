import '../domain/cart_item.dart';
import '../domain/product.dart';
import '../domain/product_category.dart';
import 'directory_category_filter.dart';

/// UI stanja za dohvat direktorija.
sealed class DirectoryState {
  const DirectoryState({
    this.searchQuery = '',
    this.categoryFilter = DirectoryCategoryFilter.all,
    this.cartItems = const [],
  });

  final String searchQuery;
  final DirectoryCategoryFilter categoryFilter;
  final List<CartItem> cartItems;

  int get cartItemCount =>
      cartItems.fold(0, (sum, item) => sum + item.quantity);
}

class DirectoryLoading extends DirectoryState {
  const DirectoryLoading({
    super.searchQuery,
    super.categoryFilter,
    super.cartItems,
  });
}

class DirectoryError extends DirectoryState {
  const DirectoryError(
    this.message, {
    super.searchQuery,
    super.categoryFilter,
    super.cartItems,
  });

  final String message;
}

class DirectorySuccess extends DirectoryState {
  const DirectorySuccess({
    required this.products,
    required this.categories,
    super.searchQuery,
    super.categoryFilter,
    super.cartItems,
  });

  final List<Product> products;
  final List<ProductCategory> categories;

  List<Product> get visibleProducts {
    final query = searchQuery.trim().toLowerCase();
    return products.where((product) {
      if (!categoryFilter.matches(product)) return false;
      if (query.isEmpty) return true;
      return product.name.toLowerCase().contains(query);
    }).toList();
  }

  DirectorySuccess copyWith({
    List<Product>? products,
    List<ProductCategory>? categories,
    String? searchQuery,
    DirectoryCategoryFilter? categoryFilter,
    List<CartItem>? cartItems,
  }) {
    return DirectorySuccess(
      products: products ?? this.products,
      categories: categories ?? this.categories,
      searchQuery: searchQuery ?? this.searchQuery,
      categoryFilter: categoryFilter ?? this.categoryFilter,
      cartItems: cartItems ?? this.cartItems,
    );
  }
}
