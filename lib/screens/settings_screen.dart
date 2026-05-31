import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:convert';
import 'dart:typed_data';
import 'package:image_picker/image_picker.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _mobileController = TextEditingController();
  final TextEditingController _oldPassController = TextEditingController();
  final TextEditingController _newPassController = TextEditingController();
  
  String _gender = "Male";
  String _email = "";
  String _profileBase64 = "";
  bool _isLoading = true;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _loadAdminData();
  }

  Future<void> _loadAdminData() async {
    User? user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      _email = user.email ?? "";
      
      DocumentSnapshot doc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
      if (doc.exists) {
        var data = doc.data() as Map<String, dynamic>;
        _firstNameController.text = data['firstName'] ?? "";
        _lastNameController.text = data['lastName'] ?? "";
        _addressController.text = data['address'] ?? "";
        if (data['gender'] != null) _gender = data['gender'];
        _mobileController.text = data['mobile'] ?? "";
        _profileBase64 = data['profileBase64'] ?? "";
      }
    }
    setState(() {
      _isLoading = false;
    });
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery, imageQuality: 70);
    
    if (pickedFile != null) {
      try {
        final Uint8List bytes = await pickedFile.readAsBytes();
        String base64String = base64Encode(bytes);
        
        setState(() {
          _profileBase64 = base64String;
        });
        
        User? user = FirebaseAuth.instance.currentUser;
        if (user != null) {
          await FirebaseFirestore.instance.collection('users').doc(user.uid).update({
            'profileBase64': base64String,
          });
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Profile picture updated'), backgroundColor: Colors.green));
          }
        }
      } catch (err) {
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error uploading image: $err'), backgroundColor: Colors.red));
      }
    }
  }

  Future<void> _saveSettings() async {
    setState(() => _isSaving = true);
    try {
      User? user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        await FirebaseFirestore.instance.collection('users').doc(user.uid).update({
          'firstName': _firstNameController.text.trim(),
          'lastName': _lastNameController.text.trim(),
          'address': _addressController.text.trim(),
          'gender': _gender,
          'mobile': _mobileController.text.trim(),
        });
        
        // Handle Password Change if requested
        if (_oldPassController.text.isNotEmpty && _newPassController.text.isNotEmpty) {
          AuthCredential credential = EmailAuthProvider.credential(
            email: user.email!,
            password: _oldPassController.text.trim(),
          );
          
          await user.reauthenticateWithCredential(credential);
          await user.updatePassword(_newPassController.text.trim());
          
          _oldPassController.clear();
          _newPassController.clear();
          
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Settings & Password updated successfully'), backgroundColor: Colors.green));
          }
        } else if (_oldPassController.text.isNotEmpty || _newPassController.text.isNotEmpty) {
          throw Exception("Both old and new passwords are required to change password.");
        } else {
           if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Settings updated successfully'), backgroundColor: Colors.green));
          }
        }
      }
    } on FirebaseAuthException catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Auth Error: ${e.message}'), backgroundColor: Colors.red));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red));
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return const Center(child: CircularProgressIndicator());

    return Container(
      padding: const EdgeInsets.all(40.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Account Settings",
            style: TextStyle(
              fontSize: 34,
              fontWeight: FontWeight.w800,
              color: Color(0xFF2B3674),
            ),
          ),
          const SizedBox(height: 40),
          
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Profile Picture Area
                Container(
                  width: 300,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20)],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircleAvatar(
                        radius: 80,
                        backgroundColor: Colors.grey[200],
                        backgroundImage: _profileBase64.isNotEmpty ? MemoryImage(base64Decode(_profileBase64)) : null,
                        child: _profileBase64.isEmpty ? const Icon(Icons.person, size: 80, color: Colors.grey) : null,
                      ),
                      const SizedBox(height: 24),
                      Text(
                        "${_firstNameController.text} ${_lastNameController.text}".trim().isEmpty ? "Admin Profile" : "${_firstNameController.text} ${_lastNameController.text}", 
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.blue[900]),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(_email, style: const TextStyle(color: Colors.grey)),
                      const SizedBox(height: 24),
                      ElevatedButton.icon(
                        onPressed: _pickImage,
                        icon: const Icon(Icons.camera_alt),
                        label: const Text("Change Picture"),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue[50],
                          foregroundColor: Colors.blue[700],
                          elevation: 0,
                        ),
                      )
                    ],
                  ),
                ),
                
                const SizedBox(width: 32),
                
                // Form Area
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(40),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20)],
                    ),
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text("General Information", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF2B3674))),
                          const SizedBox(height: 24),
                          
                          Row(
                            children: [
                              Expanded(child: _buildTextField("First Name", "Enter first name", controller: _firstNameController)),
                              const SizedBox(width: 24),
                              Expanded(child: _buildTextField("Last Name", "Enter last name", controller: _lastNameController)),
                            ],
                          ),
                          const SizedBox(height: 24),
                          
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text("Gender", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blue[900], fontSize: 14)),
                                    const SizedBox(height: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 16),
                                      decoration: BoxDecoration(
                                        border: Border.all(color: Colors.grey[300]!),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: DropdownButtonHideUnderline(
                                        child: DropdownButton<String>(
                                          isExpanded: true,
                                          value: _gender,
                                          items: ["Male", "Female", "Other"].map((String value) {
                                            return DropdownMenuItem<String>(value: value, child: Text(value));
                                          }).toList(),
                                          onChanged: (newValue) {
                                            setState(() {
                                              if (newValue != null) _gender = newValue;
                                            });
                                          },
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 24),
                              Expanded(child: _buildTextField("Mobile Number", "Enter your mobile number", controller: _mobileController)),
                            ],
                          ),
                          const SizedBox(height: 24),
                          
                          _buildTextField("Email Address", _email, readOnly: true),
                          const SizedBox(height: 24),
                          
                          _buildTextField("Address", "Enter your full address", controller: _addressController),
                          
                          const SizedBox(height: 48),
                          const Divider(),
                          const SizedBox(height: 48),
                          
                          const Text("Security", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF2B3674))),
                          const SizedBox(height: 24),
                          
                          Row(
                            children: [
                              Expanded(child: _buildTextField("Current Password", "Enter old password", controller: _oldPassController, isPassword: true)),
                              const SizedBox(width: 24),
                              Expanded(child: _buildTextField("New Password", "Enter new password", controller: _newPassController, isPassword: true)),
                            ],
                          ),
                          
                          const SizedBox(height: 48),
                          
                          SizedBox(
                            width: 200,
                            height: 50,
                            child: ElevatedButton(
                              onPressed: _isSaving ? null : _saveSettings,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.blue[700],
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                              child: _isSaving ? const CircularProgressIndicator(color: Colors.white) : const Text("Save Changes", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                            ),
                          )
                        ],
                      ),
                    ),
                  ),
                )
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildTextField(String label, String hint, {TextEditingController? controller, bool readOnly = false, bool isPassword = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blue[900], fontSize: 14)),
        const SizedBox(height: 8),
        TextField(
          controller: readOnly ? TextEditingController(text: hint) : controller,
          readOnly: readOnly,
          obscureText: isPassword,
          decoration: InputDecoration(
            hintText: readOnly ? null : hint,
            hintStyle: TextStyle(color: Colors.grey[400]),
            filled: true,
            fillColor: readOnly ? Colors.grey[100] : Colors.white,
            contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey[300]!)),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey[300]!)),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.blue[700]!, width: 2)),
          ),
        ),
      ],
    );
  }
}
