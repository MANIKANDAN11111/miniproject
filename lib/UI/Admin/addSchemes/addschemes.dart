import 'dart:convert';
import 'package:flutter/material.dart';

// Corrected import: added 'as http' to resolve the 'http' reference error
import 'package:http/http.dart' as http;
import 'package:project/Reusable/color.dart';

// Placeholder for appPrimaryColor since the original import is not available
// If your original import is working, this line can be removed.
const Color appPrimaryColor = Colors.blue;

class AddSchemeScreen extends StatefulWidget {
  const AddSchemeScreen({super.key});

  @override
  State<AddSchemeScreen> createState() => _AddSchemeScreenState();
}

class _AddSchemeScreenState extends State<AddSchemeScreen> {
  final _formKey = GlobalKey<FormState>();

  // Controllers for all required fields based on the database table
  final TextEditingController _schemeNameController = TextEditingController();
  final TextEditingController _departmentNameController = TextEditingController();
  final TextEditingController _benefitsController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _eligibilityController = TextEditingController(); // JSON
  final TextEditingController _requiredDocsController = TextEditingController(); // JSON
  final TextEditingController _stateController = TextEditingController();
  final TextEditingController _statusController = TextEditingController();
  final TextEditingController _whereToApplyController = TextEditingController();

  bool _isSubmitting = false;

  @override
  void dispose() {
    _schemeNameController.dispose();
    _departmentNameController.dispose();
    _benefitsController.dispose();
    _descriptionController.dispose();
    _eligibilityController.dispose();
    _requiredDocsController.dispose();
    _stateController.dispose();
    _statusController.dispose();
    _whereToApplyController.dispose();
    super.dispose();
  }

  // --- Utility for JSON validation ---
  bool _isJsonValid(String str) {
    if (str.isEmpty) return true;
    try {
      json.decode(str.trim());
      return true;
    } catch (e) {
      return false;
    }
  }

  // --- API Submission Function ---
  Future<void> _addScheme() async {
    if (!_formKey.currentState!.validate()) return;

    // Check JSON fields for validity
    if (!_isJsonValid(_eligibilityController.text)) {
      _showSnackbar("Eligibility must be valid JSON.", Colors.orange);
      return;
    }
    if (!_isJsonValid(_requiredDocsController.text)) {
      _showSnackbar("Required Documents must be valid JSON.", Colors.orange);
      return;
    }

    setState(() => _isSubmitting = true);

    const url = "https://springbootbackend-uehr.onrender.com/api/schemes";

    // 🏆 FIX: Decode the nested JSON strings into Dart objects (Map/List) first.
    // This resolves the 400 Bad Request by ensuring Spring Boot receives a
    // JSON Object for eligibility and a JSON Array for requiredDocuments.
    dynamic eligibilityData = _eligibilityController.text.trim().isEmpty
        ? null
        : json.decode(_eligibilityController.text.trim());

    dynamic requiredDocsData = _requiredDocsController.text.trim().isEmpty
        ? null
        : json.decode(_requiredDocsController.text.trim());

    // Using camelCase keys for Spring Boot object binding (e.g., schemeName)
    final body = jsonEncode({
      "schemeName": _schemeNameController.text.trim(),
      "departmentName": _departmentNameController.text.trim(),
      "benefits": _benefitsController.text.trim(),
      "description": _descriptionController.text.trim(),
      "eligibility": eligibilityData,
      "requiredDocuments": requiredDocsData, // Must be a JSON Array for List<String>
      "state": _stateController.text.trim(),
      "status": _statusController.text.trim(),
      "whereToApply": _whereToApplyController.text.trim(),
    });

    // DEBUGGING STEP 1: Print the request being sent
    print('Sending POST Request to: $url');
    print('Request Body (Final Payload): $body');


    try {
      final response = await http.post(
        Uri.parse(url),
        headers: {"Content-Type": "application/json"},
        body: body,
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        _showSnackbar("Scheme added successfully! (Status: ${response.statusCode})", Colors.green);
        _resetForm();
      } else {
        // DEBUGGING STEP 2: Print the full response for errors
        String errorMessage = "Failed to add scheme. Status: ${response.statusCode}";
        if (response.body.isNotEmpty) {
          print("Full Error Response Body: ${response.body}");
          // Provide a snippet of the error to the user
          String bodySnippet = response.body.length > 50 ? response.body.substring(0, 50) + "..." : response.body;
          errorMessage += "\nError: $bodySnippet";
        }

        _showSnackbar(errorMessage, Colors.red);

      }
    } catch (e) {
      _showSnackbar("Network Error: $e", Colors.red);
      print("Catch Block Error (usually connectivity issue): $e");
    } finally {
      setState(() => _isSubmitting = false);
    }
  }

