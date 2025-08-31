import 'dart:io';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:project/Reusable/color.dart';
import 'package:project/Reusable/text_styles.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http; // Import the http package

class EditProfileScreen extends StatefulWidget {
  final Map<String, dynamic> user;
  const EditProfileScreen({super.key, required this.user});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _fullNameController;
  late final TextEditingController _ageController;
  late final TextEditingController _yearlyIncomeController;
  late final TextEditingController _emailController;

  String? _selectedGender;
  String? _selectedEducationLevel;
  String? _selectedOccupation;
  String? _selectedState;
  String? _selectedAreaType;
  String? _selectedCaste;
  String? _selectedDisability;
  File? _selectedImage;

  final List<String> _educationLevels = [
    'No education',
    'Primary (1-5)',
    'Secondary (6-10)',
    'Higher Secondary (11-12)',
    'Graduate',
    'Post Graduate',
  ];

  final List<String> _occupations = [
    'Farmer',
    'Agriculture labor',
    'Daily Wages worker',
    'Small Business Owner',
    'Private Employee',
    'Government Employee',
    'Student',
    'Unemployed',
    'Other',
  ];

  final List<String> _states = [
    'Andhra Pradesh',
    'Arunachal Pradesh',
    'Assam',
    'Bihar',
    'Chhattisgarh',
    'Goa',
    'Gujarat',
    'Haryana',
    'Himachal Pradesh',
    'Jharkhand',
    'Karnataka',
    'Kerala',
    'Madhya Pradesh',
    'Maharashtra',
    'Manipur',
    'Meghalaya',
    'Mizoram',
    'Nagaland',
    'Odisha',
    'Punjab',
    'Rajasthan',
    'Sikkim',
    'Tamil Nadu',
    'Telangana',
    'Tripura',
    'Uttar Pradesh',
    'Uttarakhand',
    'West Bengal',
  ];

  final List<String> _areaTypes = ['Rural', 'Urban'];

  final List<String> _castes = [
    'General',
    'OBC',
    'SC',
    'ST',
    'Prefer not to say',
  ];

  final List<String> _disabilityOptions = ['Yes', 'No'];

  @override
  void initState() {
    super.initState();
    final user = widget.user;
    _fullNameController = TextEditingController(text: user['fullName'] ?? '');
    _ageController = TextEditingController(text: user['age']?.toString() ?? '');
    _yearlyIncomeController = TextEditingController(text: user['yearlyIncome']?.toString() ?? '');
    _emailController = TextEditingController(text: user['email'] ?? '');

    _selectedGender = user['gender'];
    _selectedEducationLevel = user['educationLevel'];
    _selectedOccupation = user['occupation'];
    _selectedState = user['state'];
    _selectedAreaType = user['areatype'];
    _selectedCaste = user['caste'];
    _selectedDisability = (user['disability'] == true) ? 'Yes' : 'No';

    _loadProfileImage();
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _ageController.dispose();
    _yearlyIncomeController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _loadProfileImage() async {
    final prefs = await SharedPreferences.getInstance();
    final imagePath = prefs.getString('profileImagePath');
    if (imagePath != null && File(imagePath).existsSync()) {
      setState(() {
        _selectedImage = File(imagePath);
      });
    }
  }

  Future<void> _pickImage() async {
    final pickedFile = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('profileImagePath', pickedFile.path);

      setState(() {
        _selectedImage = File(pickedFile.path);
      });
    }
  }

  void _saveChanges() async {
    if (_formKey.currentState!.validate()) {
      // Show a loading indicator
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Row(
            children: [
              CircularProgressIndicator(color: Colors.white),
              SizedBox(width: 20),
              Text("Saving changes..."),
            ],
          ),
          duration: Duration(seconds: 1),
        ),
      );

      final Map<String, dynamic> updatedUserData = {
        "fullName": _fullNameController.text,
        "age": int.tryParse(_ageController.text),
        "gender": _selectedGender,
        "yearlyIncome": int.tryParse(_yearlyIncomeController.text),
        "educationLevel": _selectedEducationLevel,
        "occupation": _selectedOccupation,
        "state": _selectedState,
        "areatype": _selectedAreaType,
        "caste": _selectedCaste,
        "disability": _selectedDisability == 'Yes' ? true : false,
        // The email is used as a path parameter, not in the body.
        // "email": _emailController.text,
      };

