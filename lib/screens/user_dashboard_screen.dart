import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'dart:convert';

class UserDashboardScreen extends StatefulWidget {
  const UserDashboardScreen({super.key});

  @override
  State<UserDashboardScreen> createState() => _UserDashboardScreenState();
}

class _UserDashboardScreenState extends State<UserDashboardScreen> {
  String _userName = "User";
  String _userRole = "Student";
  String _profilePic = "";

  late Stream<QuerySnapshot>? _attendanceStream;

  @override
  void initState() {
    super.initState();
    _fetchUserDetails();
    
    User? user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      _attendanceStream = FirebaseFirestore.instance
          .collection('attendance')
          .where('userId', isEqualTo: user.uid)
          .snapshots();
    } else {
      _attendanceStream = null;
    }
  }

  Future<void> _fetchUserDetails() async {
    User? user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      DocumentSnapshot doc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
      if (doc.exists) {
        var data = doc.data() as Map<String, dynamic>;
        setState(() {
          String fName = data['firstName'] ?? '';
          String lName = data['lastName'] ?? '';
          _userName = "$fName $lName".trim();
          if (_userName.isEmpty) _userName = data['name'] ?? "User";
          
          String role = data['role'] ?? 'Student';
          _userRole = role.isNotEmpty ? '${role[0].toUpperCase()}${role.substring(1)}' : 'Student';
          
          _profilePic = data['profileBase64'] ?? '';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    User? currentUser = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FE),
      body: Column(
        children: [
          // Custom Top App Bar Area
          Container(
            padding: const EdgeInsets.only(top: 60, left: 24, right: 24, bottom: 32),
            decoration: const BoxDecoration(
              color: Color(0xFF2B3674),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(30),
                bottomRight: Radius.circular(30),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    InkWell(
                      onTap: () {
                        Navigator.pushNamed(context, '/profile');
                      },
                      child: CircleAvatar(
                        radius: 28,
                        backgroundColor: Colors.white24,
                        backgroundImage: _profilePic.isNotEmpty ? MemoryImage(base64Decode(_profilePic)) : null,
                        child: _profilePic.isEmpty ? const Icon(Icons.person, color: Colors.white, size: 28) : null,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Welcome,",
                          style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 14),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _userName,
                          style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                        ),
                      ],
                    )
                  ],
                ),
                IconButton(
                  icon: const Icon(Icons.logout, color: Colors.white),
                  onPressed: () async {
                    await FirebaseAuth.instance.signOut();
                    if (mounted) Navigator.pushReplacementNamed(context, '/userLogin');
                  },
                ),
              ],
            ),
          ),
          
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                // Quick Actions (Row with Mark Attendance & Profile)
                Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: () {
                          Navigator.pushNamed(context, '/qrScanner');
                        },
                        child: Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFF4318FF), Color(0xFF39B8FF)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [BoxShadow(color: const Color(0xFF4318FF).withOpacity(0.3), blurRadius: 12, offset: const Offset(0, 6))],
                          ),
                          child: const Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(Icons.qr_code_scanner, color: Colors.white, size: 36),
                              SizedBox(height: 16),
                              Text("Scan QR", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                              SizedBox(height: 4),
                              Text("Mark Attendance", style: TextStyle(color: Colors.white70, fontSize: 12)),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: InkWell(
                        onTap: () {
                          Navigator.pushNamed(context, '/profile');
                        },
                        child: Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, 4))],
                          ),
                          child: const Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(Icons.person_outline, color: Color(0xFF2B3674), size: 36),
                              SizedBox(height: 16),
                              Text("My Profile", style: TextStyle(color: Color(0xFF2B3674), fontSize: 18, fontWeight: FontWeight.bold)),
                              SizedBox(height: 4),
                              Text("View Details", style: TextStyle(color: Colors.grey, fontSize: 12)),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                
                const SizedBox(height: 32),
                const Text("Recent Attendance", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF2B3674))),
                const SizedBox(height: 16),

                // Attendance List
                currentUser == null 
                  ? const Center(child: CircularProgressIndicator()) 
                  : _attendanceStream == null 
                      ? const Text("User not found")
                      : StreamBuilder<QuerySnapshot>(
                          stream: _attendanceStream,
                      builder: (context, snapshot) {
                        if (snapshot.connectionState == ConnectionState.waiting) {
                          return const Center(child: CircularProgressIndicator());
                        }
                        if (snapshot.hasError) {
                          return Center(child: Text("Error loading attendance: ${snapshot.error}", style: const TextStyle(color: Colors.red)));
                        }
                        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                          return Container(
                            padding: const EdgeInsets.all(32),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Center(
                              child: Column(
                                children: [
                                  Icon(Icons.history_toggle_off, size: 48, color: Colors.grey[300]),
                                  const SizedBox(height: 16),
                                  Text("No attendance records found.", style: TextStyle(color: Colors.grey[500])),
                                ],
                              ),
                            ),
                          );
                        }

                        // Sort the documents in Dart to avoid Firestore composite index requirement
                        var docs = snapshot.data!.docs.toList();
                        docs.sort((a, b) {
                          var dataA = a.data() as Map<String, dynamic>;
                          var dataB = b.data() as Map<String, dynamic>;
                          Timestamp? tA = dataA['timestamp'] as Timestamp?;
                          Timestamp? tB = dataB['timestamp'] as Timestamp?;
                          if (tA == null || tB == null) return 0;
                          return tB.compareTo(tA); // Descending
                        });
                        
                        // Limit to recent 10
                        if (docs.length > 10) docs = docs.sublist(0, 10);

                        return ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: docs.length,
                          itemBuilder: (context, index) {
                            var data = docs[index].data() as Map<String, dynamic>;
                            Timestamp? t = data['timestamp'] as Timestamp?;
                            DateTime scannedTime = t != null ? t.toDate() : DateTime.now();
                            String formattedDate = DateFormat('MMM dd, yyyy').format(scannedTime);
                            String formattedTime = DateFormat('hh:mm a').format(scannedTime);

                            return Container(
                              margin: const EdgeInsets.only(bottom: 12),
                              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2))],
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color: Colors.green.withOpacity(0.1),
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(Icons.check_circle, color: Colors.green),
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        const Text("Present", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF2B3674))),
                                        const SizedBox(height: 4),
                                        Text(formattedDate, style: const TextStyle(color: Colors.grey, fontSize: 13)),
                                      ],
                                    ),
                                  ),
                                  Text(
                                    formattedTime,
                                    style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF4318FF)),
                                  )
                                ],
                              ),
                            );
                          },
                        );
                      },
                    ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
