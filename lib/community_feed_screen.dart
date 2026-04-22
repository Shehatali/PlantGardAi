import 'dart:io';
import 'package:flutter/material.dart';
import 'community_store.dart';

// ─────────────────────────────────────────────
// Screen (no Scaffold / BottomNavigationBar)
// ─────────────────────────────────────────────
class CommunityFeedScreen extends StatefulWidget {
  const CommunityFeedScreen({super.key});

  @override
  State<CommunityFeedScreen> createState() => _CommunityFeedScreenState();
}

class _CommunityFeedScreenState extends State<CommunityFeedScreen> {
  static const Color _green = Color(0xFF2D955F);

  // Live reference to the shared store list
  List<PostModel> get _posts => CommunityStore.instance.posts;

  /// Called when AnalysisDetailsScreen pushes a new post.
  /// We just trigger a rebuild so the ListView picks it up.
  void _refresh() => setState(() {});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        children: [
          // ── Header ─────────────────────────────
          _buildHeader(),

          // ── "Community Feed" title row ──────────
          Padding(
            padding: const EdgeInsets.symmetric(
                horizontal: 16.0, vertical: 8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Community Feed',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                Container(
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    icon: const Icon(Icons.tune,
                        color: Colors.black87, size: 22),
                    onPressed: _refresh,
                    tooltip: 'Refresh',
                  ),
                ),
              ],
            ),
          ),

          // ── Dynamic list ────────────────────────
          Expanded(
            child: _posts.isEmpty
                ? _buildEmptyState()
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                    itemCount: _posts.length,
                    separatorBuilder: (_, idx) =>
                        const SizedBox(height: 16),
                    itemBuilder: (context, index) {
                      final post = _posts[index];
                      return _CommunityPostCard(
                        post: post,
                        onLike: () => setState(() => post.likes++),
                        onComment: () =>
                            setState(() => post.comments++),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(
          horizontal: 16.0, vertical: 12.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Row(
            children: [
              Icon(Icons.eco, color: _green, size: 28),
              SizedBox(width: 8),
              Text(
                'PlantGuard AI',
                style: TextStyle(
                  color: _green,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          Stack(
            children: [
              const Icon(Icons.notifications_none,
                  color: _green, size: 28),
              Positioned(
                right: 2,
                top: 2,
                child: Container(
                  width: 10,
                  height: 10,
                  decoration: const BoxDecoration(
                    color: Colors.redAccent,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.people_outline,
              size: 64, color: Colors.grey.shade300),
          const SizedBox(height: 16),
          Text(
            'No posts yet.\nBe the first to share an analysis!',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey.shade500, fontSize: 15),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
// Post card (StatefulWidget for local like/comment toggle)
// ─────────────────────────────────────────────
class _CommunityPostCard extends StatefulWidget {
  final PostModel post;
  final VoidCallback onLike;
  final VoidCallback onComment;

  const _CommunityPostCard({
    required this.post,
    required this.onLike,
    required this.onComment,
  });

  @override
  State<_CommunityPostCard> createState() => _CommunityPostCardState();
}

class _CommunityPostCardState extends State<_CommunityPostCard> {
  bool _liked = false;

  @override
  Widget build(BuildContext context) {
    final post = widget.post;
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── User info ────────────────────────────
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: Colors.grey.shade200,
                  radius: 20,
                  child:
                      const Icon(Icons.person, color: Colors.grey),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        post.userName,
                        style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        post.timeAgo,
                        style: TextStyle(
                            color: Colors.grey.shade500,
                            fontSize: 12),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.more_vert, color: Colors.grey.shade400),
              ],
            ),
          ),

          // ── Plant image with badge ────────────────
          Stack(
            children: [
              _PlantImage(imageFile: post.imageFile),
              Positioned(
                top: 12,
                left: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 8, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.7),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.track_changes,
                          color: Colors.greenAccent, size: 14),
                      const SizedBox(width: 6),
                      Text(
                        post.matchPercentage,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          // ── Content ──────────────────────────────
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment:
                      MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        post.plantTitle,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 17,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: post.isHealthy
                            ? const Color(0xFF2D955F)
                            : Colors.pinkAccent.shade100,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        post.statusText,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  post.description,
                  style: TextStyle(
                    color: Colors.grey.shade800,
                    fontSize: 14,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 16),

                // ── Interaction bar ──────────────────
                Row(
                  children: [
                    GestureDetector(
                      onTap: () {
                        setState(() => _liked = !_liked);
                        if (_liked) widget.onLike();
                      },
                      child: Row(
                        children: [
                          Icon(
                            _liked
                                ? Icons.favorite
                                : Icons.favorite_border,
                            color: _liked
                                ? Colors.redAccent
                                : Colors.grey.shade600,
                            size: 20,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            '${post.likes}',
                            style: TextStyle(
                              color: Colors.grey.shade700,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 20),
                    GestureDetector(
                      onTap: widget.onComment,
                      child: Row(
                        children: [
                          Icon(Icons.chat_bubble_outline,
                              color: Colors.grey.shade600, size: 20),
                          const SizedBox(width: 6),
                          Text(
                            '${post.comments}',
                            style: TextStyle(
                              color: Colors.grey.shade700,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    Icon(Icons.share_outlined,
                        color: Colors.grey.shade600, size: 20),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
// Plant image helper (File or placeholder)
// ─────────────────────────────────────────────
class _PlantImage extends StatelessWidget {
  final File? imageFile;
  const _PlantImage({this.imageFile});

  @override
  Widget build(BuildContext context) {
    if (imageFile != null) {
      return ClipRRect(
        borderRadius: BorderRadius.zero,
        child: Image.file(
          imageFile!,
          height: 200,
          width: double.infinity,
          fit: BoxFit.cover,
        ),
      );
    }
    return Container(
      height: 200,
      width: double.infinity,
      color: Colors.grey.shade100,
      child: const Icon(Icons.image_outlined, size: 48, color: Colors.grey),
    );
  }
}
