import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../../Reusable/color.dart';

class FeedbackScreen extends StatelessWidget {
  final String userEmail; // Pass from bottom navigation bar

  const FeedbackScreen({super.key, required this.userEmail});

  @override
  Widget build(BuildContext context) {
    return FeedbackScreenView(userEmail: userEmail);
  }
}

class FeedbackScreenView extends StatefulWidget {
  final String userEmail;

  const FeedbackScreenView({super.key, required this.userEmail});

  @override
  State<FeedbackScreenView> createState() => _FeedbackScreenViewState();
}

class _FeedbackScreenViewState extends State<FeedbackScreenView> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _experienceController = TextEditingController();
  int _rating = 0;
  bool _isSubmitting = false;

  @override
  void dispose() {
    // This is correct: Disposing controllers when the widget is permanently removed.
    _nameController.dispose();
    _experienceController.dispose();
    super.dispose();
  }

  Future<void> _submitFeedback() async {
    if (!_formKey.currentState!.validate()) return;
    if (_rating == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please select a star rating."),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    final url = Uri.parse("https://springbootbackend-uehr.onrender.com/api/feedback");

    final body = jsonEncode({
      "name": _nameController.text.trim(),
      "email": widget.userEmail,
      "rating": _rating,
      "experience": _experienceController.text.trim(),
    });

    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: body,
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        // Successfully submitted
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Feedback submitted successfully!"),
            backgroundColor: Colors.green,
          ),
        );

        // --- Logic to "Dispose" (Clear) Values after Successful Submission ---
        // 1. Clear the TextEditingControllers to empty the input fields
        _nameController.clear();
        _experienceController.clear();

        // 2. Reset the Form state to clear any validation error messages
        _formKey.currentState!.reset();

        // 3. Reset the Rating state
        setState(() => _rating = 0);
        // --------------------------------------------------------------------

      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Failed to submit feedback. Status: ${response.statusCode}"),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e"), backgroundColor: Colors.red),
      );
    } finally {
      setState(() => _isSubmitting = false);
    }
  }

  Widget _buildRatingStars() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(5, (index) {
        final starIndex = index + 1;
        return IconButton(
          icon: Icon(
            Icons.star_rounded,
            size: 32,
            color: starIndex <= _rating ? Colors.amber : Colors.grey.shade400,
          ),
          onPressed: () => setState(() => _rating = starIndex),
        );
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Feedback", style: TextStyle(color: Colors.white)),
        centerTitle: true,
        backgroundColor: appPrimaryColor,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Center(
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.2),
                  spreadRadius: 3,
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const Text(
                    "We value your feedback",
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Name Field
                  TextFormField(
                    controller: _nameController,
                    decoration: InputDecoration(
                      labelText: "Name",
                      filled: true,
                      fillColor: Colors.grey[100],
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                      prefixIcon: const Icon(Icons.person_outline),
                    ),
                    validator: (value) =>
                    value == null || value.isEmpty ? "Enter your name" : null,
                  ),
                  const SizedBox(height: 16),
                  // Email (read-only)
                  TextFormField(
                    initialValue: widget.userEmail,
                    decoration: InputDecoration(
                      labelText: "Email",
                      filled: true,
                      fillColor: Colors.grey[100],
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                      prefixIcon: const Icon(Icons.email_outlined),
                    ),
                    readOnly: true,
                  ),
                  const SizedBox(height: 16),

                  // Rating
                  const Text(
                    "Rate your experience",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 8),
                  _buildRatingStars(),
                  const SizedBox(height: 16),

                  // Experience
                  TextFormField(
                    controller: _experienceController,
                    maxLines: 5,
                    decoration: InputDecoration(
                      labelText: "Write your experience",
                      alignLabelWithHint: true,
                      filled: true,
                      fillColor: Colors.grey[100],
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    validator: (value) =>
                    value == null || value.isEmpty ? "Please share your experience" : null,
                  ),
                  const SizedBox(height: 25),

                  // Submit Button
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        backgroundColor: appPrimaryColor,
                        foregroundColor: Colors.white,
                        elevation: 4,
                      ),
                      onPressed: _isSubmitting ? null : _submitFeedback,
                      child: _isSubmitting
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text(
                        "Submit Feedback",
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 16),
                      ),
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
}