import 'package:flutter/material.dart';
import 'package:movie_explorer/models/movie_model.dart';
import 'package:provider/provider.dart';
import 'package:swipe_cards/swipe_cards.dart';
import 'package:movie_explorer/providers/movie_provider.dart';
import 'package:movie_explorer/providers/auth_provider.dart';
import 'package:movie_explorer/widgets/swipe_card.dart';
import 'package:movie_explorer/screens/watchlist_screen.dart';
import 'package:movie_explorer/screens/profile_screen.dart';
import 'package:movie_explorer/screens/favorites_screen.dart';
import 'package:google_fonts/google_fonts.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  // ignore: library_private_types_in_public_api
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late List<SwipeItem> _swipeItems = [];
  late MatchEngine _matchEngine;
  int _currentIndex = 0;
  bool _isInitialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (!_isInitialized) {
      final movieProvider = Provider.of<MovieProvider>(context, listen: false);

      // Only fetch movies if we haven't loaded them yet
      if (movieProvider.popularMovies.isEmpty && !movieProvider.isLoading) {
        movieProvider.fetchPopularMovies().then((_) {
          if (mounted) {
            setState(() {
              _initializeSwipeCards(movieProvider.popularMovies);
              _isInitialized = true;
            });
          }
        });
      } else if (movieProvider.popularMovies.isNotEmpty && !_isInitialized) {
        // If movies are already loaded, initialize swipe cards
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            setState(() {
              _initializeSwipeCards(movieProvider.popularMovies);
              _isInitialized = true;
            });
          }
        });
      }
    }
  }

  void _initializeSwipeCards(List<Movie> movies) {
    _swipeItems = movies.map((movie) {
      return SwipeItem(
        content: movie,
        likeAction: () {
          final authProvider =
              Provider.of<AuthProvider>(context, listen: false);
          final movieProvider =
              Provider.of<MovieProvider>(context, listen: false);
          movieProvider.addToWatchlist(movie, authProvider.user!.uid);

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              backgroundColor: Colors.transparent, // 👈 make transparent
              elevation: 0, // flat modern look
              content: Container(
                padding: const EdgeInsets.all(12),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Color(0xFFE60B09),
                      Color(0xFFE9D022),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.all(Radius.circular(12)),
                ),
                child: Text(
                  'Added  to  watchlist  !',
                  style: GoogleFonts.aclonica(
                    fontSize: 16,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          );
        },
        nopeAction: () {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              backgroundColor: Colors.transparent,
              elevation: 0,
              content: Container(
                padding: const EdgeInsets.all(12),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Color.fromARGB(255, 80, 40, 255), // red
                      Color.fromARGB(255, 208, 39, 255), // yellow
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.all(Radius.circular(12)),
                ),
                child: Text(
                  'Skipped  !',
                  style: GoogleFonts.aclonica(
                    fontSize: 16,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          );
        },
        superlikeAction: () {
          final authProvider =
              Provider.of<AuthProvider>(context, listen: false);
          final movieProvider =
              Provider.of<MovieProvider>(context, listen: false);
          movieProvider.addToFavorites(movie, authProvider.user!.uid);

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              backgroundColor: Colors.transparent,
              elevation: 0,
              content: Container(
                padding: const EdgeInsets.all(12),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Color(0xFFFF4979), // pink
                      Color.fromARGB(255, 133, 255, 190), // mint green
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.all(Radius.circular(12)),
                ),
                child: Text(
                  'Added  to  favorites  !',
                  style: GoogleFonts.aclonica(
                    fontSize: 16,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          );
        },
      );
    }).toList();

    _matchEngine = MatchEngine(swipeItems: _swipeItems);
  }

  @override
  Widget build(BuildContext context) {
    final movieProvider = Provider.of<MovieProvider>(context);

    final List<Widget> _screens = [
      _buildSwipeScreen(movieProvider),
      FavoritesScreen(),
      WatchlistScreen(),
      ProfileScreen(),
    ];

    return Scaffold(
      appBar: _currentIndex == 0 ? _buildAppBar() : null,
      body: _screens[_currentIndex],
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color.fromARGB(255, 230, 11, 9),
              Color.fromARGB(255, 45, 11, 9),
            ],
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
          ),
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) {
            setState(() {
              _currentIndex = index;
            });
          },
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home),
              label: 'Discover',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.favorite),
              label: 'Favorites',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.watch_later_outlined),
              label: 'Watchlist',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person),
              label: 'Profile',
            ),
          ],
          type: BottomNavigationBarType.fixed,
          backgroundColor:
              Colors.transparent, // 👈 transparent so gradient shows
          selectedItemColor:
              Color.fromARGB(255, 255, 255, 255), // yellow highlight
          unselectedItemColor: Colors.grey, // looks better on gradient
          elevation: 0, // flat modern look
        ),
      ),
    );
  }

  AppBar _buildAppBar() {
    return AppBar(
      title: Text(
        'Movinder',
        style: GoogleFonts.aclonica(
          fontSize: 30,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
      ),
      centerTitle: true,
      elevation: 0,
      actions: [
        IconButton(
          icon: const Icon(Icons.search, color: Colors.white),
          onPressed: () {},
        ),
      ],
      // Gradient background
      flexibleSpace: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color.fromARGB(255, 230, 11, 9),
              Color.fromARGB(255, 45, 11, 9),
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
      ),
    );
  }

  Widget _buildSwipeScreen(MovieProvider movieProvider) {
    if (movieProvider.isLoading && !_isInitialized) {
      return Center(child: CircularProgressIndicator());
    }

    if (movieProvider.popularMovies.isEmpty) {
      return Center(
        child: Text(
          'No movies found',
          style: TextStyle(color: Colors.white),
        ),
      );
    }

    if (_swipeItems.isEmpty) {
      return Center(child: CircularProgressIndicator());
    }

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Color.fromARGB(255, 45, 11, 9),
            Color.fromARGB(255, 0, 0, 0),
            Color.fromARGB(255, 45, 11, 9),
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: Column(
        children: [
          const SizedBox(height: 20),
          Text(
            'Swipe right to add to watchlist',
            style: GoogleFonts.aclonica(
              // 👈 use Google Font here too
              color: Colors.white,
              fontSize: 16,
            ),
          ),
          Text(
            'Swipe up to add to favorites',
            style: GoogleFonts.aclonica(
              color: Colors.white,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 20),
          Expanded(
            child: SwipeCards(
              matchEngine: _matchEngine,
              itemBuilder: (BuildContext context, int index) {
                return SwipeCard(movie: _swipeItems[index].content as Movie);
              },
              onStackFinished: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    backgroundColor: Colors.transparent,
                    elevation: 0,
                    content: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Color.fromARGB(255, 208, 112, 16),
                            Color.fromARGB(255, 192, 44, 42),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.all(Radius.circular(12)),
                      ),
                      child: Text(
                        'No more movies!',
                        style: GoogleFonts.aclonica(
                          fontSize: 16,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                );
              },
              upSwipeAllowed: true,
              fillSpace: true,
            ),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              ElevatedButton(
                onPressed: () {
                  _matchEngine.currentItem?.nope();
                },
                style: ElevatedButton.styleFrom(
                  shape: const CircleBorder(),
                  padding: const EdgeInsets.all(20),
                  backgroundColor: Colors.grey[800],
                ),
                child: const Icon(Icons.close, color: Colors.red),
              ),
              ElevatedButton(
                onPressed: () {
                  _matchEngine.currentItem?.superLike();
                },
                style: ElevatedButton.styleFrom(
                  shape: const CircleBorder(),
                  padding: const EdgeInsets.all(20),
                  backgroundColor: Colors.grey[800],
                ),
                child: const Icon(Icons.favorite, color: Colors.blue),
              ),
              ElevatedButton(
                onPressed: () {
                  _matchEngine.currentItem?.like();
                },
                style: ElevatedButton.styleFrom(
                  shape: const CircleBorder(),
                  padding: const EdgeInsets.all(20),
                  backgroundColor: Colors.grey[800],
                ),
                child: const Icon(Icons.check, color: Colors.green),
              ),
            ],
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}
