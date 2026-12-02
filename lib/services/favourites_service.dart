import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:myanime_1/models/anime.dart';
import 'package:myanime_1/services/api_client.dart';
import 'package:myanime_1/services/auth_service.dart';
import 'package:myanime_1/exceptions/api_exception.dart';

class FavouritesService extends ChangeNotifier {
  FavouritesService._();

  static final FavouritesService instance = FavouritesService._();

  final Dio _dio = ApiClient.instance.dio;

  String get _storageKey {
    final username = AuthService.instance.currentUsername;

    if (username == null) {
      throw StateError('No authenticated user.');
    }

    return 'favourites_$username';
  }

  Future<Set<String>> getFavouriteIds() async {
    final preferences = await SharedPreferences.getInstance();

    final ids = preferences.getStringList(_storageKey) ?? [];

    return ids.toSet();
  }

  Future<bool> isFavourite(String animeId) async {
    final ids = await getFavouriteIds();

    return ids.contains(animeId);
  }

  Future<void> addFavourite(String animeId) async {
    final ids = await getFavouriteIds();

    if (!ids.add(animeId)) return;

    await _saveIds(ids);
    notifyListeners();
  }

  Future<void> removeFavourite(String animeId) async {
    final ids = await getFavouriteIds();

    if (!ids.remove(animeId)) return;

    await _saveIds(ids);
    notifyListeners();
  }

  Future<void> toggleFavourite(String animeId) async {
    final ids = await getFavouriteIds();

    if (ids.contains(animeId)) {
      ids.remove(animeId);
    } else {
      ids.add(animeId);
    }

    await _saveIds(ids);
    notifyListeners();
  }

  Future<void> _saveIds(Set<String> ids) async {
    final preferences = await SharedPreferences.getInstance();

    await preferences.setStringList(
      _storageKey,
      ids.toList(),
    );
  }

  Future<List<Anime>> fetchFavourites() async {
    final ids = await getFavouriteIds();

    if (ids.isEmpty) return [];

    try {
      final response = await _dio.get(
        'anime',
        queryParameters: {
          'filter[id]': ids.join(','),
          'fields[anime]':
              'canonicalTitle,description,averageRating,episodeCount,posterImage',
        },
      );

      final data = response.data;

      if (data is! Map || data['data'] is! List) {
        throw const ApiException(
          'Invalid favourites data received from the server.',
        );
      }

      final List<Anime> animes = [];

      for (final item in data['data']) {
        if (item is! Map) continue;

        try {
          animes.add(
            Anime.fromJson(
              Map<String, dynamic>.from(item),
            ),
          );
        } catch (_) {
          continue;
        }
      }

      return animes;
    } on DioException catch (exception) {
      throw ApiException.fromDioException(exception);
    } on ApiException {
      rethrow;
    } catch (_) {
      throw const ApiException(
        'Failed to load favourites.',
      );
    }
  }

  Future<void> clearFavourites() async {
    final preferences = await SharedPreferences.getInstance();

    await preferences.remove(_storageKey);

    notifyListeners();
  }
}