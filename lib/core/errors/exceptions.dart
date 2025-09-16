class CacheException implements Exception {
  final String message;
  CacheException([this.message = 'Error de caché']);

  @override
  String toString() => message;
}
