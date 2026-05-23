import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import '../models/photo.dart';
import '../services/unsplash_service.dart';
import '../services/gallery_storage.dart';
import '../widgets/photo_card.dart';
import '../widgets/shimmer_card.dart';

class GalleryScreen extends StatefulWidget {
  const GalleryScreen({super.key});

  @override
  State<GalleryScreen> createState() => _GalleryScreenState();
}

class _GalleryScreenState extends State<GalleryScreen>
    with TickerProviderStateMixin {
  final List<Photo> _photos = [];
  Set<String> _deletedIds = {};
  bool _isLoading = false;
  bool _isLoadingMore = false;
  bool _hasError = false;
  String _errorMsg = '';
  int _currentPage = 1;
  bool _hasMore = true;
  final ScrollController _scrollController = ScrollController();
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeOut,
    );
    _scrollController.addListener(_onScroll);
    _loadPhotos();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 300) {
      _loadMore();
    }
  }

  Future<void> _loadPhotos({bool refresh = false}) async {
    if (!UnsplashService.isConfigured) {
      setState(() {
        _hasError = true;
        _errorMsg =
            'API Key belum dikonfigurasi!\n\nBuka file:\nlib/services/unsplash_service.dart\n\nGanti YOUR_ACCESS_KEY dengan API key dari unsplash.com/developers';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _hasError = false;
      if (refresh) {
        _photos.clear();
        _currentPage = 1;
        _hasMore = true;
      }
    });

    try {
      _deletedIds = await GalleryStorage.getDeletedIds();
      final photos = await UnsplashService.getPhotos(
        page: _currentPage,
        perPage: 20,
      );
      final filtered = photos.where((p) => !_deletedIds.contains(p.id)).toList();

      setState(() {
        _photos.addAll(filtered);
        _isLoading = false;
        _hasMore = photos.length == 20;
      });
      _fadeController.forward(from: 0);
    } catch (e) {
      setState(() {
        _isLoading = false;
        _hasError = true;
        _errorMsg = e.toString();
      });
    }
  }

  Future<void> _loadMore() async {
    if (_isLoadingMore || !_hasMore || _isLoading) return;

    setState(() => _isLoadingMore = true);
    _currentPage++;

    try {
      final photos = await UnsplashService.getPhotos(
        page: _currentPage,
        perPage: 20,
      );
      final filtered = photos.where((p) => !_deletedIds.contains(p.id)).toList();

      setState(() {
        _photos.addAll(filtered);
        _isLoadingMore = false;
        _hasMore = photos.length == 20;
      });
    } catch (e) {
      setState(() {
        _isLoadingMore = false;
        _currentPage--;
      });
    }
  }

  void _onPhotoDeleted() {
    setState(() {
      // Akan di-filter saat refresh
    });
    _loadPhotos(refresh: true);
  }

  Future<void> _showResetDialog() async {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A2E),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Reset Galeri?',
          style: TextStyle(color: Colors.white),
        ),
        content: const Text(
          'Semua foto yang dihapus akan muncul kembali.',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child:
                const Text('Batal', style: TextStyle(color: Colors.white54)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF6C63FF),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            onPressed: () async {
              await GalleryStorage.clearAll();
              if (ctx.mounted) Navigator.pop(ctx);
              _loadPhotos(refresh: true);
            },
            child:
                const Text('Reset', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A14),
      body: NestedScrollView(
        controller: _scrollController,
        headerSliverBuilder: (context, _) => [
          SliverAppBar(
            expandedHeight: 100,
            floating: true,
            snap: true,
            backgroundColor: const Color(0xFF0A0A14),
            surfaceTintColor: Colors.transparent,
            flexibleSpace: FlexibleSpaceBar(
              titlePadding: const EdgeInsets.only(left: 20, bottom: 16),
              title: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'FOTO GALLERY',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1,
                    ),
                  ),
                  Text(
                    '${_photos.length} foto',
                    style: const TextStyle(
                      color: Colors.white38,
                      fontSize: 12,
                      fontWeight: FontWeight.normal,
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.refresh_rounded, color: Colors.white70),
                onPressed: () => _loadPhotos(refresh: true),
                tooltip: 'Refresh',
              ),
              IconButton(
                icon: const Icon(Icons.restore, color: Colors.white70),
                onPressed: _showResetDialog,
                tooltip: 'Reset Semua',
              ),
              const SizedBox(width: 8),
            ],
          ),
        ],
        body: _buildBody(),
      ),
    );
  }

  Widget _buildBody() {
    // Error state
    if (_hasError) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline,
                  color: Colors.redAccent, size: 56),
              const SizedBox(height: 16),
              const Text(
                'Terjadi Kesalahan',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _errorMsg,
                style: const TextStyle(
                  color: Colors.white54,
                  fontSize: 13,
                  height: 1.6,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6C63FF),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                ),
                onPressed: () => _loadPhotos(refresh: true),
                icon: const Icon(Icons.refresh, color: Colors.white),
                label: const Text('Coba Lagi',
                    style: TextStyle(color: Colors.white)),
              ),
            ],
          ),
        ),
      );
    }

    // Loading shimmer
    if (_isLoading) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: MasonryGridView.count(
          crossAxisCount: 2,
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          itemCount: 10,
          itemBuilder: (context, index) => SizedBox(
            height: index % 3 == 0 ? 200 : (index % 3 == 1 ? 150 : 250),
            child: const ShimmerCard(),
          ),
        ),
      );
    }

    // Empty state
    if (_photos.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.photo_library_outlined,
                color: Colors.white24, size: 64),
            const SizedBox(height: 16),
            const Text(
              'Tidak ada foto',
              style: TextStyle(color: Colors.white54, fontSize: 16),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF6C63FF),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: () => _loadPhotos(refresh: true),
              child: const Text('Muat Ulang',
                  style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      );
    }

    // Grid utama
    return FadeTransition(
      opacity: _fadeAnimation,
      child: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            sliver: SliverMasonryGrid.count(
              crossAxisCount: 2,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childCount: _photos.length,
              itemBuilder: (context, index) {
                final photo = _photos[index];
                return AspectRatio(
                  aspectRatio: photo.aspectRatio.clamp(0.6, 1.8),
                  child: PhotoCard(
                    photo: photo,
                    onDeleted: _onPhotoDeleted,
                  ),
                );
              },
            ),
          ),
          if (_isLoadingMore)
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Center(
                  child: CircularProgressIndicator(
                    color: Color(0xFF6C63FF),
                    strokeWidth: 2,
                  ),
                ),
              ),
            ),
          if (!_hasMore && _photos.isNotEmpty)
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Center(
                  child: Text(
                    '— Semua foto sudah dimuat —',
                    style: TextStyle(color: Colors.white24, fontSize: 12),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
