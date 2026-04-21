import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/history_provider.dart';
import 'analysis_details_screen.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<bool?> _showDeleteConfirmation(BuildContext context) {
    return showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Delete Diagnosis?'),
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16.0),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Delete', style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () {
            Navigator.of(context).maybePop();
          },
        ),
        title: const Text(
          'Diagnosis History',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Color(0xFF212121),
          ),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _searchController,
              onChanged: (value) {
                setState(() {
                  _searchQuery = value.toLowerCase();
                });
              },
              decoration: InputDecoration(
                filled: true,
                fillColor: Colors.white,
                hintText: 'Search history...',
                prefixIcon: const Icon(Icons.search, color: Colors.grey),
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),

          // Data List via Consumer
          Expanded(
            child: Consumer<HistoryProvider>(
              builder: (context, provider, child) {
                final allPredictions = provider.historyList;

                // 1. Search Logic mapped to disease_name
                final filteredPredictions = allPredictions.where((pred) {
                  final diseaseName =
                      (pred['disease_name'] as String? ?? 'Unknown')
                          .toLowerCase();
                  return diseaseName.contains(_searchQuery);
                }).toList();

                if (filteredPredictions.isEmpty) {
                  // Fallback Empty State
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: const [
                        Icon(Icons.history, size: 80, color: Color(0xFFBDBDBD)),
                        SizedBox(height: 16),
                        Text(
                          'No diagnosis history yet',
                          style: TextStyle(
                            fontSize: 16,
                            color: Color(0xFF9E9E9E),
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  itemCount: filteredPredictions.length,
                  itemBuilder: (context, index) {
                    final record = filteredPredictions[index];

                    // 2. Data Extraction mapped to our SQLite table fields
                    final diseaseName =
                        record['disease_name'] as String? ?? 'Unknown';
                    final confidence = record['confidence'] as String? ?? '';
                    final timestampStr = record['timestamp'] as String? ?? '';
                    final imagePath = record['image_path'] as String? ?? '';

                    // Simple local Timestamp Formatting
                    String formattedDate = '';
                    if (timestampStr.isNotEmpty) {
                      try {
                        final date = DateTime.parse(timestampStr);
                        formattedDate =
                            "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
                      } catch (e) {
                        formattedDate = timestampStr;
                      }
                    }

                    // Dynamically set mock infection status based on name
                    final bool isInfected = !diseaseName.toLowerCase().contains(
                      "healthy",
                    );

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12.0),
                      // Swipe-to-delete logic integration wrapper
                      child: Dismissible(
                        key: ValueKey(record['id']),
                        direction: DismissDirection.endToStart,
                        background: Container(
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 20.0),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE53935), // Red
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: const Icon(
                            Icons.delete_outline,
                            color: Colors.white,
                          ),
                        ),
                        confirmDismiss: (direction) async {
                          return await _showDeleteConfirmation(context);
                        },
                        onDismissed: (direction) {
                          provider.deletePrediction(
                            record['id'] as int,
                            imagePath,
                          );
                        },
                        child: GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => AnalysisDetailsScreen(
                                  imageFile: File(imagePath),
                                  prediction: record,
                                ),
                              ),
                            );
                          },
                          onLongPress: () {
                            showModalBottomSheet(
                              context: context,
                              backgroundColor: Colors.white,
                              shape: const RoundedRectangleBorder(
                                borderRadius: BorderRadius.vertical(
                                  top: Radius.circular(20),
                                ),
                              ),
                              builder: (BuildContext bottomSheetContext) {
                                return SafeArea(
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const SizedBox(height: 8.0),
                                      ListTile(
                                        leading: const Icon(
                                          Icons.delete_outline,
                                          color: Colors.red,
                                        ),
                                        title: const Text(
                                          'Delete this record',
                                          style: TextStyle(color: Colors.red),
                                        ),
                                        onTap: () async {
                                          Navigator.pop(
                                            bottomSheetContext,
                                          ); // close bottom sheet
                                          final shouldDelete =
                                              await _showDeleteConfirmation(
                                                context,
                                              );
                                          if (shouldDelete == true &&
                                              context.mounted) {
                                            provider.deletePrediction(
                                              record['id'] as int,
                                              imagePath,
                                            );
                                          }
                                        },
                                      ),
                                    ],
                                  ),
                                );
                              },
                            );
                          },
                          child: DiagnosisCard(
                            diseaseName: diseaseName,
                            confidence: confidence,
                            date: formattedDate,
                            isInfected: isInfected,
                            imagePath: imagePath,
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class DiagnosisCard extends StatelessWidget {
  final String diseaseName;
  final String confidence;
  final String date;
  final bool isInfected;
  final String imagePath;

  const DiagnosisCard({
    super.key,
    required this.diseaseName,
    required this.confidence,
    required this.date,
    required this.isInfected,
    required this.imagePath,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12.0),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFFFF),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          // Left: Image Placeholder
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Container(
              width: 60,
              height: 60,
              color: Colors.grey[200],
              child: imagePath.isNotEmpty
                  ? Image.file(
                      File(imagePath),
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) =>
                          Icon(Icons.image, color: Colors.grey[400]),
                    )
                  : Icon(Icons.image, color: Colors.grey[400]),
            ),
          ),
          const SizedBox(width: 12),

          // Center: Texts
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 3. UI Updates applying "$diseaseName ($confidence)" mapping
                Text(
                  '$diseaseName ($confidence)',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF212121),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  date,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Color(0xFF757575),
                  ),
                ),
              ],
            ),
          ),

          // Right: Status Badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: ShapeDecoration(
              color: isInfected
                  ? const Color(0xFFE53935)
                  : const Color(0xFF43A047),
              shape: const StadiumBorder(),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.check_circle, color: Colors.white, size: 14),
                const SizedBox(width: 4),
                Text(
                  isInfected ? 'Infected' : 'Healthy',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
