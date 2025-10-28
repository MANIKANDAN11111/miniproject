import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

import '../../../Reusable/color.dart'; // Required for date formatting


class FeedbackModel {
  final int id;
  final String name;
  final String email;
  final int rating;
  final String experience;
  final DateTime submissionDate;

  FeedbackModel({
    required this.id,
    required this.name,
    required this.email,
    required this.rating,
    required this.experience,
    required this.submissionDate,
  });

  factory FeedbackModel.fromJson(Map<String, dynamic> json) {
    return FeedbackModel(
      id: json['id'] ?? 0,
      name: json['name'] ?? 'N/A',
      email: json['email'] ?? 'N/A',
      rating: json['rating'] ?? 0,
      experience: json['experience'] ?? 'No experience provided.',
      submissionDate: DateTime.tryParse(json['submissionDate'] ?? '') ?? DateTime.now(),
    );
  }
}

// ---------------------------------------------------------------------------------

class FeedbackListScreen extends StatefulWidget {
  // If you are fetching ALL feedbacks, the userEmail might not be strictly needed,
  // but we keep it here if it's required by your navigation structure.
  final String? userEmail;

  const FeedbackListScreen({super.key, this.userEmail});

  @override
  State<FeedbackListScreen> createState() => _FeedbackListScreenState();
}

class _FeedbackListScreenState extends State<FeedbackListScreen> {
  late Future<List<FeedbackModel>> _feedbackFuture;

  @override
  void initState() {
    super.initState();
    _feedbackFuture = _fetchFeedbacks();
  }

  // --- API Fetch Function (MODIFIED) ---
  Future<List<FeedbackModel>> _fetchFeedbacks() async {
    // The URL is now the general endpoint for ALL feedbacks
    final url = Uri.parse("https://springbootbackend-uehr.onrender.com/api/feedback");

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        // The API should return a JSON array of feedback objects
        List<dynamic> feedbackJson = jsonDecode(utf8.decode(response.bodyBytes));

        if (feedbackJson.isEmpty) {
          return []; // Return empty list if no feedback found
        }

        // Map the JSON data to FeedbackModel objects
        return feedbackJson
            .map((json) => FeedbackModel.fromJson(json))
            .toList();
      } else {
        // Handle server errors
        throw Exception("Failed to load feedbacks. Status: ${response.statusCode}");
      }
    } catch (e) {
      // Handle network errors
      throw Exception("Error fetching data: $e");
    }
  }

  // --- Widget Builders ---

  Widget _buildRatingStars(int rating) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (index) {
        return Icon(
          Icons.star_rounded,
          size: 18,
          color: index < rating ? Colors.amber : Colors.grey.shade400,
        );
      }),
    );
  }

  Widget _buildFeedbackCard(FeedbackModel feedback) {
    final dateFormat = DateFormat('MMM dd, yyyy h:mm a');

    return Card(
      elevation: 2,
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Row for Rating and Date
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildRatingStars(feedback.rating),
                Text(
                  dateFormat.format(feedback.submissionDate),
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Experience Text
            Text(
              feedback.experience,
              style: const TextStyle(fontSize: 15, color: Colors.black87),
            ),
            const SizedBox(height: 12),

            // Divider and Footer (Name/Email)
            Divider(color: Colors.grey.shade300, height: 1),
            const SizedBox(height: 8),

            Text(
              // Display both name and email for context since this is the ALL list
              "Submitted by: ${feedback.name} (${feedback.email})",
              style: TextStyle(
                fontSize: 12,
                fontStyle: FontStyle.italic,
                color: appPrimaryColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("All User Feedbacks", style: TextStyle(color: Colors.white)),
        centerTitle: true,
        backgroundColor: appPrimaryColor,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: FutureBuilder<List<FeedbackModel>>(
        future: _feedbackFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: appPrimaryColor));
          } else if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error_outline, color: Colors.red, size: 40),
                    const SizedBox(height: 10),
                    Text(
                      "Could not load data:\n${snapshot.error}",
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.red),
                    ),
                  ],
                ),
              ),
            );
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.rate_review_outlined, color: Colors.grey, size: 50),
                  SizedBox(height: 10),
                  Text("No feedback has been submitted yet.",
                      style: TextStyle(fontSize: 16, color: Colors.grey)),
                ],
              ),
            );
          } else {
            // Data successfully loaded
            final feedbacks = snapshot.data!;
            return ListView.builder(
              itemCount: feedbacks.length,
              itemBuilder: (context, index) {
                return _buildFeedbackCard(feedbacks[index]);
              },
            );
          }
        },
      ),
    );
  }
}