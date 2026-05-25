import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart'; // Added for fetching the user role document
import 'main.dart'; // To navigate directly to the correct dashboard views

class ResponsiveLoginScreen extends StatefulWidget {
  const ResponsiveLoginScreen({super.key});

  @override
  State<ResponsiveLoginScreen> createState() => _ResponsiveLoginScreenState();
}

class _ResponsiveLoginScreenState extends State<ResponsiveLoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final FirebaseAuth _auth = FirebaseAuth.instance; // Auth Instance
  
  bool _isPasswordVisible = false;
  bool _isLoading = false; 

  void _handleLogin() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true; 
      });

      try {
        // 1. Authenticate live against Firebase Cloud Authentication Registry
        UserCredential userCredential = await _auth.signInWithEmailAndPassword(
          email: _emailController.text.trim(),
          password: _passwordController.text.trim(),
        );

        User? user = userCredential.user;

        if (user != null && mounted) {
          // 2. Query Firestore collection using the unique User ID (UID)
          DocumentSnapshot userDoc = await FirebaseFirestore.instance
              .collection('users')
              .doc(user.uid)
              .get();

          if (userDoc.exists && mounted) {
            String role = userDoc.get('role') ?? '';

            // 3. Dynamic role-based routing based on cloud profile rules
            if (role == 'police') {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => const PoliceRequestList()),
              );
            } else if (role == 'ambulance') {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => const DriverDashboard()),
              );
            } else {
              // Handle case where document exists but contains an unexpected role string
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text("Access Denied. Unrecognized system clearance role."),
                  backgroundColor: Colors.orangeAccent,
                  behavior: SnackBarBehavior.floating,
                ),
              );
            }
          } else {
            // Handle case where authentication succeeded but user wasn't provisioned in Firestore
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text("Security Profile Missing. Access registry mismatch."),
                  backgroundColor: Colors.redAccent,
                  behavior: SnackBarBehavior.floating,
                ),
              );
            }
          }
        }
      } on FirebaseAuthException catch (e) {
        // Catch specific server errors and show them in a custom SnackBar
        String errorMessage = "Authentication failed. Server unreachable.";
        
        if (e.code == 'user-not-found') {
          errorMessage = "No authorized grid account found for this email.";
        } else if (e.code == 'wrong-password') {
          errorMessage = "Incorrect security password. Access denied.";
        } else if (e.code == 'invalid-email') {
          errorMessage = "The email address configuration is malformed.";
        } else if (e.code == 'user-disabled') {
          errorMessage = "This operational terminal account has been suspended.";
        }

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(errorMessage),
              backgroundColor: Colors.redAccent,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      } catch (e) {
        // Catch any other unexpected data errors
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text("Error fetching security profile: ${e.toString()}"),
              backgroundColor: Colors.redAccent,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      } finally {
        if (mounted) {
          setState(() {
            _isLoading = false; // Turn off loading spinner
          });
        }
      }
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final isWeb = screenSize.width > 800;

    return Scaffold(
      backgroundColor: const Color(0xFF0B192E),
      body: Center(
        child: SingleChildScrollView(
          child: Container(
            margin: const EdgeInsets.all(24),
            constraints: BoxConstraints(
              maxWidth: isWeb ? 1000 : 450,
            ),
            decoration: BoxDecoration(
              color: const Color(0xFF162A49),
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.3),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
              border: Border.all(color: Colors.blueAccent.withOpacity(0.2), width: 1),
            ),
            child: Row(
              children: [
                if (isWeb)
                  Expanded(
                    child: Container(
                      height: 550,
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [Color(0xFF1E3A5F), Color(0xFF0D47A1)],
                        ),
                        borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(23),
                          bottomLeft: Radius.circular(23),
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.gpp_good_rounded, size: 90, color: Colors.blue.shade300),
                          const SizedBox(height: 20),
                          const Text(
                            "COMMAND CENTER",
                            style: TextStyle(
                              fontSize: 24, 
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.5,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 32),
                            child: Text(
                              "Secure emergency dispatch tracking and authority grid synchronization gateway.",
                              textAlign: TextAlign.center,
                              style: TextStyle(color: Colors.blue.shade100, height: 1.4),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(40.0),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (!isWeb) ...[
                            const Center(
                              child: Icon(Icons.gpp_good_rounded, size: 60, color: Colors.redAccent),
                            ),
                            const SizedBox(height: 16),
                          ],
                          const Text(
                            "Welcome Back",
                            style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            "Sign in to access control grids",
                            style: TextStyle(color: Colors.grey.shade400, fontSize: 14),
                          ),
                          const SizedBox(height: 32),
                          
                          TextFormField(
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress,
                            style: const TextStyle(color: Colors.white),
                            decoration: InputDecoration(
                              labelText: "Authorized Email",
                              labelStyle: TextStyle(color: Colors.grey.shade400),
                              prefixIcon: Icon(Icons.email_outlined, color: Colors.grey.shade400),
                              enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.grey.shade700)),
                              focusedBorder: const OutlineInputBorder(borderSide: BorderSide(color: Colors.blueAccent)),
                              errorBorder: const OutlineInputBorder(borderSide: BorderSide(color: Colors.redAccent)),
                              focusedErrorBorder: const OutlineInputBorder(borderSide: BorderSide(color: Colors.redAccent, width: 2)),
                            ),
                            validator: (value) {
                              if (value == null || value.isEmpty || !value.contains('@')) {
                                return "Enter a valid authorized email address";
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 20),

                          TextFormField(
                            controller: _passwordController,
                            obscureText: !_isPasswordVisible,
                            style: const TextStyle(color: Colors.white),
                            decoration: InputDecoration(
                              labelText: "Security Password",
                              labelStyle: TextStyle(color: Colors.grey.shade400),
                              prefixIcon: Icon(Icons.lock_outline, color: Colors.grey.shade400),
                              enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.grey.shade700)),
                              focusedBorder: const OutlineInputBorder(borderSide: BorderSide(color: Colors.blueAccent)),
                              errorBorder: const OutlineInputBorder(borderSide: BorderSide(color: Colors.redAccent)),
                              focusedErrorBorder: const OutlineInputBorder(borderSide: BorderSide(color: Colors.redAccent, width: 2)),
                              suffixIcon: IconButton(
                                icon: Icon(_isPasswordVisible ? Icons.visibility : Icons.visibility_off, color: Colors.grey.shade400),
                                onPressed: () => setState(() => _isPasswordVisible = !_isPasswordVisible),
                              ),
                            ),
                            validator: (value) {
                              if (value == null || value.length < 6) {
                                return "Password must be at least 6 characters long";
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 32),

                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blueAccent,
                              minimumSize: const Size(double.infinity, 55),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            onPressed: _isLoading ? null : _handleLogin,
                            child: _isLoading
                                ? const SizedBox(
                                    height: 20,
                                    width: 20,
                                    child: CircularProgressIndicator(
                                      color: Colors.white,
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Text(
                                    "AUTHENTICATE SYSTEM",
                                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                                  ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}