      try {
        // Construct the URL with the email
        final String email = _emailController.text;
        final Uri url = Uri.parse('https://springbootbackend-uehr.onrender.com/api/users/by-email/$email');

        // Send a PUT request
        final response = await http.put(
          url,
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode(updatedUserData),
        );

        if (response.statusCode == 200) {
          // Success
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Profile changes saved successfully!")),
          );
          // Pop the screen after successful update
          Navigator.pop(context);
        } else {
          // Handle API errors
          print('Failed to update profile. Status code: ${response.statusCode}');
          print('Response body: ${response.body}');
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text("Failed to save changes. Error: ${response.statusCode}"),
              backgroundColor: Colors.red,
            ),
          );
        }
      } catch (e) {
        // Handle network/other errors
        print('An error occurred: $e');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("An error occurred: $e"),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    const whiteColor = Colors.white;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Edit Profile",
          style: MyTextStyle.f20(
            whiteColor,
            weight: FontWeight.bold,
          ),
        ),
        leading: IconButton(
          onPressed: () {
            Navigator.pop(context);
          },
          icon: const Icon(Icons.arrow_back_ios),
          color: whiteColor,
        ),
        centerTitle: true,
        backgroundColor: appPrimaryColor,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              const SizedBox(height: 20),
              Center(
                child: Stack(
                  children: [
                    CircleAvatar(
                      radius: 55,
                      backgroundColor: appPrimaryColor,
                      backgroundImage: _selectedImage != null
                          ? FileImage(_selectedImage!)
                          : null,
                      child: _selectedImage == null
                          ? Text(
                        _fullNameController.text.isNotEmpty
                            ? _fullNameController.text[0].toUpperCase()
                            : '?',
                        style: const TextStyle(
                          fontSize: 40,
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      )
                          : null,
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: GestureDetector(
                        onTap: _pickImage,
                        child: Container(
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: appPrimaryColor,
                          ),
                          padding: const EdgeInsets.all(6),
                          child: const Icon(
                            Icons.edit,
                            size: 18,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              _buildSectionTitle('Personal Information'),
              _buildTextFormField(
                controller: _fullNameController,
                labelText: 'Full Name',
                validator: (value) => value!.isEmpty ? 'Please enter your full name' : null,
              ),
              const SizedBox(height: 12),
              // --- CHANGE 1: Make Email TextFormField read-only ---
              _buildTextFormField(
                controller: _emailController,
                labelText: 'Email Address',
                keyboardType: TextInputType.emailAddress,
                readOnly: true, // Make it read-only
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Email is required'; // The value should not be empty
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              _buildTextFormField(
                controller: _ageController,
                labelText: 'Age',
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter your age';
                  }
                  if (int.tryParse(value) == null || int.parse(value) < 18) {
                    return 'Please enter a valid age (18+)';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              _buildGenderRadioButtons(),
              const SizedBox(height: 12),
              _buildTextFormField(
                controller: _yearlyIncomeController,
                labelText: 'Yearly Income of Family',
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter yearly income';
                  }
                  if (double.tryParse(value) == null) {
                    return 'Please enter a valid number';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              _buildSectionTitle('Education & Occupation'),
              _buildDropdown(
                'Education Level',
                _selectedEducationLevel,
                _educationLevels,
                    (value) => setState(() => _selectedEducationLevel = value),
              ),
              const SizedBox(height: 12),
              _buildDropdown(
                'Occupation',
                _selectedOccupation,
                _occupations,
                    (value) => setState(() => _selectedOccupation = value),
              ),
              const SizedBox(height: 20),
              _buildSectionTitle('Location'),
              _buildDropdown(
                'State',
                _selectedState,
                _states,
                    (value) => setState(() => _selectedState = value),
              ),
              const SizedBox(height: 12),
              _buildDropdown(
                'Area Type',
                _selectedAreaType,
                _areaTypes,
                    (value) => setState(() => _selectedAreaType = value),
              ),
              const SizedBox(height: 20),
              _buildSectionTitle('Others'),
              _buildOptionalDropdown(
                'Caste',
                _selectedCaste,
                _castes,
                    (value) => setState(() => _selectedCaste = value),
              ),
              const SizedBox(height: 12),
              _buildDropdown(
                'Disability',
                _selectedDisability,
                _disabilityOptions,
                    (value) => setState(() => _selectedDisability = value),
              ),
              const SizedBox(height: 30),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: appPrimaryColor,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                onPressed: _saveChanges,
                child: const Text(
                  "Save Changes",
                  style: TextStyle(fontSize: 16, color: Colors.white, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8.0),
    child: Text(
      title,
      style: const TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.bold,
        color: appPrimaryColor,
      ),
    ),
  );

  Widget _buildGenderRadioButtons() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Text(
        'Gender',
        style: TextStyle(fontWeight: FontWeight.bold, color: appPrimaryColor),
      ),
      RadioListTile<String>(
        title: const Text('Male'),
        value: 'Male',
        groupValue: _selectedGender,
        onChanged: (value) => setState(() => _selectedGender = value),
      ),
      RadioListTile<String>(
        title: const Text('Female'),
        value: 'Female',
        groupValue: _selectedGender,
        onChanged: (value) => setState(() => _selectedGender = value),
      ),
      RadioListTile<String>(
        title: const Text('Other'),
        value: 'Other',
        groupValue: _selectedGender,
        onChanged: (value) => setState(() => _selectedGender = value),
      ),
    ],
  );

  Widget _buildTextFormField({
    required TextEditingController controller,
    required String labelText,
    TextInputType keyboardType = TextInputType.text,
    bool readOnly = false, // Added readOnly parameter
    String? Function(String?)? validator,
  }) =>
      TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        readOnly: readOnly, // Use the new parameter
        decoration: InputDecoration(
          labelText: labelText,
          labelStyle: const TextStyle(color: appPrimaryColor),
          enabledBorder: const OutlineInputBorder(
            borderSide: BorderSide(color: appPrimaryColor, width: 1.0),
          ),
          focusedBorder: const OutlineInputBorder(
            borderSide: BorderSide(color: appPrimaryColor, width: 2.0),
          ),
          border: const OutlineInputBorder(),
          hintStyle: const TextStyle(color: appPrimaryColor),
        ),
        cursorColor: appPrimaryColor,
        validator: validator,
      );

  Widget _buildDropdown(
      String label,
      String? selectedValue,
      List<String> items,
      ValueChanged<String?> onChanged,
      ) =>
      DropdownButtonFormField<String>(
        value: selectedValue,
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: appPrimaryColor),
          enabledBorder: const OutlineInputBorder(
            borderSide: BorderSide(color: appPrimaryColor, width: 1.0),
          ),
          focusedBorder: const OutlineInputBorder(
            borderSide: BorderSide(color: appPrimaryColor, width: 2.0),
          ),
          border: const OutlineInputBorder(),
        ),
        items: items
            .map((String value) => DropdownMenuItem<String>(value: value, child: Text(value)))
            .toList(),
        onChanged: onChanged,
        validator: (value) => value == null ? 'Please select a $label' : null,
      );

  Widget _buildOptionalDropdown(
      String label,
      String? selectedValue,
      List<String> items,
      ValueChanged<String?> onChanged,
      ) =>
      DropdownButtonFormField<String>(
        value: selectedValue,
        decoration: InputDecoration(
          labelText: '$label (Optional)',
          labelStyle: const TextStyle(color: appPrimaryColor),
          enabledBorder: const OutlineInputBorder(
            borderSide: BorderSide(color: appPrimaryColor, width: 1.0),
          ),
          focusedBorder: const OutlineInputBorder(
            borderSide: BorderSide(color: appPrimaryColor, width: 2.0),
          ),
          border: const OutlineInputBorder(),
        ),
        items: items
            .map((String value) => DropdownMenuItem<String>(value: value, child: Text(value)))
            .toList(),
        onChanged: onChanged,
      );
}