class Movie {
  final String title;
  final String year;
  final String imdbId;
  final String poster;

  Movie({
    required this.title,
    required this.year,
    required this.imdbId,
    required this.poster,
  });

  factory Movie.fromJson(Map<String, dynamic> json) {
    // هێنانی ناوی فیلمەکە
    String parsedTitle = json['originalTitle'] ?? 
                         json['primaryTitle'] ?? 
                         json['title'] ?? 
                         'Unknown Title';

     String parsedYear = json['releaseYear']?['year']?.toString() ?? 
                        json['startYear']?.toString() ?? 
                        json['year']?.toString() ?? 
                        'Unknown Year';

     String parsedPoster = json['primaryImage']?['url'] ?? 
                          json['image'] ?? 
                          json['poster'] ?? 
                          '';

    return Movie(
      title: parsedTitle,
      year: parsedYear,
      imdbId: json['id'] ?? json['imdbID'] ?? '',
      poster: parsedPoster,
    );
  }
}