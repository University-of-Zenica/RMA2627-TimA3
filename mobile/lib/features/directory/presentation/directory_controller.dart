import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/repositories/directory_api_repository.dart';
import '../domain/cart_item.dart';
import '../domain/directory_repository.dart';
import '../domain/product.dart';
import 'directory_category_filter.dart';
import 'directory_state.dart';

final directoryRepositoryProvider = Provider<DirectoryRepository>((ref) {
  return DirectoryApiRepository();
});

final directoryControllerProvider =
    NotifierProvider<DirectoryController, DirectoryState>(
  DirectoryController.new,
);

class DirectoryController extends Notifier<DirectoryState> {
  @override
  DirectoryState build() {
    Future.microtask(load);
    return const DirectoryLoading();
  }

  Future<void> load() async {
    final previous = state;
    state = DirectoryLoading(
      searchQuery: previous.searchQuery,
      categoryFilter: previous.categoryFilter,
      cartItems: previous.cartItems,
    );

    try {
      final repository = ref.read(directoryRepositoryProvider);
      final categories = await repository.fetchCategories();
      final products = await repository.fetchProducts();
      state = DirectorySuccess(
        products: products,
        categories: categories,
        searchQuery: previous.searchQuery,
        categoryFilter: previous.categoryFilter,
        cartItems: previous.cartItems,
      );
    } on DioException catch (error) {
      state = DirectoryError(
        _messageFromDio(error),
        searchQuery: previous.searchQuery,
        categoryFilter: previous.categoryFilter,
        cartItems: previous.cartItems,
      );
    } catch (error) {
      state = DirectoryError(
        error.toString(),
        searchQuery: previous.searchQuery,
        categoryFilter: previous.categoryFilter,
        cartItems: previous.cartItems,
      );
    }
  }

  void setSearchQuery(String query) {
    _updateFilters(searchQuery: query);
  }

  void selectCategory(DirectoryCategoryFilter filter) {
    _updateFilters(categoryFilter: filter);
  }

  void addToCart(Product product) {
    final currentItems = state.cartItems;
    final index = currentItems.indexWhere(
      (item) => item.productId == product.id,
    );

    final nextItems = [...currentItems];
    if (index < 0) {
      nextItems.add(
        CartItem(
          id: product.id,
          productId: product.id,
          productName: product.name,
          quantity: 1,
          unitPrice: product.price,
          currency: product.currency,
        ),
      );
    } else {
      final existing = nextItems[index];
      nextItems[index] = CartItem(
        id: existing.id,
        productId: existing.productId,
        productName: existing.productName,
        quantity: existing.quantity + 1,
        unitPrice: existing.unitPrice,
        currency: existing.currency,
      );
    }

    state = switch (state) {
      DirectoryLoading() => DirectoryLoading(
          searchQuery: state.searchQuery,
          categoryFilter: state.categoryFilter,
          cartItems: nextItems,
        ),
      DirectoryError(:final message) => DirectoryError(
          message,
          searchQuery: state.searchQuery,
          categoryFilter: state.categoryFilter,
          cartItems: nextItems,
        ),
      DirectorySuccess() => (state as DirectorySuccess).copyWith(
          cartItems: nextItems,
        ),
    };
  }

  void _updateFilters({
    String? searchQuery,
    DirectoryCategoryFilter? categoryFilter,
  }) {
    state = switch (state) {
      DirectoryLoading() => DirectoryLoading(
          searchQuery: searchQuery ?? state.searchQuery,
          categoryFilter: categoryFilter ?? state.categoryFilter,
          cartItems: state.cartItems,
        ),
      DirectoryError(:final message) => DirectoryError(
          message,
          searchQuery: searchQuery ?? state.searchQuery,
          categoryFilter: categoryFilter ?? state.categoryFilter,
          cartItems: state.cartItems,
        ),
      DirectorySuccess() => (state as DirectorySuccess).copyWith(
          searchQuery: searchQuery,
          categoryFilter: categoryFilter,
        ),
    };
  }

  String _messageFromDio(DioException error) {
    if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout ||
        error.type == DioExceptionType.connectionError) {
      return 'Nema veze sa serverom.';
    }
    return error.message ?? 'Greška pri učitavanju proizvoda.';
  }
}
