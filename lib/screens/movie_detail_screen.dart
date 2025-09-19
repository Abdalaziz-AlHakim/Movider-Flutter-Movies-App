import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:movie_explorer/models/movie_model.dart';
import 'package:movie_explorer/providers/movie_provider.dart';
import 'package:movie_explorer/providers/auth_provider.dart';

class MovieDetailScreen extends StatelessWidget {
  final Movie movie;

  const MovieDetailScreen({Key? key, required this.movie}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final movieProvider = Provider.of<MovieProvider>(context);
    final authProvider = Provider.of<AuthProvider>(context);

    return Scaffold(
      backgroundColor: Colors.grey[900],
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 300,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                movie.title,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              background: CachedNetworkImage(
                imageUrl: movie.backdropUrl,
                fit: BoxFit.cover,
                placeholder: (context, url) => Container(
                  color: Colors.grey[800],
                  child: Center(child: CircularProgressIndicator()),
                ),
                errorWidget: (context, url, error) => Container(
                  color: Colors.grey[800],
                  child: Icon(Icons.error, color: Colors.white),
                ),
              ),
            ),
            actions: [
              IconButton(
                icon: Icon(
                  movie.isFavorite ? Icons.favorite : Icons.favorite_border,
                  color: Colors.red,
                ),
                onPressed: () {
                  if (movie.isFavorite) {
                    movieProvider.removeFromFavorites(
                      movie.id,
                      authProvider.user!.uid,
                    );
                  } else {
                    movieProvider.addToFavorites(movie, authProvider.user!.uid);
                  }
                },
              ),
              IconButton(
                icon: Icon(
                  movie.isInWatchlist ? Icons.bookmark : Icons.bookmark_border,
                  color: Colors.amber,
                ),
                onPressed: () {
                  if (movie.isInWatchlist) {
                    movieProvider.removeFromWatchlist(
                      movie.id,
                      authProvider.user!.uid,
                    );
                  } else {
                    movieProvider.addToWatchlist(movie, authProvider.user!.uid);
                  }
                },
              ),
            ],
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.star, color: Colors.amber, size: 20),
                      SizedBox(width: 4),
                      Text(
                        movie.voteAverage.toStringAsFixed(1),
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(width: 16),
                      Icon(
                        Icons.calendar_today,
                        color: Colors.white70,
                        size: 20,
                      ),
                      SizedBox(width: 4),
                      Text(
                        '${movie.releaseDate.year}',
                        style: TextStyle(color: Colors.white, fontSize: 18),
                      ),
                    ],
                  ),
                  SizedBox(height: 16),
                  Text(
                    'Overview',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    movie.overview,
                    style: TextStyle(color: Colors.white70, fontSize: 16),
                  ),
                  SizedBox(height: 20),
                  // You can add more details here like:
                  // - Cast information
                  // - Similar movies
                  // - Reviews
                  // - Trailers
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
