import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:project/Reusable/color.dart'; // Make sure appPrimaryColor is defined here
import 'package:project/UI/Admin/Adminbuttomnavigationbar/adminbuttomnavigationbar.dart'; // AdminDashboardScreen
import 'package:project/UI/Signup%20and%20login/signup.dart'; // SignupPage
import 'package:project/UI/buttomnavigationbar/buttomnavigation.dart'; // DashboardScreen

class LoginPage extends StatefulWidget {
  const LoginPage({Key? key}) : super(key: key);

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _isAdminLogin = false;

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

      // Debug prints
      print('Login Type: ${_isAdminLogin ? 'Admin' : 'User'}');
      print('Email: $email');
      print('Password: $password');
      print('API Endpoint: ${_isAdminLogin ? "https://springbootbackend-uehr.onrender.com/api/admin/login" : "https://springbootbackend-uehr.onrender.com/api/users/login"}');

      // Use a ScaffoldMessengerState instance to ensure the SnackBar can be dismissed if needed
      final messenger = ScaffoldMessenger.of(context);
      messenger.showSnackBar(
        const SnackBar(content: Text("Logging in...")),
      );

      final Map<String, dynamic> loginData = {
        "email": email,
        "password": password,
      };

      try {
        final dio = Dio();

        final String apiEndpoint = _isAdminLogin
            ? "https://springbootbackend-uehr.onrender.com/api/admin/login"
            : "https://springbootbackend-uehr.onrender.com/api/users/login";

        print('Making request to: $apiEndpoint');
        print('Request data: $loginData');

        final response = await dio.post(
          apiEndpoint,
          data: loginData,
          options: Options(headers: {
            "Content-Type": "application/json",
          }),
        );

        print('Response status: ${response.statusCode}');
        print('Response data: ${response.data}');

        if (response.statusCode == 200) {
          final Map<String, dynamic> responseData = response.data;

          // Dismiss the loading SnackBar
          messenger.hideCurrentSnackBar();
          messenger.showSnackBar(
            SnackBar(content: Text('${_isAdminLogin ? 'Admin' : 'User'} login successful!')),
          );

          if (_isAdminLogin) {
            // Assuming the Admin Dashboard is named AdminDashboardScreen
            // and does not require data passed directly in the constructor.
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => const AdminDashboardScreen(),
              ),
            );
          } else {
            final Map<String, dynamic> userDetails = responseData['user'] ?? responseData; // Handling case where 'user' key might be absent
            print('User data received: $userDetails');
            // Assuming the User Dashboard is named DashboardScreen and requires user data
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => DashboardScreen(
                  user: userDetails,
                ),
              ),
            );
          }
        }
      } on DioException catch (e) {
        print('DioError: ${e.message}');
        print('DioError Response: ${e.response?.data}');
        print('DioError Status: ${e.response?.statusCode}');

        String errorMessage = "Login failed. Please try again.";
        if (e.response != null) {
          if (e.response!.statusCode == 404) {
            errorMessage = _isAdminLogin
                ? "Admin not found with this email."
                : "User not found with this email.";
          } else if (e.response!.statusCode == 401) {
            errorMessage = "Incorrect email or password.";
          } else {
            // Attempt to extract specific message from response body
            String? apiMessage = e.response!.data is Map ? e.response!.data['message'] : null;
            errorMessage = apiMessage ?? "API Error: ${e.response!.statusCode}";
          }
        } else {
          errorMessage = "Network Error: ${e.message}";
        }

        // Dismiss the loading SnackBar and show the error SnackBar
        messenger.hideCurrentSnackBar();
        messenger.showSnackBar(
          SnackBar(content: Text('❌ $errorMessage')),
        );
      } catch (e) {
        print('Unexpected error: $e');

        // Dismiss the loading SnackBar and show the error SnackBar
        messenger.hideCurrentSnackBar();
        messenger.showSnackBar(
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
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Login Card
            Card(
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
                      // MODIFIED Admin Toggle Section
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            "User Login",
                            style: TextStyle(
                              color: !_isAdminLogin ? appPrimaryColor : Colors.grey.shade600,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                          Switch(
                            value: _isAdminLogin,
                            onChanged: (bool value) {
                              setState(() {
                                _isAdminLogin = value;
                                _emailController.clear();
                                _passwordController.clear();
                              });
                            },
                            activeColor: appPrimaryColor,
                            inactiveTrackColor: Colors.grey.shade300, // Added for visibility
                            inactiveThumbColor: Colors.grey, // Added for visibility
                          ),
                          Text(
                            "Admin Login",
                            style: TextStyle(
                              color: _isAdminLogin ? appPrimaryColor : Colors.grey.shade600,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                      // END OF MODIFIED Admin Toggle Section

                      const SizedBox(height: 20),

                      Text(
                        _isAdminLogin ? 'ADMIN LOGIN' : 'LOGIN',
                        style: const TextStyle(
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
                        onPressed: _login,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: appPrimaryColor,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: Text(
                          _isAdminLogin ? 'Admin Login' : 'Login',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      if (!_isAdminLogin) ...[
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
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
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