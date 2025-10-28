import 'package:flutter/material.dart';
import 'package:dio/dio.dart';

import '../../Reusable/color.dart';
// Assuming the correct path to your model and colors
// You may need to adjust these imports based on your file structure
// import 'package:project/ModelClass/Schemes/getSchemesModel.dart';
// import 'package:project/Reusable/color.dart';

class Eligibility {
  final String? age;
  final String? gender;
  final String? license;
  final String? education;
  final String? residence;
  final String? annualIncome;
  final bool? onePerHousehold;
  final String? category; // Used for caste/category check

  Eligibility({
    this.age,
    this.gender,
    this.license,
    this.education,
    this.residence,
    this.annualIncome,
    this.onePerHousehold,
    this.category,
  });

  factory Eligibility.fromJson(Map<String, dynamic> json) => Eligibility(
    age: json['age'],
    gender: json['gender'],
    category: json['category'],
    // Add other fields from your actual model here
  );
}

// Mock GetSchemesModel
class GetSchemesModel {
  final String? schemeName;
  final String? state;
  final String? departmentName;
  final String? description;
  final String? benefits;
  final Eligibility? eligibility;
  final List<String>? requiredDocuments;
  final String? whereToApply;

  GetSchemesModel({
    this.schemeName,
    this.state,
    this.departmentName,
    this.description,
    this.benefits,
    this.eligibility,
    this.requiredDocuments,
    this.whereToApply,
  });

  factory GetSchemesModel.fromJson(Map<String, dynamic> json) => GetSchemesModel(
    schemeName: json['schemeName'],
    state: json['state'],
    departmentName: json['departmentName'],
    description: json['description'],
    benefits: json['benefits'],
    eligibility: json['eligibility'] != null ? Eligibility.fromJson(json['eligibility']) : null,
    requiredDocuments: json['requiredDocuments'] != null ? List<String>.from(json['requiredDocuments']) : null,
    whereToApply: json['whereToApply'],
  );
}

class SuggestScreen extends StatelessWidget {
  final Map<String, dynamic> user;
   SuggestScreen({super.key, required this.user});

  final dio = Dio();

  // Core logic to fetch and filter eligible schemes based on user details
  Future<List<GetSchemesModel>> fetchEligibleSchemes(Map<String, dynamic> userDetails) async {
    try {
      // Use your actual API endpoint
      const url = "https://springbootbackend-uehr.onrender.com/api/schemes";
      final response = await dio.get(url);

      if (response.statusCode == 200) {
        final List<dynamic> jsonData = response.data;
        final allSchemes = jsonData.map((item) => GetSchemesModel.fromJson(item)).toList();

        // Normalize user data for comparison (case-insensitive and trimmed)
        final normalizedUserState = (userDetails['state'] ?? userDetails['addressState'] ?? '').trim().toLowerCase();
        final normalizedUserCaste = (userDetails['caste'] ?? userDetails['category'] ?? '').trim().toLowerCase();
        final normalizedUserGender = (userDetails['gender'] ?? '').trim().toLowerCase();

        final eligibleSchemes = allSchemes.where((scheme) {
          final eligibility = scheme.eligibility;

          // --- A. State Check ---
          final schemeState = scheme.state?.trim().toLowerCase();
          final isStateEligible = schemeState == null ||
              schemeState.isEmpty ||
              schemeState == 'all india' ||
              schemeState == normalizedUserState;

          if (!isStateEligible) return false;

          // --- B. Caste/Category Check ---
          // If the scheme requires a specific category, the user's category must match.
          if (eligibility?.category != null && eligibility!.category!.isNotEmpty) {
            final schemeCategory = eligibility.category!.trim().toLowerCase();
            if (schemeCategory != normalizedUserCaste) {
              return false;
            }
          }

          // --- C. Gender Check ---
          // If the scheme requires a specific gender, the user's gender must match,
          // unless the scheme is marked as open to 'all'.
          if (eligibility?.gender != null && eligibility!.gender!.isNotEmpty) {
            final schemeGender = eligibility.gender!.trim().toLowerCase();
            if (schemeGender != 'all' && schemeGender != normalizedUserGender) {
              return false;
            }
          }

          // If all checks pass, the scheme is eligible.
          return true;
        }).toList();

        return eligibleSchemes;
      } else {
        throw Exception("Failed to load schemes with status code: ${response.statusCode}");
      }
    } on DioException catch (e) {
      throw Exception("Failed to load schemes: ${e.message}");
    } catch (e) {
      throw Exception("An unexpected error occurred: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    // Attempt to get the user's state (using common potential keys)
    final userState = user['state'] ?? user['addressState'] ?? '';
    final hasRequiredInfo = userState.isNotEmpty;

    // Display error if crucial info is missing
    if (!hasRequiredInfo) {
      return Scaffold(
        appBar: AppBar(
          title: const Text("Suggested Schemes", style: TextStyle(color: Colors.white)),
          backgroundColor: appPrimaryColor,
        ),
        body: const Center(
          child: Padding(
            padding: EdgeInsets.all(20.0),
            child: Text(
              "Your profile is incomplete. Please ensure your State is updated to see eligible schemes.",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Suggested Schemes for ${userState}",
          style: const TextStyle(color: Colors.white, fontFamily: 'Times New Roman'),
        ),
        centerTitle: true,
        backgroundColor: appPrimaryColor,
      ),
      body: FutureBuilder<List<GetSchemesModel>>(
        future: fetchEligibleSchemes(user),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(
              child: Text(
                "Error loading schemes: ${snapshot.error}",
                style: const TextStyle(color: Colors.red),
              ),
            );
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text("No eligible schemes found based on your profile details."));
          }
          final schemes = snapshot.data!;
          return ListView.builder(
            itemCount: schemes.length,
            itemBuilder: (context, index) {
              final scheme = schemes[index];
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                child: SchemeCard(scheme: scheme),
              );
            },
          );
        },
      ),
    );
  }
}

