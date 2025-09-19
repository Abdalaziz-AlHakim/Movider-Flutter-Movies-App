import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:movie_explorer/models/movie_model.dart';
import 'package:movie_explorer/services/movie_service.dart';
import 'package:movie_explorer/services/firestore_service.dart';
import 'package:movie_explorer/services/shared_prefs_service.dart';

class MovieProvider with ChangeNotifier {
  final MovieService _movieService = MovieService();
  final FirestoreService _firestoreService = FirestoreService();

  List<Movie> _popularMovies = [];
  List<Movie> _searchResults = [];
  List<Movie> _favorites = [];
  List<Movie> _watchlist = [];
  bool _isLoading = false;
  bool _hasLoaded = false;
  String? _error;
  String _searchQuery = '';
  bool _isInitialized = false;

  List<Movie> get popularMovies => _popularMovies;
  List<Movie> get searchResults => _searchResults;
  List<Movie> get favorites => _favorites;
  List<Movie> get watchlist => _watchlist;
  bool get isLoading => _isLoading;
  bool get hasLoaded => _hasLoaded;
  String? get error => _error;
  String get searchQuery => _searchQuery;
  bool get isInitialized => _isInitialized;

  MovieProvider() {
    _initializeProvider();
  }

  // Initialize provider without calling notifyListeners during construction
  Future<void> _initializeProvider() async {
    try {
      // Initialize shared preferences
      await SharedPrefsService.init();
      // Load local data
      await _loadLocalData();
      _isInitialized = true;

      // Schedule the notifyListeners call for the next frame
      WidgetsBinding.instance.addPostFrameCallback((_) {
        notifyListeners();
      });
    } catch (e) {
      debugPrint('Error initializing MovieProvider: $e');
      _error = e.toString();
      _isInitialized = true;

      // Schedule the notifyListeners call for the next frame
      WidgetsBinding.instance.addPostFrameCallback((_) {
        notifyListeners();
      });
    }
  }

  Future<void> _loadLocalData() async {
    try {
      // Load watchlist and favorites from local storage
      final localWatchlist = SharedPrefsService.getWatchlist();
      final localFavorites = SharedPrefsService.getFavorites();

      // Update the local state without notifying listeners yet
      // (this will be handled by the initialization method)

      // You might want to sync these with Firestore when user is logged in
      // For now, just store the IDs for checking later
    } catch (e) {
      debugPrint('Error loading local data: $e');
      // Don't throw here, let the app continue
    }
  }

  Future<void> fetchPopularMovies() async {
    if (_hasLoaded) return;

    try {
      _setLoading(true);

      _popularMovies = await _movieService.getPopularMovies();
      _hasLoaded = true;
      _error = null;

      _setLoading(false);
    } catch (e) {
      _setLoading(false);
      _setError(e.toString());
    }
  }

  Future<void> searchMovies(String query) async {
    if (query.trim().isEmpty) {
      clearSearch();
      return;
    }

    try {
      _setLoading(true);
      _searchQuery = query;
      _error = null;

      _searchResults = await _movieService.searchMovies(query);

      _setLoading(false);
    } catch (e) {
      _setLoading(false);
      _setError(e.toString());
    }
  }

  Future<void> addToFavorites(Movie movie, String userId) async {
    try {
      // Optimistically update the UI first
      _updateMovieFavoriteStatus(movie.id, true);

      await _firestoreService.addToFavorites(userId, movie);

      // Update local storage
      final favorites = SharedPrefsService.getFavorites();
      favorites.add(movie.id.toString());
      await SharedPrefsService.saveFavorites(favorites);
    } catch (e) {
      // Revert the optimistic update on error
      _updateMovieFavoriteStatus(movie.id, false);
      _setError('Failed to add to favorites: ${e.toString()}');
    }
  }

  Future<void> removeFromFavorites(int movieId, String userId) async {
    try {
      // Optimistically update the UI first
      _updateMovieFavoriteStatus(movieId, false);

      await _firestoreService.removeFromFavorites(userId, movieId);

      // Update local storage
      final favorites = SharedPrefsService.getFavorites();
      favorites.remove(movieId.toString());
      await SharedPrefsService.saveFavorites(favorites);
    } catch (e) {
      // Revert the optimistic update on error
      _updateMovieFavoriteStatus(movieId, true);
      _setError('Failed to remove from favorites: ${e.toString()}');
    }
  }

