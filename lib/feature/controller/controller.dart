// import 'dart:async';

// import 'package:crpto_tracker/core/models/models.dart';
// import 'package:crpto_tracker/core/services/api_service.dart';
// import 'package:crpto_tracker/core/services/storage_service.dart';
// import 'package:get/get.dart';

// enum LoadingState { idle, loading, error }

// class PortfolioController extends GetxController {
//   // Observable variables
//   final RxList<PortfolioAsset> _portfolio = <PortfolioAsset>[].obs;
//   final RxList<CoinInfo> _coinsList = <CoinInfo>[].obs;
//   final RxMap<String, CoinInfo> _coinsMap = <String, CoinInfo>{}.obs;
//   final Rx<LoadingState> _loadingState = LoadingState.idle.obs;
//   final Rx<LoadingState> _pricesLoadingState = LoadingState.idle.obs;
//   final RxString _errorMessage = ''.obs;

//   Timer? _priceUpdateTimer;

//   // Getters
//   List<PortfolioAsset> get portfolio => _portfolio;
//   List<CoinInfo> get coinsList => _coinsList;
//   Map<String, CoinInfo> get coinsMap => _coinsMap;
//   LoadingState get loadingState => _loadingState.value;
//   LoadingState get pricesLoadingState => _pricesLoadingState.value;
//   String get errorMessage => _errorMessage.value;

//   double get totalPortfolioValue {
//     return _portfolio.fold(0.0, (sum, asset) => sum + asset.totalValue);
//   }

//   bool get hasCoins => _coinsList.isNotEmpty;

//   @override
//   void onInit() {
//     super.onInit();
//     initializeData();
//   }

//   @override
//   void onClose() {
//     _priceUpdateTimer?.cancel();
//     super.onClose();
//   }

//   // Initialize data
//   Future<void> initializeData() async {
//     await _loadPortfolioFromStorage();
//     await _loadCoinsData();
//     if (_portfolio.isNotEmpty) {
//       await refreshPrices();
//     }
//     _startPeriodicPriceUpdates();
//   }

//   // Load portfolio from local storage
//   Future<void> _loadPortfolioFromStorage() async {
//     try {
//       final portfolio = await StorageService.loadPortfolio();
//       _portfolio.assignAll(portfolio);
//     } catch (e) {
//       _setError('Failed to load portfolio: $e');
//     }
//   }

//   // Load coins data
//   Future<void> _loadCoinsData() async {
//     _setLoadingState(LoadingState.loading);

//     try {
//       // Check if we have cached coins data
//       if (await StorageService.hasCoinsData()) {
//         final coinsList = await StorageService.loadCoinsList();
//         final coinsMap = await StorageService.loadCoinsMap();
//         _coinsList.assignAll(coinsList);
//         _coinsMap.assignAll(coinsMap);
//       }

//       // If no cached data or data is empty, fetch from API
//       if (_coinsList.isEmpty) {
//         await _fetchCoinsFromApi();
//       }

//       _setLoadingState(LoadingState.idle);
//     } catch (e) {
//       _setError('Failed to load coins data: $e');
//     }
//   }

//   // Fetch coins from API
//   Future<void> _fetchCoinsFromApi() async {
//     try {
//       final coinsList = await ApiService.fetchCoinsList();
//       _coinsList.assignAll(coinsList);

//       // Create optimized map for fast search
//       _coinsMap.clear();
//       for (final coin in coinsList) {
//         _coinsMap[coin.id] = coin;
//         _coinsMap[coin.symbol.toLowerCase()] = coin;
//         _coinsMap[coin.name.toLowerCase()] = coin;
//       }

//       // Save to local storage
//       await StorageService.saveCoinsList(coinsList);
//     } catch (e) {
//       throw Exception('Failed to fetch coins from API: $e');
//     }
//   }

//   // Search coins
//   List<CoinInfo> searchCoins(String query) {
//     if (query.isEmpty) return [];

//     final lowercaseQuery = query.toLowerCase();
//     return _coinsList
//         .where((coin) {
//           return coin.name.toLowerCase().contains(lowercaseQuery) ||
//               coin.symbol.toLowerCase().contains(lowercaseQuery) ||
//               coin.id.toLowerCase().contains(lowercaseQuery);
//         })
//         .take(20)
//         .toList(); // Limit results for performance
//   }

