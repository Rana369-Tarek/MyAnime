import 'package:flutter/material.dart';
import 'package:myanime_1/models/anime.dart';
import 'package:myanime_1/services/anime_service.dart';
import 'package:myanime_1/exceptions/api_exception.dart';

class AnimeController extends ChangeNotifier {
  final List<Anime> animes = [];
  final List<Anime> searchResults = [];

  bool isInitialLoading = true;
  bool isLoadingMore = false;
  bool isRefreshing = false;
  bool hasMore = true;

  bool isSearching = false;
  bool isSearchLoadingMore = false;
  bool searchHasMore = false;

  String? initialError;
  String? searchError;

  String? _nextUrl;
  String? _searchNextUrl;

  String searchQuery = '';
  int searchTotalCount = 0;

  int _searchRequestId = 0;
  bool _disposed = false;

  bool get isSearchActive => searchQuery.isNotEmpty;

  void _notify() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  List<Anime> _uniqueAnimes(List<Anime> items) {
    final uniqueItems = <String, Anime>{};

    for (final anime in items) {
      uniqueItems.putIfAbsent(anime.id, () => anime);
    }

    return uniqueItems.values.toList();
  }

  Future<void> loadInitialData() async {
    if (!isInitialLoading && animes.isNotEmpty) return;

    isInitialLoading = true;
    initialError = null;
    _notify();

    try {
      final page = await AnimeService.fetchPage();

      if (_disposed) return;

      animes
        ..clear()
        ..addAll(_uniqueAnimes(page.animes));

      _nextUrl = page.nextUrl;
      hasMore = page.hasNextPage;
    } on ApiException catch (e) {
      if (_disposed) return;
      initialError = e.message;
    } finally {
      isInitialLoading = false;
      _notify();
    }
  }

  Future<String?> loadMore() async {
    if (isSearchActive) {
      return loadMoreSearchResults();
    }

    if (isLoadingMore ||
        isInitialLoading ||
        isRefreshing ||
        !hasMore ||
        _nextUrl == null) {
      return null;
    }

    isLoadingMore = true;
    _notify();

    try {
      final page = await AnimeService.fetchPage(
        nextUrl: _nextUrl,
      );

      if (_disposed) return null;

      final existingIds = animes.map((anime) => anime.id).toSet();

      for (final anime in page.animes) {
        if (existingIds.add(anime.id)) {
          animes.add(anime);
        }
      }

      _nextUrl = page.nextUrl;
      hasMore = page.hasNextPage;

      return null;
    } on ApiException catch (e) {
      return e.message;
    } finally {
      isLoadingMore = false;
      _notify();
    }
  }

  Future<void> search(String query) async {
    final normalizedQuery = query.trim();
    final requestId = ++_searchRequestId;

    searchQuery = normalizedQuery;
    searchResults.clear();
    _searchNextUrl = null;
    searchTotalCount = 0;
    searchError = null;
    searchHasMore = false;

    if (normalizedQuery.isEmpty) {
      isSearching = false;
      isSearchLoadingMore = false;
      _notify();
      return;
    }

    isSearching = true;
    _notify();

    try {
      final page = await AnimeService.fetchSearchPage(
        query: normalizedQuery,
      );

      if (_disposed || requestId != _searchRequestId) return;

      searchResults.addAll(_uniqueAnimes(page.animes));
      _searchNextUrl = page.nextUrl;
      searchTotalCount = page.totalCount;
      searchHasMore = page.hasNextPage;
    } on ApiException catch (e) {
      if (_disposed || requestId != _searchRequestId) return;
      searchError = e.message;
    } finally {
      if (!_disposed && requestId == _searchRequestId) {
        isSearching = false;
        _notify();
      }
    }
  }

  Future<String?> loadMoreSearchResults() async {
    if (isSearchLoadingMore ||
        isSearching ||
        !searchHasMore ||
        _searchNextUrl == null) {
      return null;
    }

    final requestId = _searchRequestId;

    isSearchLoadingMore = true;
    _notify();

    try {
      final page = await AnimeService.fetchSearchPage(
        query: searchQuery,
        nextUrl: _searchNextUrl,
      );

      if (_disposed || requestId != _searchRequestId) return null;

      final existingIds =
          searchResults.map((anime) => anime.id).toSet();

      for (final anime in page.animes) {
        if (existingIds.add(anime.id)) {
          searchResults.add(anime);
        }
      }

      _searchNextUrl = page.nextUrl;
      searchHasMore = page.hasNextPage;
      searchTotalCount = page.totalCount;

      return null;
    } on ApiException catch (e) {
      return e.message;
    } finally {
      if (!_disposed && requestId == _searchRequestId) {
        isSearchLoadingMore = false;
        _notify();
      }
    }
  }

  Future<void> refresh() async {
    if (isRefreshing || isInitialLoading) return;

    if (isSearchActive) {
      await search(searchQuery);
      return;
    }

    isRefreshing = true;
    _notify();

    try {
      final page = await AnimeService.fetchPage();

      if (_disposed) return;

      animes
        ..clear()
        ..addAll(_uniqueAnimes(page.animes));

      _nextUrl = page.nextUrl;
      hasMore = page.hasNextPage;
      initialError = null;
    } on ApiException catch (e) {
      if (_disposed) return;
      initialError = e.message;
    } finally {
      isRefreshing = false;
      _notify();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _searchRequestId++;
    super.dispose();
  }
}