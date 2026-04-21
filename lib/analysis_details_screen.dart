import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/history_provider.dart';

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
  // Configured data elements
  late String diagnosis;
  late String confidence;
  late List<String> treatmentPlan;

  @override
  void initState() {
    super.initState();
    if (widget.prediction != null) {
      // Overwrite with real database mapped data
      diagnosis = widget.prediction!['disease_name'] ?? "Unknown";
      confidence = widget.prediction!['confidence'] ?? "";
      
      try {
        final rawTreatment = widget.prediction!['treatment_plan'];
        if (rawTreatment != null && rawTreatment.toString().isNotEmpty) {
          treatmentPlan = List<String>.from(jsonDecode(rawTreatment));
        } else {
          treatmentPlan = [];
        }
      } catch (e) {
        treatmentPlan = [];
      }
    } else {
      // Fallback Dummy initial data
      diagnosis = "Tomato Late Blight";
      confidence = "95%";
      treatmentPlan = [
        "Remove and destroy infected leaves immediately.",
        "Apply a copper-based fungicide as a protective measure.",
        "Ensure good air circulation around plants.",
        "Avoid overhead watering to keep foliage dry."
      ];
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF00A859)),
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
            icon: const Icon(Icons.share, color: Color(0xFF00A859)),
            onPressed: () {},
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
                    // Image Container
                    Container(
                      decoration: BoxDecoration(
                        border: Border.all(color: const Color(0xFF00A859), width: 3.0),
                        borderRadius: BorderRadius.circular(16.0),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(13.0), // match border minus width
                        child: Image.file(
                          widget.imageFile,
                          height: 250,
                          width: double.infinity,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    const SizedBox(height: 24.0),

                    // Diagnosis Card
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
                              child: Icon(Icons.check, color: Color(0xFF81C784), size: 30),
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

                    // Treatment Plan Card
                    Container(
                      padding: const EdgeInsets.all(20.0),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16.0),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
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
                              Icon(Icons.eco, color: Color(0xFF00A859)),
                              SizedBox(width: 8.0),
                              Text(
                                'Treatment Plan',
                                style: TextStyle(
                                  color: Color(0xFF1B5E20), // Dark Green
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16.0),
                          ...treatmentPlan.map((step) => Padding(
                                padding: const EdgeInsets.only(bottom: 12.0),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text('• ', style: TextStyle(fontSize: 18, height: 1.2, color: Color(0xFF424242))),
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

            // Save to History Button
            if (widget.prediction == null)
              Padding(
                padding: const EdgeInsets.all(24.0),
                child: SizedBox(
                  width: double.infinity,
                  height: 56.0,
                  child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF00A859),
                    shape: const StadiumBorder(),
                    elevation: 0,
                  ),
                  onPressed: () async {
                    String serializedTreatment = jsonEncode(treatmentPlan);
                    await Provider.of<HistoryProvider>(context, listen: false).saveDiagnosis(
                      widget.imageFile.path,
                      diagnosis,
                      confidence,
                      serializedTreatment,
                    );
                    
                    if (context.mounted) {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Saved to History successfully!'),
                          backgroundColor: Color(0xFF00A859),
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