//   // Add asset to portfolio
//   Future<bool> addAsset(String coinId, double quantity) async {
//     try {
//       final coin = _coinsMap[coinId];
//       if (coin == null) return false;

//       // Check if asset already exists
//       final existingIndex = _portfolio.indexWhere(
//         (asset) => asset.coinId == coinId,
//       );

//       if (existingIndex != -1) {
//         // Update existing asset quantity
//         final existingAsset = _portfolio[existingIndex];
//         final updatedAsset = PortfolioAsset(
//           coinId: existingAsset.coinId,
//           coinName: existingAsset.coinName,
//           coinSymbol: existingAsset.coinSymbol,
//           quantity: existingAsset.quantity + quantity,
//           currentPrice: existingAsset.currentPrice,
//         );
//         updatedAsset.updatePrice(existingAsset.currentPrice);
//         _portfolio[existingIndex] = updatedAsset;
//       } else {
//         // Add new asset
//         final newAsset = PortfolioAsset(
//           coinId: coin.id,
//           coinName: coin.name,
//           coinSymbol: coin.symbol,
//           quantity: quantity,
//         );
//         _portfolio.add(newAsset);
//       }

//       await _savePortfolioToStorage();
//       await refreshPrices();
//       return true;
//     } catch (e) {
//       _setError('Failed to add asset: $e');
//       return false;
//     }
//   }

//   // Remove asset from portfolio
//   Future<void> removeAsset(int index) async {
//     try {
//       if (index >= 0 && index < _portfolio.length) {
//         _portfolio.removeAt(index);
//         await _savePortfolioToStorage();
//       }
//     } catch (e) {
//       _setError('Failed to remove asset: $e');
//     }
//   }

//   // Refresh prices
//   Future<void> refreshPrices() async {
//     if (_portfolio.isEmpty) return;

//     _setPricesLoadingState(LoadingState.loading);

//     try {
//       final coinIds = _portfolio.map((asset) => asset.coinId).toList();
//       final prices = await ApiService.fetchPrices(coinIds);

//       for (int i = 0; i < _portfolio.length; i++) {
//         final asset = _portfolio[i];
//         final price = prices[asset.coinId] ?? 0.0;
//         asset.updatePrice(price);
//         _portfolio[i] = asset; // Trigger update
//       }

//       await _savePortfolioToStorage();
//       _setPricesLoadingState(LoadingState.idle);
//     } catch (e) {
//       _setPricesLoadingState(LoadingState.error);
//       _setError('Failed to refresh prices: $e');
//     }
//   }

//   // Save portfolio to storage
//   Future<void> _savePortfolioToStorage() async {
//     await StorageService.savePortfolio(_portfolio);
//   }

//   // Start periodic price updates
//   void _startPeriodicPriceUpdates() {
//     _priceUpdateTimer?.cancel();
//     _priceUpdateTimer = Timer.periodic(const Duration(minutes: 5), (timer) {
//       if (_portfolio.isNotEmpty) {
//         refreshPrices();
//       }
//     });
//   }

//   // Set loading state
//   void _setLoadingState(LoadingState state) {
//     _loadingState.value = state;
//     if (state != LoadingState.error) {
//       _errorMessage.value = '';
//     }
//   }

//   // Set prices loading state
//   void _setPricesLoadingState(LoadingState state) {
//     _pricesLoadingState.value = state;
//   }

//   // Set error
//   void _setError(String message) {
//     _errorMessage.value = message;
//     _loadingState.value = LoadingState.error;
//     _pricesLoadingState.value = LoadingState.error;
//   }
// }

import 'dart:async';
import 'dart:io';

import 'package:crpto_tracker/core/models/models.dart';
import 'package:crpto_tracker/core/services/api_service.dart';
import 'package:crpto_tracker/core/services/storage_service.dart';
import 'package:get/get.dart';

enum LoadingState { idle, loading, error }

enum ErrorType { network, api, storage, timeout, unknown }

class AppError {
  final ErrorType type;
  final String message;
  final String? details;
  final DateTime timestamp;

  AppError({required this.type, required this.message, this.details})
    : timestamp = DateTime.now();

  @override
  String toString() => message;
}

