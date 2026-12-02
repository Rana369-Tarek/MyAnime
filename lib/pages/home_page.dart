import 'dart:async';
import 'package:flutter/material.dart';
import 'package:myanime_1/controllers/anime_controller.dart';
import 'package:myanime_1/models/anime.dart';
import 'package:myanime_1/widgets/anime_card.dart';
import 'package:myanime_1/widgets/app_drawer.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _controller = AnimeController();
  final _scrollController = ScrollController();
  final _searchController = TextEditingController();
  Timer? _debounceTimer;

  @override
  void initState() {
    super.initState();
    debugPrint('Home: initState');
    _controller.addListener(_onControllerUpdate);
    _scrollController.addListener(_onScroll);
    _controller.loadInitialData();
  }

  void _onControllerUpdate() {
    if (mounted) setState(() {});
  }

  void _onSearchChanged(String value) {
    _debounceTimer?.cancel();
    final query = value.trim();

    if (query.isEmpty) {
      _controller.search('');
    } else {
      _debounceTimer = Timer(
        const Duration(milliseconds: 500),
        () => _controller.search(query),
      );
    }
  }

  void _onScroll() {
    if (_scrollController.hasClients &&
        _scrollController.position.extentAfter < 500) {
      _loadMore();
    }
  }

  Future<void> _loadMore() async {
    final error = await _controller.loadMore();
    if (!mounted || error == null) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(error),
        action: SnackBarAction(label: 'Retry', onPressed: _loadMore),
      ),
    );
  }

  Future<void> _refresh() => _controller.refresh();

  Widget _buildSearchField() {
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: _searchController,
      builder: (context, value, child) => TextField(
        controller: _searchController,
        onChanged: _onSearchChanged,
        style: const TextStyle(color: Colors.white, fontSize: 14),
        decoration: InputDecoration(
          hintText: 'Find your next anime...',
          prefixIcon: const Icon(Icons.search),
          suffixIcon: value.text.isEmpty
              ? null
              : IconButton(
                  onPressed: () {
                    _searchController.clear();
                    _onSearchChanged('');
                  },
                  icon: const Icon(Icons.close),
                ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
      child: Row(
        children: [
          const Text(
            'MYANIME',
            style: TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.w900,
              letterSpacing: 2,
              color: Colors.white,
            ),
          ),
          const Spacer(),
          Builder(
            builder: (context) => IconButton(
              onPressed: () => Scaffold.of(context).openDrawer(),
              icon: const Icon(
                Icons.menu_rounded,
                color: Colors.white,
                size: 27,
              ),
              tooltip: 'Open menu',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title, {String? subtitle}) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 21,
                fontWeight: FontWeight.bold,
              ),
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: const TextStyle(
                  color: Color(0xFF999999),
                  fontSize: 12,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildAnimeGrid(List<Anime> items) {
    return SliverLayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.crossAxisExtent;
        final columns = width < 600 ? 2 : width < 1000 ? 3 : 4;

        return SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          sliver: SliverGrid(
            delegate: SliverChildBuilderDelegate(
              (context, index) => AnimeCard(
                key: ValueKey(items[index].id),
                anime: items[index],
              ),
              childCount: items.length,
            ),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: columns,
              crossAxisSpacing: 14,
              mainAxisSpacing: 22,
              childAspectRatio: columns == 2 ? 0.66 : 0.62,
            ),
          ),
        );
      },
    );
  }

  Widget _buildLoading() {
    return const SliverToBoxAdapter(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Center(child: CircularProgressIndicator()),
      ),
    );
  }

  Widget _buildError(String message, VoidCallback retry) {
    return SliverFillRemaining(
      hasScrollBody: false,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.cloud_off_outlined,
                color: Color(0xFFFF5252),
                size: 42,
              ),
              const SizedBox(height: 12),
              Text(
                message,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: retry,
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final searching = _controller.isSearchActive;
    final items = searching
        ? _controller.searchResults
        : _controller.animes;
    final loading = searching
        ? _controller.isSearching
        : _controller.isInitialLoading;
    final error = searching
        ? _controller.searchError
        : _controller.initialError;
    final loadingMore = searching
        ? _controller.isSearchLoadingMore
        : _controller.isLoadingMore;

    return Scaffold(
      drawer: const AppDrawer(),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: _buildSearchField(),
            ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: _refresh,
                child: CustomScrollView(
                  controller: _scrollController,
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: [
                    if (!searching) ...[
                      _buildSectionTitle('Anime Collection'),
                    ],
                    if (searching)
                      _buildSectionTitle(
                        'Search Results',
                        subtitle: 'Results for "${_controller.searchQuery}"',
                      ),
                    if (loading && items.isEmpty)
                      _buildLoading()
                    else if (error != null && items.isEmpty)
                      _buildError(
                        error,
                        searching
                            ? () => _controller.search(_controller.searchQuery)
                            : () => _controller.loadInitialData(),
                      )
                    else if (searching && !loading && items.isEmpty)
                      const SliverFillRemaining(
                        hasScrollBody: false,
                        child: Center(
                          child: Text(
                            'No results',
                            style: TextStyle(color: Colors.white),
                          ),
                        ),
                      )
                    else if (!searching && items.isEmpty)
                      const SliverFillRemaining(
                        hasScrollBody: false,
                        child: Center(
                          child: Text(
                            'No anime available.',
                            style: TextStyle(color: Colors.white),
                          ),
                        ),
                      )
                    else
                      _buildAnimeGrid(items),
                    if (loadingMore) _buildLoading(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _scrollController.dispose();
    _searchController.dispose();
    _controller.removeListener(_onControllerUpdate);
    _controller.dispose();
    super.dispose();
  }
}
