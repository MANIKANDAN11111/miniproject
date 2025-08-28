import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:project/ModelClass/Schemes/getSchemesModel.dart';
import 'package:project/Reusable/color.dart';

// ------------------------- Main State Grid Screen -------------------------
class StateGridScreen extends StatelessWidget {
  const StateGridScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const StateGridView();
  }
}

class StateGridView extends StatefulWidget {
  const StateGridView({super.key});

  @override
  State<StateGridView> createState() => _StateGridViewState();
}

class _StateGridViewState extends State<StateGridView> {
  final List<String> states = [
    'Andhra Pradesh', 'Arunachal Pradesh', 'Assam', 'Bihar', 'Chhattisgarh',
    'Goa', 'Gujarat', 'Haryana', 'Himachal Pradesh', 'Jharkhand', 'Karnataka',
    'Kerala', 'Madhya Pradesh', 'Maharashtra', 'Manipur', 'Meghalaya',
    'Mizoram', 'Nagaland', 'Odisha', 'Punjab', 'Rajasthan', 'Sikkim',
    'Tamil Nadu', 'Telangana', 'Tripura', 'Uttar Pradesh', 'Uttarakhand',
    'West Bengal',
    // Union Territories
    'Andaman and Nicobar Islands', 'Chandigarh',
    'Dadra and Nagar Haveli and Daman and Diu',
    'Delhi', 'Jammu and Kashmir', 'Ladakh', 'Lakshadweep', 'Puducherry'
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(12.0),
      child: GridView.builder(
        itemCount: states.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 3.2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
        ),
        itemBuilder: (context, index) {
          return GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => StateSchemeScreen(
                    stateName: states[index],
                  ),
                ),
              );
            },
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.2),
                    blurRadius: 6,
                    spreadRadius: 2,
                    offset: const Offset(2, 3),
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        states[index],
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const Icon(Icons.arrow_forward_ios, size: 18, color: Colors.grey),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

// ------------------------- New Page to Show State Schemes -------------------------
class StateSchemeScreen extends StatelessWidget {
  final String stateName;
  StateSchemeScreen({super.key, required this.stateName});

  final dio = Dio();

  Future<List<GetSchemesModel>> fetchSchemes(String stateName) async {
    try {
      final url = "https://springbootbackend-uehr.onrender.com/api/schemes?state=$stateName";
      final response = await dio.get(url);
      if (response.statusCode == 200) {
        final List<dynamic> jsonData = response.data;
        return jsonData.map((item) => GetSchemesModel.fromJson(item)).toList();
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
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "$stateName Schemes",
          style: const TextStyle(color: Colors.white, fontFamily: 'Times New Roman'),
        ),
        centerTitle: true,
        backgroundColor: appPrimaryColor,
        leading: IconButton(
          onPressed: () {
            Navigator.pop(context);
          },
          icon: const Icon(Icons.arrow_back_ios),
          color: whiteColor,
        ),
      ),
      body: FutureBuilder<List<GetSchemesModel>>(
        future: fetchSchemes(stateName),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(
              child: Text(
                "Error: ${snapshot.error}",
                style: const TextStyle(color: Colors.red),
              ),
            );
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text("No schemes available for this state."));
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

// ------------------------- Helper Widgets -------------------------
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
