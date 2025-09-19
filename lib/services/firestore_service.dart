import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:movie_explorer/models/movie_model.dart';

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Add movie to user's favorites
  Future<void> addToFavorites(String userId, Movie movie) async {
    await _firestore
        .collection('users')
        .doc(userId)
        .collection('favorites')
        .doc(movie.id.toString())
        .set(movie.toJson());
  }

  // Remove movie from user's favorites
  Future<void> removeFromFavorites(String userId, int movieId) async {
    await _firestore
        .collection('users')
        .doc(userId)
        .collection('favorites')
        .doc(movieId.toString())
        .delete();
  }

  // Get user's favorites
  Stream<List<Movie>> getFavorites(String userId) {
    return _firestore
        .collection('users')
        .doc(userId)
        .collection('favorites')
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => Movie.fromJson(doc.data())).toList());
  }

  // Add movie to user's watchlist
  Future<void> addToWatchlist(String userId, Movie movie) async {
    await _firestore
        .collection('users')
        .doc(userId)
        .collection('watchlist')
        .doc(movie.id.toString())
        .set(movie.toJson());
  }

  // Remove movie from user's watchlist
  Future<void> removeFromWatchlist(String userId, int movieId) async {
    await _firestore
        .collection('users')
        .doc(userId)
        .collection('watchlist')
        .doc(movieId.toString())
        .delete();
  }

  // Get user's watchlist
  Stream<List<Movie>> getWatchlist(String userId) {
    return _firestore
        .collection('users')
        .doc(userId)
        .collection('watchlist')
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => Movie.fromJson(doc.data())).toList());
  }

  // Check if movie is in user's favorites
  Future<bool> isMovieInFavorites(String userId, int movieId) async {
    final doc = await _firestore
        .collection('users')
        .doc(userId)
        .collection('favorites')
        .doc(movieId.toString())
        .get();
    return doc.exists;
  }

  // Check if movie is in user's watchlist
  Future<bool> isMovieInWatchlist(String userId, int movieId) async {
    final doc = await _firestore
        .collection('users')
        .doc(userId)
        .collection('watchlist')
        .doc(movieId.toString())
        .get();
    return doc.exists;
  }
}
