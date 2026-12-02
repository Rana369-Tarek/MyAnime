import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:myanime_1/models/anime.dart';
import 'package:myanime_1/services/favourites_service.dart';

class AnimeCard extends StatefulWidget {
  final Anime anime;

  const AnimeCard({
    super.key,
    required this.anime,
  });

  @override
  State<AnimeCard> createState() => _AnimeCardState();
}

class _AnimeCardState extends State<AnimeCard> {
  static const Color _surface = Color(0xFF171717);
  static const Color _border = Color(0xFF303030);
  static const Color _accent = Color(0xFFE53945);
  static const Color _gold = Color(0xFFFFC857);

  bool _isFavourite = false;
  bool _isUpdatingFavourite = false;

  Anime get anime => widget.anime;

  @override
  void initState() {
    super.initState();
    _loadFavouriteStatus();
  }

  Future<void> _loadFavouriteStatus() async {
    try {
      final isFavourite =
          await FavouritesService.instance.isFavourite(anime.id);

      if (!mounted) return;

      setState(() => _isFavourite = isFavourite);
    } catch (_) {
      return;
    }
  }

  Future<void> _toggleFavourite() async {
    if (_isUpdatingFavourite) return;

    setState(() => _isUpdatingFavourite = true);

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
        setState(() => _isUpdatingFavourite = false);
      }
    }
  }

  void _openDetails() {
    context.push('/anime/${anime.id}', extra: anime);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _openDetails,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(11),
                border: Border.all(color: _border, width: 0.7),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    _buildPoster(),
                    const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            Colors.transparent,
                            Color(0x66000000),
                          ],
                          stops: [0.0, 0.65, 1.0],
                        ),
                      ),
                    ),
                    Positioned(top: 8, right: 8, child: _buildRating()),
                    Positioned(
                      top: 8,
                      left: 8,
                      child: _buildFavouriteButton(),
                    ),
                    Positioned(
                      bottom: 8,
                      left: 8,
                      child: Container(
                        width: 24,
                        height: 3,
                        decoration: BoxDecoration(
                          color: _accent,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 9),
          Text(
            anime.name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w700,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            anime.episodeCount == null
                ? 'Anime'
                : '${anime.episodeCount} Episodes',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Color(0xFF999999),
              fontSize: 10,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFavouriteButton() {
    return GestureDetector(
      onTap: _isUpdatingFavourite ? null : _toggleFavourite,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        width: 31,
        height: 31,
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.78),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: _isFavourite
                ? _accent.withValues(alpha: 0.8)
                : Colors.white.withValues(alpha: 0.15),
          ),
        ),
        child: Center(
          child: _isUpdatingFavourite
              ? const SizedBox(
                  width: 13,
                  height: 13,
                  child: CircularProgressIndicator(
                    strokeWidth: 1.5,
                    color: Colors.white,
                  ),
                )
              : AnimatedSwitcher(
                  duration: const Duration(milliseconds: 180),
                  transitionBuilder: (child, animation) {
                    return ScaleTransition(
                      scale: animation,
                      child: child,
                    );
                  },
                  child: Icon(
                    _isFavourite
                        ? Icons.favorite_rounded
                        : Icons.favorite_border_rounded,
                    key: ValueKey(_isFavourite),
                    color: _isFavourite ? _accent : Colors.white,
                    size: 18,
                  ),
                ),
        ),
      ),
    );
  }

  Widget _buildRating() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 5),
      decoration: BoxDecoration(
        color: const Color(0xE6000000),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.12),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.star_rounded, color: _gold, size: 13),
          const SizedBox(width: 3),
          Text(
            anime.rating,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 10,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPoster() {
    if (anime.image.isEmpty) return _buildPlaceholder();

    return Image.network(
      anime.image,
      fit: BoxFit.cover,
      webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
      errorBuilder: (context, error, stackTrace) => _buildPlaceholder(),
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;

        return Container(
          color: _surface,
          child: const Center(
            child: SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: _accent,
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildPlaceholder() {
    return Container(
      color: _surface,
      child: const Center(
        child: Icon(
          Icons.movie_outlined,
          color: Color(0xFF777777),
          size: 38,
        ),
      ),
    );
  }
}