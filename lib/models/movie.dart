class Movie {
  int? id;
  String title; // Film adı
  String genre; // Filmin türü
  int isWatched; // İzlendi mi? (0: Hayır, 1: Evet)
  double rating; // Verilen puan (0.0 ile 5.0 arası)
  String review; // Kişisel yorum
  int isFavorite; // Favori mi? (0: Hayır, 1: Evet)

  Movie({
    this.id,
    required this.title,
    required this.genre,
    this.isWatched = 0,
    this.rating = 0.0,
    this.review = '',
    this.isFavorite = 0,
  });

  // Veritabanına kaydetmek için objeyi Map (sözlük) yapısına çeviriyoruz
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'genre': genre,
      'is_watched': isWatched,
      'rating': rating,
      'review': review,
      'is_favorite': isFavorite,
    };
  }

  // Veritabanından gelen Map (sözlük) verisini Movie objesine dönüştürüyoruz
  factory Movie.fromMap(Map<String, dynamic> map) {
    return Movie(
      id: map['id'],
      title: map['title'],
      genre: map['genre'],
      isWatched: map['is_watched'],
      rating: map['rating'],
      review: map['review'],
      isFavorite: map['is_favorite'] ?? 0,
    );
  }
}
