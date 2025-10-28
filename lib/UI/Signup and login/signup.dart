import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:project/Reusable/color.dart';
import 'package:project/UI/Signup and login/login.dart';

class SignupPage extends StatefulWidget {
  const SignupPage({Key? key}) : super(key: key);

  @override
  State<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> {
  final _formKey = GlobalKey<FormState>();

  // Controllers
  final TextEditingController _fullNameController = TextEditingController();
  final TextEditingController _ageController = TextEditingController();
  final TextEditingController _yearlyIncomeController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
  TextEditingController();
  final TextEditingController _emailController = TextEditingController();

  // Selected values
  String? _selectedGender;
  String? _selectedEducationLevel;
  String? _selectedOccupation;
  String? _selectedState;
  String? _selectedAreaType;
  String? _selectedCaste;
  String? _selectedDisability;

  // Dropdown data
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
  void dispose() {
    _fullNameController.dispose();
    _ageController.dispose();
    _yearlyIncomeController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (_formKey.currentState!.validate() &&
        _selectedGender != null &&
        _selectedEducationLevel != null &&
        _selectedOccupation != null &&
        _selectedState != null &&
        _selectedAreaType != null &&
        _selectedDisability != null) {

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Processing Registration...")),
      );

      final Map<String, dynamic> userData = {
        "fullName": _fullNameController.text.trim(),
        "age": int.parse(_ageController.text.trim()),
        "gender": _selectedGender,
        "yearlyIncome": int.parse(_yearlyIncomeController.text.trim()),
        "educationLevel": _selectedEducationLevel,
        "occupation": _selectedOccupation,
        "state": _selectedState,
        "areatype": _selectedAreaType,
        "caste": _selectedCaste,
        "disability": _selectedDisability == 'Yes' ? true : false,
        "password": _passwordController.text.trim(),
        "email": _emailController.text.trim(),
      };

      try {
        final dio = Dio();

        final response = await dio.post(
          "https://springbootbackend-uehr.onrender.com/api/users",
          data: userData,
          options: Options(headers: {
            "Content-Type": "application/json",
          }),
        );

        if (response.statusCode == 200 || response.statusCode == 201) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('✅ User registered successfully!')),
          );
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const LoginPage()),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('❌ Failed: ${response.data}')),
          );
        }
      } on DioException catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '⚠️ API Error [${e.response?.statusCode}]: '
                  '${e.response?.data ?? e.message}',
            ),
          ),
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Unexpected Error: $e')),
        );
      }
    } else {
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      _formKey.currentState!.validate();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Schemes Detection and Awareness',
          style: TextStyle(
            fontFamily: 'Times new Roman',
            fontWeight: FontWeight.bold,
            fontSize: 16,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
        backgroundColor: appPrimaryColor,
        automaticallyImplyLeading: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Card(
          color: Colors.white,
          elevation: 4.0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10.0),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'SIGNUP',
                    style: TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                      color: appPrimaryColor,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 20),
                  _buildSectionTitle('Personal Information'),
                  _buildTextFormField(
                    controller: _fullNameController,
                    labelText: 'Full Name',
                    validator: (value) =>
                    value!.isEmpty ? 'Please enter your full name' : null,
                  ),
                  const SizedBox(height: 10),
                  _buildTextFormField(
                    controller: _emailController,
                    labelText: 'Email Address',
                    keyboardType: TextInputType.emailAddress,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter your email address';
                      }
                      if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(value)) {
                        return 'Please enter a valid email';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 10),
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
                  const SizedBox(height: 10),
                  _buildGenderRadioButtons(),
                  const SizedBox(height: 10),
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
                  const SizedBox(height: 10),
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
                  const SizedBox(height: 10),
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
                  const SizedBox(height: 10),
                  _buildDropdown(
                    'Disability',
                    _selectedDisability,
                    _disabilityOptions,
                        (value) => setState(() => _selectedDisability = value),
                  ),
                  const SizedBox(height: 20),
                  _buildTextFormField(
                    controller: _passwordController,
                    labelText: 'Password',
                    obscureText: true,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter a password';
                      }
                      if (value.length < 6) {
                        return 'Password must be at least 6 characters long';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 10),
                  _buildTextFormField(
                    controller: _confirmPasswordController,
                    labelText: 'Confirm Password',
                    obscureText: true,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please confirm your password';
                      }
                      if (value != _passwordController.text) {
                        return 'Passwords do not match';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: _register,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: appPrimaryColor,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text(
                      'Register',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const LoginPage(),
                        ),
                      );
                    },
                    child: const Text('Already have an account? Login'),
                  ),
                ],
              ),
            ),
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
        style:
        TextStyle(fontWeight: FontWeight.bold, color: appPrimaryColor),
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
    bool obscureText = false,
    String? Function(String?)? validator,
  }) =>
      TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        obscureText: obscureText,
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
            .map((String value) =>
            DropdownMenuItem<String>(value: value, child: Text(value)))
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
            .map((String value) =>
            DropdownMenuItem<String>(value: value, child: Text(value)))
            .toList(),
        onChanged: onChanged,
      );
}