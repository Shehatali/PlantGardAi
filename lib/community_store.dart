import 'dart:io';

/// Simple singleton store so AnalysisDetailsScreen can push posts into
/// CommunityFeedScreen without a full state-management package.
class CommunityStore {
  CommunityStore._();
  static final CommunityStore instance = CommunityStore._();

  final List<PostModel> posts = [
    PostModel(
      userName: 'Sarah Jenkins',
      timeAgo: '2 hours ago',
      plantTitle: 'Monstera Leaf Blight',
      diseaseName: 'Leaf Blight',
      statusText: 'Disease Detected',
      isHealthy: false,
      description:
          'Noticed these brown spots on my Monstera this morning. The AI says it\'s leaf blight. Any tips on which fungicide works best?',
      likes: 24,
      comments: 8,
      matchPercentage: '98% Match',
    ),
    PostModel(
      userName: 'Marcus T.',
      timeAgo: '5 hours ago',
      plantTitle: 'Fiddle Leaf Fig Recovery',
      diseaseName: 'Healthy',
      statusText: 'Healthy',
      isHealthy: true,
      description:
          'After 3 weeks of proper watering and moving it to a brighter spot, my Fiddle Leaf is finally putting out new growth!',
      likes: 112,
      comments: 15,
      matchPercentage: '98% Match',
    ),
  ];

  void addPost(PostModel post) {
    posts.insert(0, post);
  }
}

class PostModel {
  final String userName;
  final String timeAgo;
  final String plantTitle;
  final String diseaseName;
  final String statusText;
  final bool isHealthy;
  final String description;
  int likes;
  int comments;
  final String matchPercentage;
  final File? imageFile;

  PostModel({
    required this.userName,
    required this.timeAgo,
    required this.plantTitle,
    required this.diseaseName,
    required this.statusText,
    required this.isHealthy,
    required this.description,
    required this.likes,
    required this.comments,
    required this.matchPercentage,
    this.imageFile,
  });
}
