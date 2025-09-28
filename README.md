# CryptoFolio 📱

A beautiful and modern cryptocurrency portfolio tracker built with Flutter. Track your digital assets, monitor real-time prices, and manage your crypto investments with an elegant, user-friendly interface.

## ✨ Features

### 🎨 **Modern UI/UX**
- Beautiful gradient-based design with glassmorphic elements
- Smooth animations and micro-interactions
- Responsive layout optimized for mobile devices
- Haptic feedback for enhanced user experience

### 📊 **Portfolio Management**
- Add and remove cryptocurrency assets
- Real-time price tracking from CoinGecko API
- Automatic portfolio value calculations
- Persistent local storage for offline access

### 🔍 **Smart Search**
- Fast cryptocurrency search with autocomplete
- Search by coin name, symbol, or ID
- Optimized search results with debouncing

### 📈 **Real-time Updates**
- Automatic price updates every 5 minutes
- Pull-to-refresh for manual updates
- Loading states and error handling
- Offline support with cached data

### 🛡️ **Robust Error Handling**
- Network connectivity detection
- Retry mechanisms for failed requests
- User-friendly error messages
- Graceful degradation for offline use

## 📱 Screenshots

| Splash Screen | Empty Portfolio | Portfolio View | Add Asset |
|---------------|-----------------|----------------|-----------|
| Beautiful animated splash | Clean empty state | Asset tracking | Smart search |

## 🚀 Getting Started

### Prerequisites

- Flutter SDK (3.35.2)
- Dart SDK (>=3.9.0)
- Android Studio / VS Code
- Android device/emulator or iOS device/simulator

### Dependencies

```yaml
dependencies:
  flutter:
    sdk: flutter
  get: ^4.6.6              # State management
  http: ^1.1.0             # HTTP requests
  shared_preferences: ^2.2.2 # Local storage
  intl: ^0.18.1            # Internationalization
```

### Installation

1. **Clone the repository**
   ```bash
   git clone https://github.com/Ravi-kant-gupta/crypto-tracker.git
   cd cryptofolio
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Run the app**
   ```bash
   flutter run
   ```

## 🏗️ Project Structure

```
lib/
├── main.dart                    # App entry point
├── core/
│   ├── models/
│   │   └── models.dart          # Data models (CoinInfo, PortfolioAsset)
│   └── services/
│       ├── api_service.dart     # CoinGecko API integration
│       └── storage_service.dart # Local storage management
└── feature/
    ├── controller/
    │   └── controller.dart      # Portfolio state management
    ├── screens/
    │   ├── splash_screen.dart   # Animated splash screen
    │   └── portfolio_screen.dart # Main portfolio interface
    └── widgets/
        ├── add_asset_dialog.dart    # Asset addition dialog
        └── portfolio_item_card.dart # Portfolio asset card
```

## 🔧 Architecture

### **State Management**
- **GetX Controller**: Reactive state management with observables
- **Error Handling**: Comprehensive error types and retry mechanisms
- **Loading States**: Granular loading states for different operations

### **Data Layer**
- **API Service**: RESTful integration with CoinGecko API
- **Storage Service**: Local persistence with SharedPreferences
- **Models**: Type-safe data models with JSON serialization

### **UI Layer**
- **Responsive Design**: Adaptive layouts for different screen sizes
- **Animation System**: Custom animations with AnimationController
- **Theme System**: Consistent color scheme and typography

## 🌐 API Integration

The app uses the [CoinGecko API](https://www.coingecko.com/en/api) for cryptocurrency data:

### Endpoints Used:
- **`/coins/list`** - Fetches all available cryptocurrencies
- **`/simple/price`** - Gets real-time price data

### Rate Limiting:
- Implements intelligent retry mechanisms
- Respects API rate limits
- Caches data locally to reduce API calls

## 💾 Data Storage

### **Local Storage Strategy**:
- **Portfolio Data**: User's cryptocurrency holdings
- **Coins Cache**: Complete cryptocurrency list for offline search
- **Price Cache**: Latest price data for offline viewing

### **Storage Keys**:
```dart
static const String _portfolioKey = 'portfolio_assets';
static const String _coinsListKey = 'coins_list';
static const String _coinsMapKey = 'coins_map';
```

## 🎯 Key Components

### **PortfolioController**
The main state management class handling:
- Portfolio asset management
- API data fetching with retry logic
- Error handling and recovery
- Automatic price updates

### **Error Handling System**
```dart
enum ErrorType { network, api, storage, timeout, unknown }

class AppError {
  final ErrorType type;
  final String message;
  final String? details;
  final DateTime timestamp;
}
```

### **Loading States**
```dart
enum LoadingState { idle, loading, error }
```

## 🎨 UI Features

### **Animations**
- **Splash Screen**: Multi-layered animations with staggered timing
- **Portfolio Cards**: Smooth scale animations on interaction
- **Page Transitions**: Fluid navigation with custom transitions

### **Visual Elements**
- **Gradient Backgrounds**: Beautiful color gradients throughout
- **Glassmorphic Cards**: Modern frosted glass effect
- **Shadow System**: Consistent elevation and depth
- **Interactive Elements**: Responsive touch feedback

## 🔒 Error Handling

### **Network Errors**
```dart
// Automatic retry with exponential backoff
for (int attempt = 0; attempt <= maxRetries; attempt++) {
  try {
    await _fetchCoinsFromApi();
    return;
  } catch (e) {
    if (attempt < maxRetries) {
      await Future.delayed(retryDelay * (attempt + 1));
    }
  }
}
```

### **User-Friendly Messages**
- Network connectivity issues
- API service unavailability
- Local storage problems
- Timeout scenarios

---

*CryptoFolio - Your Digital Wealth Companion*