// -------------------------- HELPER WIDGETS --------------------------

IconData getDepartmentIcon(String? departmentName) {
  if (departmentName == null) return Icons.school;

  final lowerCaseName = departmentName.toLowerCase();
  if (lowerCaseName.contains('education') || lowerCaseName.contains('learning')) {
    return Icons.school;
  } else if (lowerCaseName.contains('social welfare') || lowerCaseName.contains('women and child')) {
    return Icons.group;
  } else if (lowerCaseName.contains('health')) {
    return Icons.medical_services;
  } else if (lowerCaseName.contains('finance')) {
    return Icons.monetization_on;
  } else if (lowerCaseName.contains('agriculture')) {
    return Icons.agriculture;
  } else if (lowerCaseName.contains('housing')) {
    return Icons.home;
  }
  return Icons.category;
}

class SchemeCard extends StatelessWidget {
  final GetSchemesModel scheme;
  const SchemeCard({super.key, required this.scheme});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Align(
              alignment: Alignment.topCenter,
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.lightBlue.withOpacity(0.1),
                ),
                child: Icon(
                  getDepartmentIcon(scheme.departmentName),
                  size: 40,
                  color: Colors.blue.shade800,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              scheme.schemeName ?? 'Scheme Name',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'State: ${scheme.state ?? 'N/A'}',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade600,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              scheme.description ?? 'No description available.',
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 12),
            if (scheme.benefits != null && scheme.benefits!.isNotEmpty)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Key Benefits:',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.check_circle_outline, size: 18, color: Colors.green.shade600),
                      const SizedBox(width: 8),
                      Expanded(child: Text(scheme.benefits!, style: const TextStyle(fontSize: 14))),
                    ],
                  ),
                ],
              ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      _showSchemeDetailsBottomSheet(context, scheme);
                    },
                    icon: const Icon(Icons.info_outline),
                    label: const Text('Details'),
                    style: ElevatedButton.styleFrom(
                      foregroundColor: Colors.blue.shade800,
                      backgroundColor: Colors.blue.shade50,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      // Handle the "Apply" button action here, e.g., open a web link
                    },
                    icon: const Icon(Icons.public, color: Colors.white),
                    label: const Text('Apply'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue.shade800,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showSchemeDetailsBottomSheet(BuildContext context, GetSchemesModel scheme) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return SchemeDetailsSheet(scheme: scheme);
      },
    );
  }
}

class SchemeDetailsSheet extends StatelessWidget {
  final GetSchemesModel scheme;
  const SchemeDetailsSheet({super.key, required this.scheme});

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.7,
      minChildSize: 0.5,
      maxChildSize: 0.9,
      expand: false,
      builder: (BuildContext context, ScrollController scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: SingleChildScrollView(
            controller: scrollController,
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      height: 5,
                      width: 50,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    scheme.schemeName ?? 'Scheme Details',
                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  const Divider(height: 30),
                  _buildSection(
                    title: 'Description',
                    content: scheme.description,
                  ),
                  _buildSection(
                    title: 'Benefits',
                    content: scheme.benefits,
                  ),
                  _buildSection(
                    title: 'Eligibility Criteria',
                    contentWidget: _buildEligibility(scheme.eligibility),
                  ),
                  _buildSection(
                    title: 'Required Documents',
                    contentWidget: _buildRequiredDocuments(scheme.requiredDocuments),
                  ),
                  _buildSection(
                    title: 'Where to Apply',
                    content: scheme.whereToApply,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildSection({required String title, String? content, Widget? contentWidget}) {
    if (content == null && contentWidget == null) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          content != null
              ? Text(content, style: const TextStyle(fontSize: 16))
              : contentWidget!,
        ],
      ),
    );
  }

  Widget _buildEligibility(Eligibility? eligibility) {
    if (eligibility == null) {
      return const Text('Not specified.', style: TextStyle(fontSize: 16));
    }
    final List<String> criteria = [];
    if (eligibility.age != null) criteria.add('Age: ${eligibility.age}');
    if (eligibility.gender != null) criteria.add('Gender: ${eligibility.gender}');
    if (eligibility.license != null) criteria.add('License: ${eligibility.license}');
    if (eligibility.education != null) criteria.add('Education: ${eligibility.education}');
    if (eligibility.residence != null) criteria.add('Residence: ${eligibility.residence}');
    if (eligibility.annualIncome != null) criteria.add('Annual Income: ${eligibility.annualIncome}');
    if (eligibility.category != null) criteria.add('Category: ${eligibility.category}');
    if (eligibility.onePerHousehold != null) criteria.add('One per household: ${eligibility.onePerHousehold! ? 'Yes' : 'No'}');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: criteria.map((c) => Padding(
        padding: const EdgeInsets.only(bottom: 4.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.check_circle_outline, size: 18, color: Colors.green),
            const SizedBox(width: 8),
            Expanded(child: Text(c, style: const TextStyle(fontSize: 16))),
          ],
        ),
      )).toList(),
    );
  }

  Widget _buildRequiredDocuments(List<String>? documents) {
    if (documents == null || documents.isEmpty) {
      return const Text('No documents specified.', style: TextStyle(fontSize: 16));
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: documents.map((doc) => Padding(
        padding: const EdgeInsets.only(bottom: 4.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.circle, size: 8, color: Colors.blueGrey),
            const SizedBox(width: 12),
            Expanded(child: Text(doc, style: const TextStyle(fontSize: 16))),
          ],
        ),
      )).toList(),
    );
  }
}