  Future<void> addToWatchlist(Movie movie, String userId) async {
    try {
      // Optimistically update the UI first
      _updateMovieWatchlistStatus(movie.id, true);

      await _firestoreService.addToWatchlist(userId, movie);

      // Update local storage
      final watchlist = SharedPrefsService.getWatchlist();
      watchlist.add(movie.id.toString());
      await SharedPrefsService.saveWatchlist(watchlist);
    } catch (e) {
      // Revert the optimistic update on error
      _updateMovieWatchlistStatus(movie.id, false);
      _setError('Failed to add to watchlist: ${e.toString()}');
    }
  }

  Future<void> removeFromWatchlist(int movieId, String userId) async {
    try {
      // Optimistically update the UI first
      _updateMovieWatchlistStatus(movieId, false);

      await _firestoreService.removeFromWatchlist(userId, movieId);

      // Update local storage
      final watchlist = SharedPrefsService.getWatchlist();
      watchlist.remove(movieId.toString());
      await SharedPrefsService.saveWatchlist(watchlist);
    } catch (e) {
      // Revert the optimistic update on error
      _updateMovieWatchlistStatus(movieId, true);
      _setError('Failed to remove from watchlist: ${e.toString()}');
    }
  }

  // Helper method to update movie favorite status
  void _updateMovieFavoriteStatus(int movieId, bool isFavorite) {
    _popularMovies = _popularMovies.map((movie) {
      if (movie.id == movieId) {
        return Movie(
          id: movie.id,
          title: movie.title,
          overview: movie.overview,
          posterPath: movie.posterPath,
          voteAverage: movie.voteAverage,
          releaseDate: movie.releaseDate,
          genreIds: movie.genreIds,
          isFavorite: isFavorite,
          isInWatchlist: movie.isInWatchlist,
        );
      }
      return movie;
    }).toList();

    _searchResults = _searchResults.map((movie) {
      if (movie.id == movieId) {
        return Movie(
          id: movie.id,
          title: movie.title,
          overview: movie.overview,
          posterPath: movie.posterPath,
          voteAverage: movie.voteAverage,
          releaseDate: movie.releaseDate,
          genreIds: movie.genreIds,
          isFavorite: isFavorite,
          isInWatchlist: movie.isInWatchlist,
        );
      }
      return movie;
    }).toList();

    notifyListeners();
  }

  // Helper method to update movie watchlist status
  void _updateMovieWatchlistStatus(int movieId, bool isInWatchlist) {
    _popularMovies = _popularMovies.map((movie) {
      if (movie.id == movieId) {
        return Movie(
          id: movie.id,
          title: movie.title,
          overview: movie.overview,
          posterPath: movie.posterPath,
          voteAverage: movie.voteAverage,
          releaseDate: movie.releaseDate,
          genreIds: movie.genreIds,
          isFavorite: movie.isFavorite,
          isInWatchlist: isInWatchlist,
        );
      }
      return movie;
    }).toList();

    _searchResults = _searchResults.map((movie) {
      if (movie.id == movieId) {
        return Movie(
          id: movie.id,
          title: movie.title,
          overview: movie.overview,
          posterPath: movie.posterPath,
          voteAverage: movie.voteAverage,
          releaseDate: movie.releaseDate,
          genreIds: movie.genreIds,
          isFavorite: movie.isFavorite,
          isInWatchlist: isInWatchlist,
        );
      }
      return movie;
    }).toList();

    notifyListeners();
  }

  // Safe methods to update state
  void _setLoading(bool loading) {
    if (_isLoading != loading) {
      _isLoading = loading;
      //notifyListeners();
    }
  }

  void _setError(String? error) {
    if (_error != error) {
      _error = error;
      notifyListeners();
    }
  }

  Stream<List<Movie>> getFavorites(String userId) {
    return _firestoreService.getFavorites(userId);
  }

  Stream<List<Movie>> getWatchlist(String userId) {
    return _firestoreService.getWatchlist(userId);
  }

  void clearError() {
    _setError(null);
  }

  void clearSearch() {
    if (_searchResults.isNotEmpty || _searchQuery.isNotEmpty) {
      _searchResults.clear();
      _searchQuery = '';
      notifyListeners();
    }
  }

  // Helper method to check if a movie is in favorites
  bool isMovieInFavorites(int movieId) {
    final localFavorites = SharedPrefsService.getFavorites();
    return localFavorites.contains(movieId.toString()) ||
        _favorites.any((movie) => movie.id == movieId);
  }

  // Helper method to check if a movie is in watchlist
  bool isMovieInWatchlist(int movieId) {
    final localWatchlist = SharedPrefsService.getWatchlist();
    return localWatchlist.contains(movieId.toString()) ||
        _watchlist.any((movie) => movie.id == movieId);
  }

  @override
  void dispose() {
    // Clean up any resources if needed
    super.dispose();
  }
}
