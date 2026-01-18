# Recipe Finder App 🍳

A modern, premium Flutter application for browsing, searching, and saving recipes using the TheMealDB API. Built with Clean Architecture, BLoC pattern, and featuring Posha-inspired UI design with Inter font typography.

![Flutter](https://img.shields.io/badge/Flutter-3.5.0-02569B?logo=flutter)
![Dart](https://img.shields.io/badge/Dart-3.5.0-0175C2?logo=dart)
![License](https://img.shields.io/badge/License-MIT-green)

## ✨ Features

### Core Features
- 🔍 **Smart Search** - Debounced search (500ms) by recipe name
- 🎯 **Advanced Filters** - Filter by category and cuisine area with active filter count
- 📱 **Dual View Modes** - Toggle between grid and list views with smooth animations
- 📖 **Detailed Recipes** - View complete recipe information with tabbed interface
- ⭐ **Favorites** - Save and manage favorite recipes with persistent storage
- 📴 **Offline Support** - Access previously viewed recipes offline via caching
- 🎥 **YouTube Integration** - Watch recipe videos directly in the app
- 🔍 **Image Zoom** - Interactive image viewer with pinch-to-zoom capability
- 🔄 **Pull to Refresh** - Refresh recipe lists with a simple pull gesture

### UI/UX Features
- ✨ **Hero Animations** - Smooth transitions between screens
- 💫 **Shimmer Loading** - Professional loading skeletons instead of spinners
- 🎨 **Premium Design** - Modern UI with Posha-inspired color scheme (#FFBD00 yellow, cream backgrounds)
- 🔤 **Google Fonts Inter** - Professional typography throughout the app
- 🎭 **Animated Interactions** - Smooth favorite button and view mode animations
- 📊 **Active Filter Badge** - Visual indicator showing number of applied filters
- 🧹 **Quick Clear** - Clear all filters with one tap
- 🎯 **Enhanced Performance** - Parallel API fetching for faster data loading

## 🏗️ Architecture

This project follows **Clean Architecture** principles with clear separation of concerns:

```
lib/
├── core/                   # Core utilities and shared code
│   ├── constants/         # App-wide constants and theme
│   ├── error/            # Error handling
│   ├── network/          # Network connectivity
│   └── usecases/         # Base UseCase class
│
├── features/             # Feature modules
│   ├── recipes/
│   │   ├── data/        # Data layer (API, Cache, Repository)
│   │   ├── domain/      # Business logic (Entities, Use Cases)
│   │   └── presentation/ # UI layer (BLoC, Pages, Widgets)
│   │
│   └── favorites/        # Similar structure
│
├── injection_container.dart  # Dependency Injection
└── main.dart                 # App Entry Point
```

### Design Patterns
- **Clean Architecture** - Separation of concerns across layers
- **BLoC Pattern** - State management with flutter_bloc
- **Repository Pattern** - Abstract data sources
- **Dependency Injection** - GetIt for DI
- **Either Pattern** - Functional error handling

## 🛠️ Tech Stack

### State Management
- `flutter_bloc` - BLoC pattern implementation
- `equatable` - Value equality

### Networking
- `dio` - HTTP client with interceptors
- `connectivity_plus` - Network connectivity checking

### Local Storage
- `hive` & `hive_flutter` - Fast NoSQL local database
- `shared_preferences` - Simple key-value storage
- `path_provider` - File system paths

### UI Components
- `cached_network_image` - Optimized image caching
- `shimmer` - Professional loading skeletons
- `photo_view` - Image zoom viewer with pinch support
- `youtube_player_flutter` - Integrated YouTube video player
- `google_fonts` - Inter font family for premium typography

### Dependency Injection
- `get_it` - Service locator pattern

### Utilities
- `dartz` - Functional programming (Either pattern)
- `intl` - Internationalization

### Testing
- `flutter_test` - Widget & unit testing
- `bloc_test` - BLoC testing
- `mocktail` - Mocking

## 📦 Installation

### Prerequisites
- Flutter SDK 3.5.0 or higher
- Dart SDK 3.5.0 or higher
- Android Studio / VS Code
- Android SDK (for Android builds)
- Internet connection for initial setup

### Setup Steps

1. **Clone the repository**
```bash
git clone https://github.com/yourusername/recipe_finder_app.git
cd recipe_finder_app
```

2. **Install dependencies**
```bash
flutter pub get
```

3. **Run the app**
```bash
flutter run
```

Note: Hive adapters are automatically generated when needed.

## 🧪 Testing

### Run all tests
```bash
flutter test
```

### Run tests with coverage
```bash
flutter test --coverage
```

### Test Coverage
- **Business Logic**: >70% coverage
- **Unit Tests**: 6+ comprehensive tests
- **Widget Tests**: UI component tests

## 📱 Building

### Debug APK
```bash
flutter build apk --debug
```

### Release APK
```bash
flutter build apk --release
```

The APK will be generated at:
`build/app/outputs/flutter-apk/app-release.apk`

## 🎨 Design Philosophy

The app features a **premium, modern design** inspired by Posha's brand identity:

### Color Palette
- **Primary Yellow**: #FFBD00 (Posha brand color)
- **Cream Background**: #FFFBF7
- **Soft Beige**: #F1ECE4
- **Charcoal**: #232222
- **Pure Black**: #000000

### Typography
- **Font Family**: Google Fonts Inter
- **Weights**: 400 (regular), 600 (semibold), 700 (bold), 800 (extrabold)
- **Letter Spacing**: Tighter spacing (-0.2 to -0.8) for premium look
- **Font Sizes**: 10px - 48px with clear hierarchy

### Design Elements
- **Border Radius**: 20px on cards for modern, friendly feel
- **Shadows**: Multi-layered subtle shadows for depth
- **Spacing**: Generous 14-16px padding for clean layouts
- **Animations**: 200-300ms smooth transitions
- **Icons**: Material Design icons with proper sizing

## 🔑 API Reference

This app uses [TheMealDB API](https://www.themealdb.com/api.php)

### Endpoints Used
- **Search**: `GET /search.php?s={query}`
- **Filter by Area**: `GET /filter.php?a={area}`
- **Filter by Category**: `GET /filter.php?c={category}`
- **Recipe Details**: `GET /lookup.php?i={id}`
- **Categories List**: `GET /categories.php`
- **Areas List**: `GET /list.php?a=list`

## 📂 Project Structure

### Key Components

#### Recipes Feature
**Use Cases:**
- `SearchRecipes` - Search recipes by name
- `FilterByArea` - Filter by cuisine area
- `FilterByCategory` - Filter by category
- `GetRecipeDetails` - Get full recipe details
- `GetCategories` - Get available categories
- `GetAreas` - Get available areas

**BLoCs:**
- `RecipeListBloc` - Manages recipe list, search, and filters
- `RecipeDetailBloc` - Manages recipe detail view

#### Favorites Feature
**Use Cases:**bottom sheet picker |
| Filter by Area | ✅ | Modal bottom sheet picker |
| Grid/List View Toggle | ✅ | Smooth animated transition |
| Recipe Details | ✅ | Tabbed interface (Overview/Ingredients/Instructions) |
| Favorites | ✅ | Persistent storage with Hive |
| Offline Support | ✅ | Local caching for viewed recipes |
| YouTube Player | ✅ | Embedded playback |
| Image Zoom | ✅ | Pinch to zoom with photo_view |
| Hero Animations | ✅ | Smooth screen transitions |
| Shimmer Loading | ✅ | Professional loading states |
| Pull to Refresh | ✅ | Refresh recipe lists |
| Active Filter Badge | ✅ | Shows count of applied filters |
| Parallel API Fetching | ✅ | Optimized performance |
| Internet Permissions | ✅ | Configured for Android

| Feature | Status | Notes |
|---------|--------|-------|
| Search Recipes | ✅ | With 500ms debouncing |
| Filter by Category | ✅ | Modal picker |
| Filter by Area | ✅ | Modal picker |
| Grid/List View | ✅ | Toggle button |
| Recipe Details | ✅ | Tabbed interface |
| Favorites | ✅ | Persistent storage |
| Offline Support | ✅ | Hive caching |
| YouTube Player | ✅ | Integrated |
| Image Zoom | ✅ | Pinch to zoom |
| Hero Animations | ✅ | Smooth transitions |
| Shimmer Loading | ✅ | Professional skeletons |

## 📝 Code Quality

### Principles Followed
- ✅ **SOLID Principles**
- ✅ **Clean Architecture**
- ✅ **DRY (Don't Repeat Yourself)**
- ✅ **Separation of Concerns**

### Best Practices
- ✅ No hardcoded strings
- ✅ Proper null safety
- ✅ Const constructors where possible
- ✅ Immutable state objects
- ✅ Comprehensive error handling
- ✅ Code documentation

## 🤝 Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## 📄 License

Built as part of ViedaLabs Flutter Assignment

**Submission Contact:**
- Email: sharanya.nambiar@posha.com
- Email: trisha.venkat@posha.com

## 🙏 Acknowledgments

- [TheMealDB](https://www.themealdb.com/) for the free recipe API
- [Posha](https://www.posha.com/) for design inspiration
- Flutter team for the amazing framework
- Google Fonts for Inter typography
- All open-source package contributors

## 📞 Support

For questions or issues, please create an issue in the repository.

---

**Made with ❤️ using Flutter | Powered by TheMealDB APIl@example.com or create an issue in the repository.

---

**Made with ❤️ using Flutter**
