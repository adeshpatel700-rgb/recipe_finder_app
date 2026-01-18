class AppConstants {
  // API
  static const String baseUrl = 'https://www.themealdb.com/api/json/v1/1';
  static const int connectionTimeout = 30000;
  static const int receiveTimeout = 30000;
  
  // Search
  static const int searchDebounceMilliseconds = 500;
  
  // Storage
  static const String favoritesBoxName = 'favorites';
  static const String recipeCacheBoxName = 'recipe_cache';
  static const String settingsBoxName = 'settings';
  
  // Keys
  static const String viewModeKey = 'view_mode';
  
  // Pagination
  static const int itemsPerPage = 20;
}