class PortfolioController extends GetxController {
  // Observable variables
  final RxList<PortfolioAsset> _portfolio = <PortfolioAsset>[].obs;
  final RxList<CoinInfo> _coinsList = <CoinInfo>[].obs;
  final RxMap<String, CoinInfo> _coinsMap = <String, CoinInfo>{}.obs;
  final Rx<LoadingState> _loadingState = LoadingState.idle.obs;
  final Rx<LoadingState> _pricesLoadingState = LoadingState.idle.obs;
  final Rx<AppError?> _currentError = Rx<AppError?>(null);

  Timer? _priceUpdateTimer;
  int _retryCount = 0;
  static const int maxRetries = 3;
  static const Duration retryDelay = Duration(seconds: 2);

  // Getters
  List<PortfolioAsset> get portfolio => _portfolio;
  List<CoinInfo> get coinsList => _coinsList;
  Map<String, CoinInfo> get coinsMap => _coinsMap;
  LoadingState get loadingState => _loadingState.value;
  LoadingState get pricesLoadingState => _pricesLoadingState.value;
  AppError? get currentError => _currentError.value;
  String get errorMessage => _currentError.value?.message ?? '';

  double get totalPortfolioValue {
    return _portfolio.fold(0.0, (sum, asset) => sum + asset.totalValue);
  }

  bool get hasCoins => _coinsList.isNotEmpty;
  bool get isOnline => _retryCount < maxRetries;

  @override
  void onInit() {
    super.onInit();
    initializeData();
  }

  @override
  void onClose() {
    _priceUpdateTimer?.cancel();
    super.onClose();
  }

  // Initialize data with error handling
  Future<void> initializeData() async {
    await _executeWithErrorHandling(() async {
      await _loadPortfolioFromStorage();
      await _loadCoinsData();
      if (_portfolio.isNotEmpty) {
        await refreshPrices();
      }
      _startPeriodicPriceUpdates();
      _retryCount = 0; // Reset on success
    });
  }

  // Load portfolio from local storage
  Future<void> _loadPortfolioFromStorage() async {
    try {
      final portfolio = await StorageService.loadPortfolio();
      _portfolio.assignAll(portfolio);
    } catch (e) {
      throw AppError(
        type: ErrorType.storage,
        message: 'Failed to load portfolio from storage',
        details: e.toString(),
      );
    }
  }

  // Load coins data with fallback strategy
  Future<void> _loadCoinsData() async {
    _setLoadingState(LoadingState.loading);

    try {
      // Try to load from cache first
      if (await _loadFromCache()) {
        _setLoadingState(LoadingState.idle);
        return;
      }

      // If no cached data, fetch from API with retry logic
      await _fetchCoinsFromApiWithRetry();
      _setLoadingState(LoadingState.idle);
    } catch (e) {
      _handleError(e);
    }
  }

  // Load coins from cache
  Future<bool> _loadFromCache() async {
    try {
      if (await StorageService.hasCoinsData()) {
        final coinsList = await StorageService.loadCoinsList();
        final coinsMap = await StorageService.loadCoinsMap();

        if (coinsList.isNotEmpty) {
          _coinsList.assignAll(coinsList);
          _coinsMap.assignAll(coinsMap);
          return true;
        }
      }
      return false;
    } catch (e) {
      // Cache loading failed, continue with API fetch
      return false;
    }
  }

  // Fetch coins from API with retry logic
  Future<void> _fetchCoinsFromApiWithRetry() async {
    for (int attempt = 0; attempt <= maxRetries; attempt++) {
      try {
        await _fetchCoinsFromApi();
        _retryCount = 0; // Reset on success
        return;
      } catch (e) {
        if (attempt == maxRetries) {
          rethrow; // Final attempt failed
        }

        // Wait before retry
        await Future.delayed(retryDelay * (attempt + 1));
      }
    }
  }