  void _showSnackbar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
        duration: const Duration(seconds: 5),
      ),
    );
  }

  void _resetForm() {
    _formKey.currentState!.reset();
    _schemeNameController.clear();
    _departmentNameController.clear();
    _benefitsController.clear();
    _descriptionController.clear();
    _eligibilityController.clear();
    _requiredDocsController.clear();
    _stateController.clear();
    _statusController.clear();
    _whereToApplyController.clear();
  }


  // --- Helper for Text Input Fields ---
  Widget _buildTextField(
      TextEditingController controller, String label, {int maxLines = 1, String? hint, bool isRequired = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
          filled: true,
          fillColor: Colors.grey[50],
        ),
        validator: (value) {
          if (isRequired && (value == null || value.trim().isEmpty)) {
            return 'Please enter the $label';
          }
          return null;
        },
      ),
    );
  }

  // --- Helper for JSON Input Fields ---
  Widget _buildJsonField(TextEditingController controller, String label) {
    // Note: The hint text has been updated to clarify the format needed for List<String>
    String hintText = label.contains("Eligibility")
        ? 'Enter valid JSON object (e.g., {"min_age": 18})'
        : 'Enter valid JSON array of strings (e.g., ["Aadhaar", "Work ID"])';

    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: TextFormField(
        controller: controller,
        maxLines: 5,
        decoration: InputDecoration(
          labelText: label,
          hintText: hintText,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
          filled: true,
          fillColor: Colors.amber[50],
        ),
        validator: (value) {
          if (value != null && value.isNotEmpty && !_isJsonValid(value)) {
            return 'Input must be valid JSON format.';
          }
          return null;
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(
        title: const Text("Add New Scheme", style: TextStyle(color: Colors.white)),
        centerTitle: true,
        backgroundColor: appPrimaryColor,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                "Scheme Details",
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.black87),
              ),
              const Divider(height: 20),

              // Basic Scheme Details
              _buildTextField(_schemeNameController, "Scheme Name", isRequired: true),
              _buildTextField(_departmentNameController, "Department Name", isRequired: true),

              // Descriptive Fields
              _buildTextField(_benefitsController, "Benefits", maxLines: 3),
              _buildTextField(_descriptionController, "Description", maxLines: 5),

              const SizedBox(height: 10),
              const Text(
                "JSON Fields (Optional: Enter valid JSON)",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.orange),
              ),
              const Divider(height: 10),

              // JSON Fields
              _buildJsonField(_eligibilityController, "Eligibility (JSON)"),
              _buildJsonField(_requiredDocsController, "Required Documents (JSON)"),

              const SizedBox(height: 10),
              const Text(
                "Administrative Details",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.black54),
              ),
              const Divider(height: 10),

              // Administrative Fields
              _buildTextField(_stateController, "State"),
              _buildTextField(_statusController, "Status (e.g., Active, Draft)"),
              _buildTextField(_whereToApplyController, "Where to Apply (URL/Address)"),

              const SizedBox(height: 30),

              // Submit Button
              SizedBox(
                height: 55,
                child: ElevatedButton.icon(
                  onPressed: _isSubmitting ? null : _addScheme,
                  icon: _isSubmitting
                      ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 3),
                  )
                      : const Icon(Icons.add_box_outlined, color: Colors.white),
                  label: Text(
                    _isSubmitting ? "Adding Scheme..." : "Add Scheme",
                    style: const TextStyle(fontSize: 18, color: Colors.white),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: appPrimaryColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}