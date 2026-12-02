import 'package:flutter/material.dart';
import 'package:myanime_1/models/anime.dart';
import 'package:myanime_1/services/favourites_service.dart';
import 'package:myanime_1/exceptions/api_exception.dart';
import 'package:myanime_1/widgets/anime_card.dart';
import 'package:myanime_1/widgets/app_drawer.dart';

class FavPage extends StatefulWidget {
  const FavPage({super.key});

  @override
  State<FavPage> createState() => _FavPageState();
}

class _FavPageState extends State<FavPage> {
  final FavouritesService _service = FavouritesService.instance;

  List<Anime> _animes = [];

  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();

    _service.addListener(_onFavouritesChanged);
    _loadFavourites();
  }

  void _onFavouritesChanged() {
    _loadFavourites();
  }

  Future<void> _loadFavourites() async {
    if (!mounted) return;

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final animes = await _service.fetchFavourites();

      if (!mounted) return;

      setState(() {
        _animes = animes;
        _isLoading = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;

      setState(() {
        _error = e.message;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _error = 'Something went wrong. Please try again.';
        _isLoading = false;
      });
    }
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 4,
                height: 27,
                decoration: BoxDecoration(
                  color: const Color(0xFFE53945),
                  borderRadius: BorderRadius.circular(5),
                ),
              ),
              const SizedBox(width: 10),
              const Text(
                'YOUR COLLECTION',
                style: TextStyle(
                  color: Color(0xFFE53945),
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 2,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Text(
            'Saved Stories.',
            style: TextStyle(
              color: Colors.white,
              fontSize: 29,
              fontWeight: FontWeight.w900,
              letterSpacing: -0.7,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            '${_animes.length} anime in your collection',
            style: const TextStyle(
              color: Color(0xFF999999),
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGrid() {
    return SliverLayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.crossAxisExtent;

        final columns = width < 600
            ? 2
            : width < 1000
                ? 3
                : 4;

        return SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          sliver: SliverGrid(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final anime = _animes[index];

                return AnimeCard(
                  key: ValueKey(anime.id),
                  anime: anime,
                );
              },
              childCount: _animes.length,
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

  Widget _buildEmptyState() {
    return SliverFillRemaining(
      hasScrollBody: false,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 35),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 105,
                height: 105,
                decoration: BoxDecoration(
                  color: const Color(0xFF191919),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: const Color(0xFF333333),
                  ),
                ),
                child: const Icon(
                  Icons.favorite_border_rounded,
                  color: Color(0xFFE53945),
                  size: 43,
                ),
              ),
              const SizedBox(height: 25),
              const Text(
                'No favourites yet',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 21,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 9),
              const Text(
                'Your favourite anime will appear here.\nExplore the collection and save your stories.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Color(0xFF999999),
                  fontSize: 13,
                  height: 1.6,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildError() {
    return SliverFillRemaining(
      hasScrollBody: false,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(30),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.cloud_off_outlined,
                color: Color(0xFFE53945),
                size: 45,
              ),
              const SizedBox(height: 16),
              Text(
                _error ?? 'Unable to load favourites.',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _loadFavourites,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFE53945),
                  foregroundColor: Colors.white,
                ),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLoading() {
    return const SliverFillRemaining(
      hasScrollBody: false,
      child: Center(
        child: CircularProgressIndicator(
          color: Color(0xFFE53945),
          strokeWidth: 2,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B0B0B),
      drawer: const AppDrawer(),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0B0B0B),
        title: const Text(
          'MYANIME',
          style: TextStyle(
            fontWeight: FontWeight.w900,
            letterSpacing: 2,
            fontSize: 19,
          ),
        ),
      ),
      body: RefreshIndicator(
        color: const Color(0xFFE53945),
        backgroundColor: const Color(0xFF191919),
        onRefresh: _loadFavourites,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: _buildHeader(),
            ),
            if (_isLoading)
              _buildLoading()
            else if (_error != null)
              _buildError()
            else if (_animes.isEmpty)
              _buildEmptyState()
            else
              _buildGrid(),
            const SliverToBoxAdapter(
              child: SizedBox(height: 25),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _service.removeListener(_onFavouritesChanged);
    super.dispose();
  }
}