  // Fetch coins from API
  Future<void> _fetchCoinsFromApi() async {
    try {
      final coinsList = await ApiService.fetchCoinsList().timeout(
        const Duration(seconds: 30),
      );

      if (coinsList.isEmpty) {
        throw AppError(
          type: ErrorType.api,
          message: 'No coins data received from API',
        );
      }

      _coinsList.assignAll(coinsList);

      // Create optimized map for fast search
      _coinsMap.clear();
      for (final coin in coinsList) {
        _coinsMap[coin.id] = coin;
        _coinsMap[coin.symbol.toLowerCase()] = coin;
        _coinsMap[coin.name.toLowerCase()] = coin;
      }

      // Save to local storage (non-blocking)
      _saveCoinsToCache(coinsList);
    } on TimeoutException {
      throw AppError(
        type: ErrorType.timeout,
        message: 'Request timed out. Please check your connection.',
      );
    } on SocketException {
      throw AppError(
        type: ErrorType.network,
        message: 'No internet connection. Please check your network.',
      );
    } catch (e) {
      if (e is AppError) rethrow;

      throw AppError(
        type: ErrorType.api,
        message: 'Failed to fetch coins data',
        details: e.toString(),
      );
    }
  }

  // Save coins to cache (non-blocking)
  void _saveCoinsToCache(List<CoinInfo> coinsList) {
    StorageService.saveCoinsList(coinsList).catchError((e) {
      // Log error but don't throw - caching is not critical
      print('Warning: Failed to cache coins data: $e');
    });
  }

  // Search coins with error handling
  List<CoinInfo> searchCoins(String query) {
    try {
      if (query.isEmpty) return [];

      final lowercaseQuery = query.toLowerCase();
      return _coinsList
          .where((coin) {
            return coin.name.toLowerCase().contains(lowercaseQuery) ||
                coin.symbol.toLowerCase().contains(lowercaseQuery) ||
                coin.id.toLowerCase().contains(lowercaseQuery);
          })
          .take(20)
          .toList();
    } catch (e) {
      _setError(
        AppError(
          type: ErrorType.unknown,
          message: 'Search failed',
          details: e.toString(),
        ),
      );
      return [];
    }
  }

  // Add asset to portfolio with validation
  Future<bool> addAsset(String coinId, double quantity) async {
    if (quantity <= 0) {
      _setError(
        AppError(
          type: ErrorType.unknown,
          message: 'Quantity must be greater than zero',
        ),
      );
      return false;
    }

    return await _executeWithErrorHandling(() async {
          final coin = _coinsMap[coinId];
          if (coin == null) {
            throw AppError(
              type: ErrorType.unknown,
              message: 'Coin not found',
              details: 'Coin ID: $coinId',
            );
          }

          // Check if asset already exists
          final existingIndex = _portfolio.indexWhere(
            (asset) => asset.coinId == coinId,
          );

          if (existingIndex != -1) {
            // Update existing asset quantity
            final existingAsset = _portfolio[existingIndex];
            final updatedAsset = PortfolioAsset(
              coinId: existingAsset.coinId,
              coinName: existingAsset.coinName,
              coinSymbol: existingAsset.coinSymbol,
              quantity: existingAsset.quantity + quantity,
              currentPrice: existingAsset.currentPrice,
            );
            updatedAsset.updatePrice(existingAsset.currentPrice);
            _portfolio[existingIndex] = updatedAsset;
          } else {
            // Add new asset
            final newAsset = PortfolioAsset(
              coinId: coin.id,
              coinName: coin.name,
              coinSymbol: coin.symbol,
              quantity: quantity,
            );
            _portfolio.add(newAsset);
          }

          await _savePortfolioToStorage();
          await refreshPrices();
          return true;
        }) ??
        false;
  }

  // Remove asset from portfolio
  Future<void> removeAsset(int index) async {
    await _executeWithErrorHandling(() async {
      if (index < 0 || index >= _portfolio.length) {
        throw AppError(type: ErrorType.unknown, message: 'Invalid asset index');
      }

      _portfolio.removeAt(index);
      await _savePortfolioToStorage();
    });
  }

  // Refresh prices with intelligent retry
  Future<void> refreshPrices() async {
    if (_portfolio.isEmpty) return;

    _setPricesLoadingState(LoadingState.loading);

    try {
      await _refreshPricesWithRetry();
      _setPricesLoadingState(LoadingState.idle);
    } catch (e) {
      _setPricesLoadingState(LoadingState.error);
      _handleError(e);
    }
  }

