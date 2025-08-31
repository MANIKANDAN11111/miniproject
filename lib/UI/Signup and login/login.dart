import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:project/Reusable/color.dart';
import 'package:project/UI/Signup%20and%20login/signup.dart';
import 'package:project/UI/Home_screen/home_screen.dart';
import 'package:project/UI/buttomnavigationbar/buttomnavigation.dart';
import 'package:project/UI/Profile/profile_screen.dart'; // Import the profile page

class LoginPage extends StatefulWidget {
  const LoginPage({Key? key}) : super(key: key);

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _isAdminLogin = false; // State variable for the toggle switch

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (_formKey.currentState!.validate()) {
      final String email = _emailController.text.trim();
      final String password = _passwordController.text.trim();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Logging in...")),
      );

      final Map<String, dynamic> loginData = {
        "email": email,
        "password": password,
      };

      try {
        final dio = Dio();
        final response = await dio.post(
          "https://springbootbackend-uehr.onrender.com/api/users/login",
          data: loginData,
          options: Options(headers: {
            "Content-Type": "application/json",
          }),
        );

        if (response.statusCode == 200) {
          // --- MODIFIED CODE START ---
          // The response.data is a Map with "user" and "token" keys.
          // We need to extract just the "user" map to pass to the dashboard.
          final Map<String, dynamic> responseData = response.data;
          final Map<String, dynamic> userDetails = responseData['user'];
          // --- MODIFIED CODE END ---

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Login successful!')),
          );

          // Navigate to the next screen (e.g., DashboardScreen) and pass the user details
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
                builder: (context) => DashboardScreen(
                  user: userDetails, // Pass the extracted user details
                )),
          );
        }
      } on DioException catch (e) {
        String errorMessage = "Login failed. Please try again.";
        if (e.response != null) {
          if (e.response!.statusCode == 404) {
            errorMessage = "User not found with this email.";
          } else if (e.response!.statusCode == 401) {
            // Updated error message to be more specific for 401 status
            errorMessage = "Incorrect email or password.";
          } else {
            errorMessage = "API Error: ${e.response!.data}";
          }
        } else {
          errorMessage = "Network Error: ${e.message}";
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('❌ $errorMessage')),
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Unexpected Error: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text(
          'Benefit Detection and Awareness',
          style: TextStyle(
            fontFamily: 'Times new Roman',
            fontWeight: FontWeight.bold,
            fontSize: 16,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
        backgroundColor: appPrimaryColor,
      ),
      body: Stack(
        children: [
          // The main content of the page, centered
          Center(
            child: SingleChildScrollView(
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
                          'LOGIN',
                          style: TextStyle(
                            fontSize: 30,
                            fontWeight: FontWeight.bold,
                            color: appPrimaryColor,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 20),
                        _buildTextFormField(
                          controller: _emailController,
                          labelText: 'Email',
                          keyboardType: TextInputType.emailAddress,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please enter your email';
                            }
                            if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(value)) {
                              return 'Please enter a valid email address';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 10),
                        _buildTextFormField(
                          controller: _passwordController,
                          labelText: 'Password',
                          obscureText: true,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please enter a password';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 20),
                        ElevatedButton(
                          onPressed: _isAdminLogin ? null : _login, // Disable button if admin login is on
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _isAdminLogin ? Colors.grey : appPrimaryColor,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child: const Text(
                            'Login',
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
                                  builder: (context) => const SignupPage()),
                            );
                          },
                          child: const Text("Don't have an account? Sign up"),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          // Admin toggle switch at the top-right
          Align(
            alignment: Alignment.topRight,
            child: Padding(
              padding: const EdgeInsets.only(top: 16.0, right: 16.0),
              child: Row(
                mainAxisSize: MainAxisSize.min, // Make row only as wide as its children
                children: [
                  const Text("Admin Login"),
                  Switch(
                    value: _isAdminLogin,
                    onChanged: (bool value) {
                      setState(() {
                        _isAdminLogin = value;
                        if (_isAdminLogin) {
                          // Clear fields if toggling to admin, as the user might be different.
                          _emailController.clear();
                          _passwordController.clear();
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                                content: Text(
                                    "Admin login feature coming soon!")),
                          );
                        }
                      });
                    },
                    activeColor: appPrimaryColor,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextFormField({
    required TextEditingController controller,
    required String labelText,
    TextInputType keyboardType = TextInputType.text,
    bool obscureText = false,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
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
  }
}