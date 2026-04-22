import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/history_provider.dart';
import 'community_store.dart';

class AnalysisDetailsScreen extends StatefulWidget {
  final File imageFile;
  final Map<String, dynamic>? prediction;

  const AnalysisDetailsScreen({
    super.key,
    required this.imageFile,
    this.prediction,
  });

  @override
  State<AnalysisDetailsScreen> createState() => _AnalysisDetailsScreenState();
}

class _AnalysisDetailsScreenState extends State<AnalysisDetailsScreen> {
  static const Color _green = Color(0xFF2D955F);

  late String diagnosis;
  late String confidence;
  late List<String> treatmentPlan;

  @override
  void initState() {
    super.initState();
    if (widget.prediction != null) {
      diagnosis = widget.prediction!['disease_name'] ?? 'Unknown';
      confidence = widget.prediction!['confidence'] ?? '';

      try {
        final rawTreatment = widget.prediction!['treatment_plan'];
        if (rawTreatment != null && rawTreatment.toString().isNotEmpty) {
          treatmentPlan = List<String>.from(jsonDecode(rawTreatment));
        } else {
          treatmentPlan = [];
        }
      } catch (_) {
        treatmentPlan = [];
      }
    } else {
      diagnosis = 'Tomato Late Blight';
      confidence = '95%';
      treatmentPlan = [
        'Remove and destroy infected leaves immediately.',
        'Apply a copper-based fungicide as a protective measure.',
        'Ensure good air circulation around plants.',
        'Avoid overhead watering to keep foliage dry.',
      ];
    }
  }

  // ── Share to Community ──────────────────────────────────────────────────

  void _showShareBottomSheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 36),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Handle bar
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 24),

              // Icon
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: _green.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.people_alt_outlined,
                    color: _green, size: 36),
              ),
              const SizedBox(height: 16),

              const Text(
                'Share to Community?',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Your result for "$diagnosis" ($confidence confidence) will be visible to the community.',
                textAlign: TextAlign.center,
                style:
                    TextStyle(color: Colors.grey.shade600, fontSize: 14, height: 1.4),
              ),
              const SizedBox(height: 28),

              // Confirm button
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _green,
                    shape: const StadiumBorder(),
                    elevation: 0,
                  ),
                  onPressed: () {
                    Navigator.pop(ctx);
                    _sharePost();
                  },
                  child: const Text(
                    'Yes, Share It!',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Cancel button
              SizedBox(
                width: double.infinity,
                height: 52,
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: Colors.grey.shade300),
                    shape: const StadiumBorder(),
                  ),
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text(
                    'Cancel',
                    style: TextStyle(
                      color: Colors.black54,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _sharePost() {
    final post = PostModel(
      userName: 'You',
      timeAgo: 'Just now',
      plantTitle: diagnosis,
      diseaseName: diagnosis,
      statusText: diagnosis.toLowerCase().contains('healthy') ||
              diagnosis.toLowerCase() == 'healthy'
          ? 'Healthy'
          : 'Disease Detected',
      isHealthy: diagnosis.toLowerCase().contains('healthy') ||
          diagnosis.toLowerCase() == 'healthy',
      description:
          'I just ran an AI analysis on my plant. Diagnosis: $diagnosis with $confidence confidence. Check it out!',
      likes: 0,
      comments: 0,
      matchPercentage: '$confidence Match',
      imageFile: widget.imageFile,
    );

    CommunityStore.instance.addPost(post);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Row(
            children: [
              Icon(Icons.check_circle, color: Colors.white),
              SizedBox(width: 8),
              Text('Shared to Community successfully!'),
            ],
          ),
          backgroundColor: _green,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
    }
  }

  // ── Build ──────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: _green),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Analysis Details',
          style: TextStyle(
            color: Color(0xFF212121),
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.share, color: _green),
            tooltip: 'Share to Community',
            onPressed: _showShareBottomSheet,
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // ── Image ──────────────────────────────────
                    Container(
                      decoration: BoxDecoration(
                        border: Border.all(color: _green, width: 3.0),
                        borderRadius: BorderRadius.circular(16.0),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(13.0),
                        child: Image.file(
                          widget.imageFile,
                          height: 250,
                          width: double.infinity,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    const SizedBox(height: 24.0),

                    // ── Diagnosis Card ─────────────────────────
                    Container(
                      padding: const EdgeInsets.all(16.0),
                      decoration: BoxDecoration(
                        color: const Color(0xFF81C784),
                        borderRadius: BorderRadius.circular(16.0),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 50,
                            height: 50,
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                            ),
                            child: const Center(
                              child: Icon(Icons.check,
                                  color: Color(0xFF81C784), size: 30),
                            ),
                          ),
                          const SizedBox(width: 16.0),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Diagnosis: $diagnosis',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 4.0),
                                Text(
                                  '$confidence Confidence',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24.0),

                    // ── Treatment Plan Card ────────────────────
                    Container(
                      padding: const EdgeInsets.all(20.0),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16.0),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.05),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            children: [
                              Icon(Icons.eco, color: _green),
                              SizedBox(width: 8.0),
                              Text(
                                'Treatment Plan',
                                style: TextStyle(
                                  color: Color(0xFF1B5E20),
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16.0),
                          ...treatmentPlan.map((step) => Padding(
                                padding:
                                    const EdgeInsets.only(bottom: 12.0),
                                child: Row(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      '• ',
                                      style: TextStyle(
                                          fontSize: 18,
                                          height: 1.2,
                                          color: Color(0xFF424242)),
                                    ),
                                    Expanded(
                                      child: Text(
                                        step,
                                        style: const TextStyle(
                                          color: Color(0xFF424242),
                                          fontSize: 15,
                                          height: 1.4,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              )),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // ── Save to History Button ──────────────────────
            if (widget.prediction == null)
              Padding(
                padding: const EdgeInsets.all(24.0),
                child: SizedBox(
                  width: double.infinity,
                  height: 56.0,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _green,
                      shape: const StadiumBorder(),
                      elevation: 0,
                    ),
                    onPressed: () async {
                      final serialized = jsonEncode(treatmentPlan);
                      await Provider.of<HistoryProvider>(context,
                              listen: false)
                          .saveDiagnosis(
                        widget.imageFile.path,
                        diagnosis,
                        confidence,
                        serialized,
                      );

                      if (context.mounted) {
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: const Row(
                              children: [
                                Icon(Icons.check_circle,
                                    color: Colors.white),
                                SizedBox(width: 8),
                                Text('Saved to History successfully!'),
                              ],
                            ),
                            backgroundColor: _green,
                            behavior: SnackBarBehavior.floating,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        );
                      }
                    },
                    child: const Text(
                      'Save to History',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18.0,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
