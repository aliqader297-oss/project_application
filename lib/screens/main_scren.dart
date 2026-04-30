import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/theme_providers.dart';
import '../providers/local_provider.dart'; 
import '../services/api_service.dart';
import '../models/move_model.dart';
import 'news_screen.dart'; 

class MainScreen extends StatefulWidget {
  const MainScreen({Key? key}) : super(key: key);

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  final ApiService _apiService = ApiService();
  
  List<Movie> _searchMoviesList = [];
  List<Movie> _popularMoviesList = [];
  
  bool _isLoadingSearch = false;
  bool _isLoadingPopular = true;

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  void _loadInitialData() async {
    _fetchPopularMovies();
    _searchMovies('Action'); 
  }

  void _fetchPopularMovies() async {
    try {
       final currentYear = DateTime.now().year.toString();
      
       final movies = await _apiService.fetchMovies(currentYear); 
      
      setState(() {
        _popularMoviesList = movies;
        _isLoadingPopular = false;
      });
    } catch (e) {
      setState(() => _isLoadingPopular = false);
    }
  }

  void _searchMovies(String query) async {
    if (query.isEmpty) return;
    setState(() => _isLoadingSearch = true);
    try {
      final movies = await _apiService.fetchMovies(query);
      setState(() => _searchMoviesList = movies);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      setState(() => _isLoadingSearch = false);
    }
  }

  @override
  Widget build(BuildContext context) {
     final isKurdish = Provider.of<LocaleProvider>(context).locale.languageCode == 'ckb';
    final themeProvider = Provider.of<ThemeProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(isKurdish ? 'فیلمە جیهانیەکان' : 'Movie Explorer'),
      ),
      
      // مێنیوی تەنیشت (Drawer)
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: BoxDecoration(color: Theme.of(context).colorScheme.primary),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  const Icon(Icons.movie_filter, size: 50, color: Colors.white),
                  const SizedBox(height: 10),
                  Text(
                    isKurdish ? 'ڕێکخستنەکان' : 'Settings',
                    style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
            ListTile(
              leading: const Icon(Icons.newspaper),
              title: Text(isKurdish ? 'هەواڵەکان' : 'News'),
              onTap: () {
                Navigator.pop(context); 
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const NewsScreen()),
                );
              },
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.language),
              title: Text(isKurdish ? 'گۆڕینی زمان (EN)' : 'Change Language (KU)'),
              onTap: () {
                Provider.of<LocaleProvider>(context, listen: false).toggleLanguage();
              },
            ),
            ListTile(
              leading: Icon(themeProvider.isDarkMode ? Icons.dark_mode : Icons.light_mode),
              title: Text(isKurdish ? 'مۆدی تاریک' : 'Dark Mode'),
              trailing: Switch(
                value: themeProvider.isDarkMode,
  onChanged: (value) {
                  themeProvider.toggleTheme(value);
                },
              ),
            ),
          ],
        ),
      ),
      
      // لێرەوە شاشەکە کراوە بە یەک پارچە بۆ سکڕۆڵکردن
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(), // جوانییەکی نەرم دەدات بە سکڕۆڵەکە
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: TextField(
                onSubmitted: _searchMovies,
                decoration: InputDecoration(
                  hintText: isKurdish ? 'گەڕان' : 'Search for a movie...',
                  prefixIcon: const Icon(Icons.search),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
            
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
              child: Text(
                isKurdish ? 'نوێترین فیلمەکان' : 'Latest Movies',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
            
            SizedBox(
              height: 200,
              child: _isLoadingPopular
                  ? const Center(child: CircularProgressIndicator())
                  : ListView.builder(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 8.0),
                      itemCount: _popularMoviesList.length,
                      itemBuilder: (context, index) {
                        final movie = _popularMoviesList[index];
                        return GestureDetector(
                          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => MovieDetailScreen(movie: movie))),
                          child: Container(
                            width: 130,
                            margin: const EdgeInsets.symmetric(horizontal: 8.0),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: (movie.poster.isNotEmpty && movie.poster.startsWith('http'))
                                  ? Image.network(movie.poster, fit: BoxFit.cover)
                                  : Container(color: Colors.grey[800], child: const Icon(Icons.movie, color: Colors.white54)),
                            ),
                          ),
                        );
                      },
                    ),
            ),
            
            const Divider(height: 30),
            
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12.0),
              child: Text(
                isKurdish ? 'ئەنجامەکان' : 'Results',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
            
            // ئەنجامەکان بە شێوەی گرید بێ ئەوەی سکڕۆڵی خۆیان هەبێت
            _isLoadingSearch
                ? const Padding(
                    padding: EdgeInsets.all(40.0),
                    child: Center(child: CircularProgressIndicator()),
                  )
                : _searchMoviesList.isEmpty
                    ? Padding(
                        padding: const EdgeInsets.all(40.0),
                        child: Center(child: Text(isKurdish ? 'هیچ فیلمێک نەدۆزرایەوە' : 'No movies found')),
                      )
                    : GridView.builder(
                        shrinkWrap: true,  
                        physics: const NeverScrollableScrollPhysics(), 
      
  padding: const EdgeInsets.all(12.0),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          childAspectRatio: 0.65,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                        ),
                        itemCount: _searchMoviesList.length,
                        itemBuilder: (context, index) {
                          final movie = _searchMoviesList[index];
                          return GestureDetector(
                            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => MovieDetailScreen(movie: movie))),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(16.0),
                              child: Stack(
                                fit: StackFit.expand,
                                children: [
                                  (movie.poster.isNotEmpty && movie.poster.startsWith('http'))
                                      ? Image.network(movie.poster, fit: BoxFit.cover)
                                      : Container(color: Colors.grey[800], child: const Icon(Icons.movie, color: Colors.white54)),
                                  Positioned(
                                    bottom: 0, left: 0, right: 0,
                                    child: Container(
                                      decoration: const BoxDecoration(
                                        gradient: LinearGradient(colors: [Colors.black, Colors.transparent], begin: Alignment.bottomCenter, end: Alignment.topCenter),
                                      ),
                                      padding: const EdgeInsets.all(12.0),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(movie.title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16), maxLines: 2, overflow: TextOverflow.ellipsis),
                                          Text(movie.year, style: const TextStyle(color: Colors.white70, fontSize: 13)),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
          ],
        ),
      ),
    );
  }
}

class MovieDetailScreen extends StatelessWidget {
  final Movie movie;
  const MovieDetailScreen({super.key, required this.movie});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(movie.title)),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 20),
            Hero(
              tag: movie.imdbId,
              child: Center(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: (movie.poster.isNotEmpty && movie.poster.startsWith('http'))
                      ? Image.network(movie.poster, height: 450, fit: BoxFit.cover)
                      : const Icon(Icons.movie, size: 200),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                children: [
                  Text(movie.title, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold), textAlign: TextAlign.center),
  const SizedBox(height: 12),
                  Chip(label: Text(movie.year, style: const TextStyle(fontSize: 18)), backgroundColor: Theme.of(context).colorScheme.primaryContainer),
                  const Divider(height: 40),
                  Text("IMDb ID: ${movie.imdbId}", style: const TextStyle(color: Colors.grey)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}