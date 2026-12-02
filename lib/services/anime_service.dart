import 'package:dio/dio.dart';
import 'package:myanime_1/models/anime.dart';
import 'package:myanime_1/services/api_client.dart';
import 'package:myanime_1/exceptions/api_exception.dart';

class AnimePage {
  final List<Anime> animes;
  final String? nextUrl;
  final int totalCount;

  const AnimePage({
    required this.animes,
    required this.nextUrl,
    this.totalCount = 0,
  });

  bool get hasNextPage => nextUrl != null;
}

class AnimeService {
  static final Dio _dio = ApiClient.instance.dio;

  static const int pageSize = 20;
  static const int searchPageSize = 5;

  static const String animeFields =
      'canonicalTitle,description,averageRating,episodeCount,posterImage';

  static Future<AnimePage> fetchPage({String? nextUrl, int offset = 0}) async {
    return _requestPage(nextUrl: nextUrl, offset: offset, limit: pageSize);
  }

  static Future<AnimePage> fetchSearchPage({
    required String query,
    String? nextUrl,
  }) async {
    return _requestPage(nextUrl: nextUrl, query: query, limit: searchPageSize);
  }

  static Future<AnimePage> _requestPage({
    String? nextUrl,
    String? query,
    int offset = 0,
    required int limit,
  }) async {
    try {
      final Response response;

      if (nextUrl != null) {
        response = await _dio.getUri(Uri.parse(nextUrl));
      } else {
        final queryParameters = <String, dynamic>{
          'page[limit]': limit,
          'page[offset]': offset,
          'fields[anime]': animeFields,
        };

        if (query != null && query.trim().isNotEmpty) {
          queryParameters['filter[text]'] = query.trim();
        }

        response = await _dio.get('anime', queryParameters: queryParameters);
      }

      final responseData = response.data;

      if (responseData is! Map) {
        throw const ApiException('Invalid response received from the server.');
      }

      final rawData = responseData['data'];

      if (rawData is! List) {
        throw const ApiException(
          'Invalid anime data received from the server.',
        );
      }

      final List<Anime> animes = [];

      for (final item in rawData) {
        if (item is Map) {
          try {
            animes.add(Anime.fromJson(Map<String, dynamic>.from(item)));
          } catch (_) {
            continue;
          }
        }
      }

      final links = responseData['links'];
      final next = links is Map ? links['next']?.toString() : null;

      final meta = responseData['meta'];
      final count = meta is Map ? meta['count'] : null;

      return AnimePage(
        animes: animes,
        nextUrl: next == null || next.isEmpty ? null : next,
        totalCount: count is num ? count.toInt() : 0,
      );
    } on DioException catch (exception) {
      throw ApiException.fromDioException(exception);
    } on ApiException {
      rethrow;
    } catch (_) {
      throw const ApiException('Failed to read data from the server.');
    }
  }

  static Future<List<Anime>> getAllData({int offset = 0}) async {
    final page = await fetchPage(offset: offset);

    return page.animes;
  }
}
