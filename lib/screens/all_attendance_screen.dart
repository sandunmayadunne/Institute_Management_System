import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class AllAttendanceScreen extends StatefulWidget {
  const AllAttendanceScreen({super.key});

  @override
  State<AllAttendanceScreen> createState() => _AllAttendanceScreenState();
}

class _AllAttendanceScreenState extends State<AllAttendanceScreen> {
  DateTime _selectedDate = DateTime.now();
  String _searchQuery = "";
  String _selectedRole = "All"; // All, Student, Teacher, Staff

  Map<String, Map<String, dynamic>> _userCache = {};
  bool _isLoadingUsers = true;
  late Stream<QuerySnapshot> _attendanceStream;

  @override
  void initState() {
    super.initState();
    _fetchUsers();
    _updateStream();
  }

  void _updateStream() {
    String formattedDate = DateFormat('yyyy-MM-dd').format(_selectedDate);
    _attendanceStream = FirebaseFirestore.instance
        .collection('attendance')
        .where('date', isEqualTo: formattedDate)
        .snapshots();
  }

  Future<void> _fetchUsers() async {
    try {
      var snapshot = await FirebaseFirestore.instance.collection('users').get();
      Map<String, Map<String, dynamic>> cache = {};
      for (var doc in snapshot.docs) {
        cache[doc.id] = doc.data();
      }
      if (mounted) {
        setState(() {
          _userCache = cache;
          _isLoadingUsers = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoadingUsers = false;
        });
      }
    }
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
        _updateStream();
      });
    }
  }

  Widget _buildSummaryCard(String title, int count, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: color.withOpacity(0.2), shape: BoxShape.circle),
              child: Icon(icon, color: color, size: 28),
            ),
            const SizedBox(width: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyle(color: Colors.grey[700], fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(count.toString(), style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: color)),
              ],
            )
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    String formattedDate = DateFormat('yyyy-MM-dd').format(_selectedDate);

    return Container(
      padding: const EdgeInsets.all(32.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "All Attendance",
                style: TextStyle(
                  fontSize: 34,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF2B3674),
                ),
              ),
              ElevatedButton.icon(
                onPressed: () => _selectDate(context),
                icon: const Icon(Icons.calendar_month),
                label: Text(DateFormat('MMMM dd, yyyy').format(_selectedDate)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: Colors.blue[700],
                  elevation: 2,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                    side: BorderSide(color: Colors.blue[100]!),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 32),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: _attendanceStream,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting || _isLoadingUsers) {
                  return const Center(child: CircularProgressIndicator());
                }
                
                var attendanceDocs = snapshot.hasData ? snapshot.data!.docs : [];

                // Calculate Totals
                int totalStudents = 0;
                int totalTeachers = 0;
                int totalStaff = 0;

                for (var doc in attendanceDocs) {
                  var data = doc.data() as Map<String, dynamic>;
                  String uid = data['userId'];
                  var userData = _userCache[uid];
                  if (userData != null) {
                    String role = (userData['role'] ?? '').toString().toLowerCase();
                    if (role == 'student') totalStudents++;
                    else if (role == 'teacher') totalTeachers++;
                    else if (role == 'staff') totalStaff++;
                  }
                }

                // Filter Docs
                var filteredDocs = attendanceDocs.where((doc) {
                  var data = doc.data() as Map<String, dynamic>;
                  String uid = data['userId'];
                  var userData = _userCache[uid];
                  if (userData == null) return false;

                  String role = (userData['role'] ?? '').toString().toLowerCase();
                  String name = (userData['name'] ?? "${userData['firstName'] ?? ''} ${userData['lastName'] ?? ''}").toString().toLowerCase();
                  String email = (userData['email'] ?? '').toString().toLowerCase();

                  if (_searchQuery.isNotEmpty && !name.contains(_searchQuery.toLowerCase()) && !email.contains(_searchQuery.toLowerCase())) {
                    return false;
                  }

                  if (_selectedRole != "All" && role != _selectedRole.toLowerCase()) {
                    return false;
                  }

                  return true;
                }).toList();

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Summary Cards
                    Row(
                      children: [
                        _buildSummaryCard("Students Present", totalStudents, Icons.school, Colors.blue),
                        const SizedBox(width: 16),
                        _buildSummaryCard("Teachers Present", totalTeachers, Icons.menu_book, Colors.orange),
                        const SizedBox(width: 16),
                        _buildSummaryCard("Staff Present", totalStaff, Icons.work, Colors.green),
                      ],
                    ),
                    const SizedBox(height: 24),
                    
                    // Filters
                    Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: TextField(
                            onChanged: (val) => setState(() => _searchQuery = val),
                            decoration: InputDecoration(
                              hintText: "Search by Name or Email",
                              prefixIcon: const Icon(Icons.search),
                              filled: true,
                              fillColor: Colors.white,
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          flex: 1,
                          child: DropdownButtonFormField<String>(
                            value: _selectedRole,
                            decoration: InputDecoration(
                              filled: true,
                              fillColor: Colors.white,
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                            ),
                            items: ["All", "Student", "Teacher", "Staff"].map((val) => DropdownMenuItem(value: val, child: Text(val))).toList(),
                            onChanged: (val) {
                              if (val != null) setState(() => _selectedRole = val);
                            },
                          ),
                        ),
                        const SizedBox(width: 16),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                          decoration: BoxDecoration(color: Colors.blue[50], borderRadius: BorderRadius.circular(12)),
                          child: Text("Showing ${filteredDocs.length} Results", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blue[900])),
                        )
                      ],
                    ),
                    const SizedBox(height: 24),
                    
                    // List
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, 5))],
                        ),
                        child: filteredDocs.isEmpty 
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.search_off, size: 80, color: Colors.grey[300]),
                                const SizedBox(height: 16),
                                Text("No records found", style: TextStyle(fontSize: 18, color: Colors.grey[500])),
                              ],
                            ),
                          )
                        : ListView.separated(
                          padding: const EdgeInsets.all(16),
                          itemCount: filteredDocs.length,
                          separatorBuilder: (context, index) => const Divider(height: 1),
                          itemBuilder: (context, index) {
                            var data = filteredDocs[index].data() as Map<String, dynamic>;
                            String uid = data['userId'];
                            var uData = _userCache[uid]!;
                            
                            String name = uData['name'] ?? "${uData['firstName'] ?? ''} ${uData['lastName'] ?? ''}".trim();
                            String email = uData['email'] ?? '';
                            String role = (uData['role'] ?? '').toString().toUpperCase();

                            return ListTile(
                              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                              leading: CircleAvatar(
                                backgroundColor: Colors.green.withOpacity(0.1),
                                child: const Icon(Icons.check, color: Colors.green),
                              ),
                              title: Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
                              subtitle: Text(email, style: const TextStyle(color: Colors.grey)),
                              trailing: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  color: Colors.grey[100],
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  role,
                                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey[700]),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
