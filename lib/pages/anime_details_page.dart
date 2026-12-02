import 'package:flutter/material.dart';
import 'package:myanime_1/models/anime.dart';
import 'package:myanime_1/services/favourites_service.dart';

class AnimeDetailsPage extends StatefulWidget {
  final Anime anime;

  const AnimeDetailsPage({
    super.key,
    required this.anime,
  });

  @override
  State<AnimeDetailsPage> createState() => _AnimeDetailsPageState();
}

class _AnimeDetailsPageState extends State<AnimeDetailsPage> {
  static const Color _background = Color(0xFF101010);
  static const Color _accent = Color(0xFFE53945);
  static const Color _gold = Color(0xFFFFC857);

  bool _isFavourite = false;
  bool _isUpdating = false;

  Anime get anime => widget.anime;

  @override
  void initState() {
    super.initState();
    _loadFavouriteStatus();
  }

  Future<void> _loadFavouriteStatus() async {
    final result = await FavouritesService.instance.isFavourite(anime.id);

    if (!mounted) return;

    setState(() => _isFavourite = result);
  }

  Future<void> _toggleFavourite() async {
    if (_isUpdating) return;

    setState(() => _isUpdating = true);

    try {
      await FavouritesService.instance.toggleFavourite(anime.id);

      if (!mounted) return;

      setState(() => _isFavourite = !_isFavourite);
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not update favourites. Try again.'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isUpdating = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 380,
            pinned: true,
            backgroundColor: _background,
            leading: IconButton(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.arrow_back),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  if (anime.image.isNotEmpty)
                    Image.network(
                      anime.image,
                      fit: BoxFit.cover,
                      webHtmlElementStrategy:
                          WebHtmlElementStrategy.fallback,
                      errorBuilder: (_, _, _) => _placeholder(),
                    )
                  else
                    _placeholder(),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Color(0xFF101010),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 35),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                Text(
                  anime.name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 27,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    const Icon(Icons.star_rounded, color: _gold, size: 20),
                    const SizedBox(width: 5),
                    Text(
                      anime.rating,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(width: 22),
                    const Icon(
                      Icons.movie_outlined,
                      color: Colors.white70,
                      size: 19,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      anime.episodeCount == null
                          ? 'Episodes N/A'
                          : '${anime.episodeCount} Episodes',
                      style: const TextStyle(color: Colors.white70),
                    ),
                  ],
                ),
                const SizedBox(height: 25),
                SizedBox(
                  height: 48,
                  child: ElevatedButton.icon(
                    onPressed: _isUpdating ? null : _toggleFavourite,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _isFavourite ? Colors.white : _accent,
                      foregroundColor:
                          _isFavourite ? _accent : Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(9),
                      ),
                    ),
                    icon: _isUpdating
                        ? const SizedBox(
                            width: 17,
                            height: 17,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                            ),
                          )
                        : Icon(
                            _isFavourite
                                ? Icons.favorite
                                : Icons.favorite_border,
                          ),
                    label: Text(
                      _isFavourite
                          ? 'Remove from Favourites'
                          : 'Add to Favourites',
                    ),
                  ),
                ),
                const SizedBox(height: 30),
                const Text(
                  'SYNOPSIS',
                  style: TextStyle(
                    color: _accent,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 2,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  anime.desc,
                  style: const TextStyle(
                    color: Color(0xFFCCCCCC),
                    fontSize: 14,
                    height: 1.8,
                  ),
                ),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _placeholder() {
    return Container(
      color: const Color(0xFF252525),
      child: const Center(
        child: Icon(
          Icons.movie_outlined,
          color: Colors.white54,
          size: 60,
        ),
      ),
    );
  }
}
