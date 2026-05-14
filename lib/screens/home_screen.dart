import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../models/hn_item.dart';
import '../services/hn_api.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  final HnApi api = HnApi();

  late Future<List<HnItem?>> storiesFuture;
  late AnimationController _headerController;
  late Animation<double> _headerFade;
  late Animation<Offset> _headerSlide;

  @override
  void initState() {
    super.initState();
    storiesFuture = loadStories();

    _headerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    _headerFade = CurvedAnimation(
      parent: _headerController,
      curve: Curves.easeOut,
    );

    _headerSlide = Tween<Offset>(
      begin: const Offset(0, -0.3),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _headerController,
        curve: Curves.easeOutCubic,
      ),
    );

    _headerController.forward();
  }

  @override
  void dispose() {
    _headerController.dispose();
    super.dispose();
  }

  Future<List<HnItem?>> loadStories() async {
    final ids = await api.fetchTopStoryIds();
    final topIds = ids.take(20).toList();
    return api.fetchItems(topIds);
  }

  Future<void> refreshStories() async {
    setState(() {
      storiesFuture = loadStories();
    });
    await storiesFuture;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F0F13),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Animated Header ──────────────────────────────────────────
            FadeTransition(
              opacity: _headerFade,
              child: SlideTransition(
                position: _headerSlide,
                child: _buildHeader(),
              ),
            ),

            // ── Body ─────────────────────────────────────────────────────
            Expanded(
              child: FutureBuilder<List<HnItem?>>(
                future: storiesFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return _buildSkeletonList();
                  }

                  if (snapshot.hasError) {
                    return _buildErrorState('${snapshot.error}');
                  }

                  final stories = snapshot.data ?? [];

                  return RefreshIndicator(
                    onRefresh: refreshStories,
                    color: const Color(0xFF9B8FFF),
                    backgroundColor: const Color(0xFF1E1E2E),
                    child: ListView.builder(
                      physics: const BouncingScrollPhysics(
                        parent: AlwaysScrollableScrollPhysics(),
                      ),
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                      itemCount: stories.length,
                      itemBuilder: (context, index) {
                        final story = stories[index];

                        if (story == null) {
                          return _buildUnavailableTile();
                        }

                        return _AnimatedStoryCard(
                          index: index,
                          story: story,
                          onTap: () => context.push('/story/${story.id}'),
                        );
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
      child: Row(
        children: [
          // Logo mark
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF9B8FFF), Color(0xFF5ECBFF)],
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Center(
              child: Text(
                'Y',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Hacker News',
                style: TextStyle(
                  color: Color(0xFFEEEDF5),
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.4,
                ),
              ),
              Text(
                'Top Stories',
                style: TextStyle(
                  color: Color(0xFF6E6B80),
                  fontSize: 13,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ),
          const Spacer(),
          // Refresh button
          GestureDetector(
            onTap: refreshStories,
            child: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: const Color(0xFF1E1E26),
                borderRadius: BorderRadius.circular(11),
              ),
              child: const Icon(
                Icons.refresh_rounded,
                color: Color(0xFF9B8FFF),
                size: 19,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSkeletonList() {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      itemCount: 6,
      itemBuilder: (context, index) {
        return _SkeletonCard(index: index);
      },
    );
  }

  Widget _buildErrorState(String error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: const Color(0xFFFF6B6B).withOpacity(0.12),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Icon(
                Icons.wifi_off_rounded,
                color: Color(0xFFFF6B6B),
                size: 28,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Failed to load stories',
              style: TextStyle(
                color: Color(0xFFE0DFE6),
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              error,
              style: const TextStyle(
                color: Color(0xFF6E6B80),
                fontSize: 13,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            GestureDetector(
              onTap: refreshStories,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF9B8FFF).withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: const Color(0xFF9B8FFF).withOpacity(0.3),
                  ),
                ),
                child: const Text(
                  'Try Again',
                  style: TextStyle(
                    color: Color(0xFF9B8FFF),
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUnavailableTile() {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A24),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFF2E2E3E),
          width: 1,
        ),
      ),
      child: const Row(
        children: [
          Icon(
            Icons.block_rounded,
            color: Color(0xFF6E6B80),
            size: 18,
          ),
          SizedBox(width: 10),
          Text(
            'Story unavailable',
            style: TextStyle(
              color: Color(0xFF6E6B80),
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Animated Story Card ───────────────────────────────────────────────────────

class _AnimatedStoryCard extends StatefulWidget {
  final int index;
  final HnItem story;
  final VoidCallback onTap;

  const _AnimatedStoryCard({
    required this.index,
    required this.story,
    required this.onTap,
  });

  @override
  State<_AnimatedStoryCard> createState() => _AnimatedStoryCardState();
}

class _AnimatedStoryCardState extends State<_AnimatedStoryCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;
  bool _isPressed = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 450),
    );

    _fadeAnim = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOut,
    );

    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.15),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeOutCubic,
      ),
    );

    Future.delayed(
      Duration(milliseconds: 60 + (widget.index * 55)),
      () {
        if (mounted) _controller.forward();
      },
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // Rank badge color cycling
  Color _getRankColor(int index) {
    const colors = [
      Color(0xFFFF9A62),
      Color(0xFF9B8FFF),
      Color(0xFF5ECBFF),
      Color(0xFF62FF9A),
      Color(0xFFFFD966),
    ];
    return colors[index % colors.length];
  }

  @override
  Widget build(BuildContext context) {
    final rankColor = _getRankColor(widget.index);

    return FadeTransition(
      opacity: _fadeAnim,
      child: SlideTransition(
        position: _slideAnim,
        child: GestureDetector(
          onTapDown: (_) => setState(() => _isPressed = true),
          onTapUp: (_) {
            setState(() => _isPressed = false);
            widget.onTap();
          },
          onTapCancel: () => setState(() => _isPressed = false),
          child: AnimatedScale(
            scale: _isPressed ? 0.97 : 1.0,
            duration: const Duration(milliseconds: 120),
            curve: Curves.easeOut,
            child: Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    const Color(0xFF1E1E2E),
                    const Color(0xFF17172A),
                  ],
                ),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: rankColor.withOpacity(0.12),
                  width: 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: rankColor.withOpacity(0.05),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Rank badge
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: rankColor.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: Center(
                      child: Text(
                        '${widget.index + 1}',
                        style: TextStyle(
                          color: rankColor,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),

                  // Content
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.story.title ?? "No title",
                          style: const TextStyle(
                            color: Color(0xFFEEEDF5),
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            height: 1.35,
                            letterSpacing: -0.2,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            // Score chip
                            _buildInfoChip(
                              icon: Icons.arrow_upward_rounded,
                              label: '${widget.story.score ?? 0}',
                              color: const Color(0xFFFF9A62),
                            ),
                            const SizedBox(width: 8),
                            // Author chip
                            Flexible(
                              child: _buildInfoChip(
                                icon: Icons.person_outline_rounded,
                                label: widget.story.by ?? 'unknown',
                                color: const Color(0xFF5ECBFF),
                              ),
                            ),
                            const SizedBox(width: 8),
                            // Comments chip
                            _buildInfoChip(
                              icon: Icons.chat_bubble_outline_rounded,
                              label: '${widget.story.descendants ?? 0}',
                              color: const Color(0xFF62FF9A),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(width: 8),

                  // Arrow
                  Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: const Color(0xFF2A2A38),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 13,
                      color: Color(0xFF6E6B80),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoChip({
    required IconData icon,
    required String label,
    required Color color,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 12, color: color.withOpacity(0.8)),
        const SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(
            color: color.withOpacity(0.8),
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}

// ── Skeleton Loading Card ─────────────────────────────────────────────────────

class _SkeletonCard extends StatefulWidget {
  final int index;

  const _SkeletonCard({required this.index});

  @override
  State<_SkeletonCard> createState() => _SkeletonCardState();
}

class _SkeletonCardState extends State<_SkeletonCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _shimmerController;
  late Animation<double> _shimmerAnim;

  @override
  void initState() {
    super.initState();
    _shimmerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat();

    _shimmerAnim = CurvedAnimation(
      parent: _shimmerController,
      curve: Curves.easeInOut,
    );
  }

  @override
  void dispose() {
    _shimmerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _shimmerAnim,
      builder: (context, child) {
        final shimmerOpacity = 0.3 + (_shimmerAnim.value * 0.4);
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFF1A1A24),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: const Color(0xFF2E2E3E),
              width: 1,
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Rank skeleton
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: Color(0xFF2E2E3E).withOpacity(shimmerOpacity),
                  borderRadius: BorderRadius.circular(11),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Title line 1
                    Container(
                      height: 14,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Color(0xFF2E2E3E).withOpacity(shimmerOpacity),
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                    const SizedBox(height: 8),
                    // Title line 2
                    Container(
                      height: 14,
                      width: MediaQuery.of(context).size.width * 0.55,
                      decoration: BoxDecoration(
                        color: Color(0xFF2E2E3E)
                            .withOpacity(shimmerOpacity * 0.7),
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                    const SizedBox(height: 12),
                    // Meta chips
                    Row(
                      children: [
                        Container(
                          height: 10,
                          width: 40,
                          decoration: BoxDecoration(
                            color: Color(0xFF2E2E3E)
                                .withOpacity(shimmerOpacity * 0.5),
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Container(
                          height: 10,
                          width: 60,
                          decoration: BoxDecoration(
                            color: Color(0xFF2E2E3E)
                                .withOpacity(shimmerOpacity * 0.5),
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}