  // Refresh prices with retry logic
  Future<void> _refreshPricesWithRetry() async {
    for (int attempt = 0; attempt <= maxRetries; attempt++) {
      try {
        final coinIds = _portfolio.map((asset) => asset.coinId).toList();
        final prices = await ApiService.fetchPrices(
          coinIds,
        ).timeout(const Duration(seconds: 20));

        for (int i = 0; i < _portfolio.length; i++) {
          final asset = _portfolio[i];
          final price = prices[asset.coinId] ?? 0.0;
          asset.updatePrice(price);
          _portfolio[i] = asset; // Trigger update
        }

        await _savePortfolioToStorage();
        _retryCount = 0; // Reset on success
        return;
      } on TimeoutException {
        if (attempt == maxRetries) {
          throw AppError(
            type: ErrorType.timeout,
            message: 'Price update timed out',
          );
        }
      } on SocketException {
        if (attempt == maxRetries) {
          throw AppError(
            type: ErrorType.network,
            message: 'Network error during price update',
          );
        }
      } catch (e) {
        if (attempt == maxRetries) {
          throw AppError(
            type: ErrorType.api,
            message: 'Failed to update prices',
            details: e.toString(),
          );
        }
      }

      // Wait before retry
      if (attempt < maxRetries) {
        await Future.delayed(retryDelay);
      }
    }
  }

  // Save portfolio to storage
  Future<void> _savePortfolioToStorage() async {
    try {
      await StorageService.savePortfolio(_portfolio);
    } catch (e) {
      throw AppError(
        type: ErrorType.storage,
        message: 'Failed to save portfolio',
        details: e.toString(),
      );
    }
  }

  // Start periodic price updates with error handling
  void _startPeriodicPriceUpdates() {
    _priceUpdateTimer?.cancel();
    _priceUpdateTimer = Timer.periodic(const Duration(minutes: 5), (timer) {
      if (_portfolio.isNotEmpty) {
        refreshPrices().catchError((e) {
          // Handle background update errors silently
          print('Background price update failed: $e');
        });
      }
    });
  }

  // Retry failed operations
  Future<void> retryLastOperation() async {
    if (_currentError.value == null) return;

    _clearError();

    switch (_currentError.value!.type) {
      case ErrorType.network:
      case ErrorType.api:
      case ErrorType.timeout:
        await initializeData();
        break;
      default:
        // For other errors, just clear the error
        break;
    }
  }

  // Generic error handling wrapper
  Future<T?> _executeWithErrorHandling<T>(
    Future<T> Function() operation,
  ) async {
    try {
      return await operation();
    } catch (e) {
      _handleError(e);
      return null;
    }
  }

  // Handle different types of errors
  void _handleError(dynamic error) {
    AppError appError;

    if (error is AppError) {
      appError = error;
    } else if (error is SocketException) {
      appError = AppError(
        type: ErrorType.network,
        message: 'Network connection failed',
        details: error.message,
      );
    } else if (error is TimeoutException) {
      appError = AppError(
        type: ErrorType.timeout,
        message: 'Operation timed out',
        details: error.message,
      );
    } else {
      appError = AppError(
        type: ErrorType.unknown,
        message: 'An unexpected error occurred',
        details: error.toString(),
      );
    }

    _setError(appError);
  }

  // Set loading state
  void _setLoadingState(LoadingState state) {
    _loadingState.value = state;
    if (state == LoadingState.idle) {
      _clearError();
    }
  }

  // Set prices loading state
  void _setPricesLoadingState(LoadingState state) {
    _pricesLoadingState.value = state;
  }

  // Set error
  void _setError(AppError error) {
    _currentError.value = error;
    _loadingState.value = LoadingState.error;
  }

  // Clear error
  void _clearError() {
    _currentError.value = null;
  }

  // Check if specific error type exists
  bool hasErrorType(ErrorType type) {
    return _currentError.value?.type == type;
  }

  // Get user-friendly error message
  String getUserFriendlyError() {
    final error = _currentError.value;
    if (error == null) return '';

    switch (error.type) {
      case ErrorType.network:
        return 'Please check your internet connection and try again.';
      case ErrorType.api:
        return 'Service temporarily unavailable. Please try again later.';
      case ErrorType.timeout:
        return 'Request timed out. Please try again.';
      case ErrorType.storage:
        return 'Storage error. Please restart the app.';
      default:
        return error.message;
    }
  }
}
