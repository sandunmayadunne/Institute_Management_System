import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'student_management_screen.dart';
import 'teacher_management_screen.dart';
import 'staff_management_screen.dart';
import 'qr_generator_screen.dart';
import 'settings_screen.dart';
import 'support_screen.dart';
import 'all_attendance_screen.dart';
import 'package:table_calendar/table_calendar.dart';
import 'dart:convert';
import 'package:percent_indicator/percent_indicator.dart';
import 'package:intl/intl.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  int _selectedIndex = 0;
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  String _adminName = "Admin User";
  String _adminProfilePic = "";

  @override
  void initState() {
    super.initState();
    _fetchAdminDetails();
  }

  Future<void> _fetchAdminDetails() async {
    User? user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      DocumentSnapshot doc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
      if (doc.exists) {
        var data = doc.data() as Map<String, dynamic>;
        setState(() {
          String fName = data['firstName'] ?? '';
          String lName = data['lastName'] ?? '';
          _adminName = "$fName $lName".trim();
          if (_adminName.isEmpty) _adminName = "Admin User";
          _adminProfilePic = data['profileBase64'] ?? '';
        });
      }
    }
  }

  final List<Widget> _pages = [
    const _DashboardOverview(),
    const StudentManagementScreen(),
    const TeacherManagementScreen(),
    const StaffManagementScreen(),
    const AllAttendanceScreen(),
    const QrGeneratorScreen(),
    const SettingsScreen(),
    const SupportScreen(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FE), // Main background color
      body: Container(
        color: Colors.white, // Sidebar and background wrapper
        child: Row(
          children: [
            SizedBox(
              width: 250,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 40),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 32),
                      child: Row(
                        children: [
                          const Text(
                            "EDU",
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w900,
                              color: Color(0xFF1E293B),
                            ),
                          ),
                          Text(
                            "SYSTEM",
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w900,
                              color: Colors.blue[700],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 40),
                    _buildNavItem(0, "Dashboard", Icons.dashboard_rounded),
                    _buildNavItem(1, "Students", Icons.school_rounded),
                    _buildNavItem(2, "Teachers", Icons.menu_book_rounded),
                    _buildNavItem(3, "Staffs", Icons.work_rounded),
                    _buildNavItem(4, "All Attendance", Icons.fact_check),
                    _buildNavItem(5, "Attendance QR", Icons.qr_code_2_rounded),
                    
                    const Spacer(),
                    
                    _buildBottomNavItem(6, "Settings", Icons.settings_outlined),
                    _buildBottomNavItem(7, "Support", Icons.help_outline),
                    
                    Padding(
                      padding: const EdgeInsets.only(left: 32, right: 32, bottom: 40, top: 16),
                      child: InkWell(
                        onTap: () async {
                          await FirebaseAuth.instance.signOut();
                          if (context.mounted) Navigator.pushReplacementNamed(context, '/admin');
                        },
                        child: Row(
                          children: [
                            Icon(Icons.logout, color: Colors.grey[600], size: 22),
                            const SizedBox(width: 16),
                            Text(
                              "Log Out",
                              style: TextStyle(
                                color: Colors.grey[700],
                                fontWeight: FontWeight.w600,
                                fontSize: 16,
                              ),
                            )
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              
              // 2. Center Content Area (Light grey background)
              Expanded(
                child: Column(
                  children: [
                    // Top App Bar Area
                    Container(
                      height: 80,
                      color: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 40),
                      child: Row(
                        children: [
                          const Text(
                            "Administrator Console",
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1E293B)),
                          ),
                          const Spacer(),
                          // Search Box (optional, keeping it minimal as per image)
                          Container(
                            width: 250,
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF4F7FE),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const TextField(
                              decoration: InputDecoration(
                                icon: Icon(Icons.search, color: Colors.grey),
                                border: InputBorder.none,
                                hintText: "Search",
                                hintStyle: TextStyle(color: Colors.grey),
                              ),
                            ),
                          ),
                          const SizedBox(width: 24),
                          const Icon(Icons.notifications_outlined, color: Colors.grey, size: 28),
                          const SizedBox(width: 24),
                          Container(width: 1, height: 40, color: Colors.grey[300]),
                          const SizedBox(width: 24),
                          // Admin Profile Badge
                          Row(
                            children: [
                              CircleAvatar(
                                radius: 20,
                                backgroundColor: Colors.blue[100],
                                backgroundImage: _adminProfilePic.isNotEmpty ? MemoryImage(base64Decode(_adminProfilePic)) : null,
                                child: _adminProfilePic.isEmpty ? const Icon(Icons.person, color: Colors.blue) : null,
                              ),
                              const SizedBox(width: 12),
                              Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(_adminName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                                  Row(
                                    children: [
                                      Container(width: 6, height: 6, decoration: const BoxDecoration(color: Colors.green, shape: BoxShape.circle)),
                                      const SizedBox(width: 4),
                                      const Text("Super Admin", style: TextStyle(color: Colors.green, fontSize: 11, fontWeight: FontWeight.bold)),
                                    ],
                                  )
                                ],
                              )
                            ],
                          )
                        ],
                      ),
                    ),
                    Expanded(
                      child: Row(
                        children: [
                          Expanded(
                            child: Container(
                              color: const Color(0xFFF4F7FE),
                              child: _pages[_selectedIndex],
                            ),
                          ),
                          if (_selectedIndex == 0)
                            Container(
                              width: 320,
                              color: Colors.white,
                              child: _buildRightPanel(),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
  }

  Widget _buildNavItem(int index, String title, IconData icon) {
    bool isSelected = _selectedIndex == index;
    return InkWell(
      onTap: () => _onItemTapped(index),
      child: Container(
        margin: const EdgeInsets.only(right: 24, bottom: 8),
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 32),
        decoration: BoxDecoration(
          color: isSelected ? Colors.blue[50] : Colors.transparent,
          borderRadius: const BorderRadius.only(
            topRight: Radius.circular(30),
            bottomRight: Radius.circular(30),
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: isSelected ? Colors.blue[700] : Colors.grey[500],
              size: 22,
            ),
            const SizedBox(width: 16),
            Text(
              title,
              style: TextStyle(
                color: isSelected ? Colors.blue[700] : Colors.grey[600],
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                fontSize: 15,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomNavItem(int index, String title, IconData icon) {
    bool isSelected = _selectedIndex == index;
    return InkWell(
      onTap: () => _onItemTapped(index),
      child: Padding(
        padding: const EdgeInsets.only(left: 32, bottom: 24),
        child: Row(
          children: [
            Icon(icon, color: isSelected ? Colors.blue[700] : Colors.grey[500], size: 22),
            const SizedBox(width: 16),
            Text(
              title,
              style: TextStyle(
                color: isSelected ? Colors.blue[700] : Colors.grey[600],
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                fontSize: 15,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRightPanel() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20)],
            ),
            child: TableCalendar(
              firstDay: DateTime.utc(2020, 10, 16),
              lastDay: DateTime.utc(2030, 3, 14),
              focusedDay: _focusedDay,
              selectedDayPredicate: (day) {
                return isSameDay(_selectedDay, day);
              },
              onDaySelected: (selectedDay, focusedDay) {
                setState(() {
                  _selectedDay = selectedDay;
                  _focusedDay = focusedDay;
                });
              },
              headerStyle: const HeaderStyle(
                formatButtonVisible: false,
                titleCentered: true,
              ),
              calendarStyle: CalendarStyle(
                selectedDecoration: BoxDecoration(
                  color: Colors.blue[700],
                  shape: BoxShape.circle,
                ),
                todayDecoration: BoxDecoration(
                  color: Colors.blue[200],
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20)],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("Upcoming Events", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 24),
                const Center(
                  child: Text(
                    "No upcoming events",
                    style: TextStyle(color: Colors.grey, fontStyle: FontStyle.italic),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DashboardOverview extends StatefulWidget {
  const _DashboardOverview();

  @override
  State<_DashboardOverview> createState() => _DashboardOverviewState();
}

class _DashboardOverviewState extends State<_DashboardOverview> {
  late Stream<QuerySnapshot> _usersStream;
  late Stream<QuerySnapshot> _attendanceStream;

  @override
  void initState() {
    super.initState();
    _usersStream = FirebaseFirestore.instance.collection('users').snapshots();
    _attendanceStream = FirebaseFirestore.instance
        .collection('attendance')
        .where('date', isEqualTo: DateFormat('yyyy-MM-dd').format(DateTime.now()))
        .snapshots();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(40.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Welcome,",
                    style: TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                  Text(
                    "Dashboard Overview",
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF1E293B),
                    ),
                  ),
                ],
              ),
              Container(
                width: 250,
                height: 45,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: TextField(
                  decoration: InputDecoration(
                    hintText: "Search",
                    hintStyle: TextStyle(color: Colors.grey[400], fontSize: 14),
                    border: InputBorder.none,
                    prefixIcon: Icon(Icons.search, color: Colors.grey[400], size: 20),
                    contentPadding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 40),

          StreamBuilder<QuerySnapshot>(
            stream: _usersStream,
            builder: (context, userSnapshot) {
              int totalStudents = 0, totalTeachers = 0, totalStaff = 0, activeUsers = 0;

              if (userSnapshot.hasData) {
                for (var doc in userSnapshot.data!.docs) {
                  final data = doc.data() as Map<String, dynamic>;
                  if (data['isActive'] == true) {
                    activeUsers++;
                    if (data['role'] == 'student') totalStudents++;
                    if (data['role'] == 'teacher') totalTeachers++;
                    if (data['role'] == 'staff') totalStaff++;
                  }
                }
              }

              return StreamBuilder<QuerySnapshot>(
                stream: _attendanceStream,
                builder: (context, attSnapshot) {
                  int presentStudents = 0, presentTeachers = 0, presentStaff = 0;
                  if (attSnapshot.hasData) {
                    for (var doc in attSnapshot.data!.docs) {
                      final data = doc.data() as Map<String, dynamic>;
                      if (data['role'] == 'student') presentStudents++;
                      if (data['role'] == 'teacher') presentTeachers++;
                      if (data['role'] == 'staff') presentStaff++;
                    }
                  }

                  double studentPercent = totalStudents == 0 ? 0 : presentStudents / totalStudents;
                  double teacherPercent = totalTeachers == 0 ? 0 : presentTeachers / totalTeachers;
                  double staffPercent = totalStaff == 0 ? 0 : presentStaff / totalStaff;

                  return Column(
                    children: [
                      Row(
                        children: [
                          Expanded(child: _buildStatCard(title: "Students", count: totalStudents.toString(), color: const Color(0xFFFFC658), textColor: const Color(0xFF1E293B))),
                          const SizedBox(width: 20),
                          Expanded(child: _buildStatCard(title: "Teachers", count: totalTeachers.toString(), color: const Color(0xFFFFC658), textColor: const Color(0xFF1E293B))),
                          const SizedBox(width: 20),
                          Expanded(child: _buildStatCard(title: "Staffs", count: totalStaff.toString(), color: const Color(0xFFFFC658), textColor: const Color(0xFF1E293B))),
                          const SizedBox(width: 20),
                          Expanded(child: _buildStatCard(title: "Active Users", count: activeUsers.toString(), color: const Color(0xFF0066FF), textColor: Colors.white)),
                        ],
                      ),
                      const SizedBox(height: 24),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: _buildAttendanceChartCard("Students", studentPercent, presentStudents, totalStudents, Colors.blue)),
                          const SizedBox(width: 20),
                          Expanded(child: _buildAttendanceChartCard("Teachers", teacherPercent, presentTeachers, totalTeachers, Colors.green)),
                          const SizedBox(width: 20),
                          Expanded(child: _buildAttendanceChartCard("Staff", staffPercent, presentStaff, totalStaff, Colors.orange)),
                        ],
                      ),
                    ],
                  );
                },
              );
            },
          )
        ],
      ),
    );
  }

  Widget _buildAttendanceChartCard(String title, double percent, int present, int total, Color color) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 20)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Color(0xFF1E293B))),
              Icon(Icons.more_horiz, color: Colors.grey[400]),
            ],
          ),
          const SizedBox(height: 32),
          Center(
            child: CircularPercentIndicator(
              radius: 70.0,
              lineWidth: 18.0,
              animation: true,
              percent: percent,
              center: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "${(percent * 100).toStringAsFixed(0)}%",
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 28.0, color: Color(0xFF1E293B)),
                  ),
                ],
              ),
              circularStrokeCap: CircularStrokeCap.round,
              progressColor: color,
              backgroundColor: color.withOpacity(0.15),
            ),
          ),
          const SizedBox(height: 32),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text("Present", style: TextStyle(color: Colors.grey, fontSize: 13)),
                    const SizedBox(height: 4),
                    Text(present.toString(), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const Text("Total", style: TextStyle(color: Colors.grey, fontSize: 13)),
                    const SizedBox(height: 4),
                    Text(total.toString(), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                  ],
                ),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildStatCard({required String title, required String count, required Color color, required Color textColor}) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                count,
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: textColor,
                ),
              ),
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: textColor.withOpacity(0.3)),
                ),
                child: Icon(
                  Icons.arrow_outward,
                  color: textColor,
                  size: 16,
                ),
              )
            ],
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: textColor.withOpacity(0.9),
            ),
          ),
        ],
      ),
    );
  }
}
