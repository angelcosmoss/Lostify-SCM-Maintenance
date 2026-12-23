import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'services/user_service.dart';
import 'report_screen.dart';
import 'search_screen.dart';
import 'notification_screen.dart';
import 'chat_screen.dart';
import 'profile_screen.dart';
import 'staff_report_tabs_screen.dart';
import 'report_home_tab.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  String _userRole = 'student';
  bool _isLoadingRole = true;

  @override
  void initState() {
    super.initState();
    _loadUserRole();
  }

  Future<void> _loadUserRole() async {
    final role = await UserService.getUserRole();
    setState(() {
      _userRole = role;
      _isLoadingRole = false;
    });
  }

  List<Widget> get _screens => [
        // HOME TAB
        _userRole == 'staff'
                ? const ReportHomeTab()
                : const HomeTab(),

        const SearchScreen(),

        // REPORT TAB
        _userRole == 'staff'
            ? const StaffReportTabsScreen()
            : const ReportScreen(),

        const NotificationScreen(),
        const ProfileScreen(),
      ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoadingRole) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }
    return Scaffold(
      body: SafeArea(child: _screens[_selectedIndex]),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Colors.blue,
        unselectedItemColor: Colors.grey,
        // SIMULATED CR-03: Display all bottom navigation labels.
        showSelectedLabels: true,
        showUnselectedLabels: true,
        items: _userRole == 'staff'
            ? const [
                BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
                BottomNavigationBarItem(
                    icon: Icon(Icons.search), label: 'Search'),
                BottomNavigationBarItem(
                    icon: Icon(Icons.inventory_2), label: 'Manage'),
                BottomNavigationBarItem(
                    icon: Icon(Icons.notifications_none), label: 'Notify'),
                BottomNavigationBarItem(
                    icon: Icon(Icons.person_outline), label: 'Profile'),
              ]
            : const [
                BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
                BottomNavigationBarItem(
                    icon: Icon(Icons.search), label: 'Search'),
                BottomNavigationBarItem(
                    icon: Icon(Icons.add_box_outlined), label: 'Report'),
                BottomNavigationBarItem(
                    icon: Icon(Icons.notifications_none), label: 'Notify'),
                BottomNavigationBarItem(
                    icon: Icon(Icons.person_outline), label: 'Profile'),
              ],
      ),
    );
  }
}

class HomeTab extends StatefulWidget {
  const HomeTab({super.key});

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  final supabase = Supabase.instance.client;

  String? _fullName;
  String? _matricNumber;
  String? _userRole;

  bool _isLoadingUser = true;
  bool _isLoadingReports = true;

  List<Map<String, dynamic>> _reports = [];
  List<Map<String, dynamic>> _allFoundItems = [];

  @override
  void initState() {
    super.initState();
    _fetchUser();
    _loadUserRole();
    _fetchReports();
    _fetchMatch();
  }

  // USER
  Future<void> _fetchUser() async {
    try {
      final user = supabase.auth.currentUser;
      if (user == null) throw Exception("Not authenticated");

      final res = await supabase
          .from('profiles')
          .select('full_name, matric_number')
          .eq('id', user.id)
          .single();

      setState(() {
        _fullName = res['full_name'];
        _matricNumber = res['matric_number'];
        _isLoadingUser = false;
      });
    } catch (e) {
      debugPrint('FETCH USER ERROR: $e');
      setState(() {
        _fullName = 'User';
        _isLoadingUser = false;
      });
    }
  }

  // USER ROLE
  Future<void> _loadUserRole() async {
    final role = await UserService.getUserRole();
    setState(() {
      _userRole = role;
    });
  }

  // REPORTS
  Future<void> _fetchReports() async {
    try {
      final res = await supabase
          .from('reports')
          .select()
          .eq('status', 'active')
          .order('created_at', ascending: false);

      setState(() {
        _reports = List<Map<String, dynamic>>.from(res);
        _isLoadingReports = false;
      });
    } catch (_) {
      setState(() => _isLoadingReports = false);
    }
  }

  // MATCH
  Future<void> _fetchMatch() async {
    try {
      final userId = supabase.auth.currentUser?.id;
      if (userId == null) {
        setState(() => _isLoadingReports = false);
        return;
      }

      final myReportsRes = await supabase
          .from('reports')
          .select()
          .eq('user_id', userId)
          .order('created_at', ascending: false);

      final allFoundRes = await supabase
          .from('reports')
          .select()
          .eq('report_type', 'found')
          .eq('status', 'active');

      setState(() {
        _reports = List<Map<String, dynamic>>.from(myReportsRes);
        _allFoundItems = List<Map<String, dynamic>>.from(allFoundRes);
        _isLoadingReports = false;
      });
    } catch (e) {
      debugPrint('Error fetching reports: $e');
      setState(() => _isLoadingReports = false);
    }
  }


  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildTopBar(context),
          const SizedBox(height: 10),
          _buildHeader(),
          const SizedBox(height: 20),
          Text(
              _userRole == 'staff'
                  ? "Lostify Report Activity"
                  : "Your Activity History",
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          _buildReportList(),
        ],
      ),
    );
  }

  Widget _buildTopBar(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const SizedBox(width: 40),
        Text(
          "L O S T I F Y",
          style: GoogleFonts.deliciousHandrawn(
              fontSize: 20, fontWeight: FontWeight.bold),
        ),
        IconButton(
          icon: const Icon(Icons.smart_toy_outlined, color: Colors.blue),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ChatScreen()),
            );
          },
        ),
      ],
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        CircleAvatar(
          radius: 30,
          backgroundImage: !_isLoadingUser && _matricNumber != null
              ? _userRole == 'staff'
                  ? const NetworkImage(
                      'https://upload.wikimedia.org/wikipedia/en/thumb/6/67/UNIMAS.svg/500px-UNIMAS.svg.png')
                  : NetworkImage(
                      'https://studentphotos.unimas.my/$_matricNumber.jpg')
              : null,
          child: _isLoadingUser || _matricNumber == null
              ? const Icon(Icons.person, color: Colors.grey)
              : null,
        ),
        const SizedBox(width: 15),
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: Colors.grey.shade200),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _isLoadingUser
                      ? "Welcome…"
                      : _userRole == 'staff'
                          ? "Staff Dashboard"
                          : "Welcome, $_fullName",
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  _reports.isEmpty
                      ? "No reports submitted yet."
                      : "${_reports.length} total reports.",
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(
                    _userRole == 'staff'
                        ? "Manage reported items efficiently."
                        : "Track your lost & found history.",
                    style: const TextStyle(fontSize: 12, color: Colors.grey)),
              ],
            ),
          ),
        )
      ],
    );
  }

  Widget _buildReportList() {
    if (_isLoadingReports) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_reports.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(20),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Icon(
                Icons.history_toggle_off,
                size: 40,
                color: Colors.grey.shade300,
              ),
              const SizedBox(height: 10),
              const Text(
                "No activity yet",
                style: TextStyle(color: Colors.grey),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _reports.length,
      itemBuilder: (context, index) {
        final userReport = _reports[index];
        return _buildReportCard(userReport);
      },
    );
  }

  Widget _buildReportCard(Map<String, dynamic> report) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: Colors.grey.shade200,
            borderRadius: BorderRadius.circular(8),
          ),
          child: report['image_url'] != null
              ? ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(report['image_url'], fit: BoxFit.cover),
                )
              : const Icon(Icons.image, color: Colors.grey),
        ),
        title: Text(report['title'],
            style: const TextStyle(fontWeight: FontWeight.w500)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(report['description'] ?? '',
                maxLines: 1, overflow: TextOverflow.ellipsis),
            const SizedBox(height: 4),
            _buildStatusBadge(report),
          ],
        ),
      ),
    );
  }

  // STATUS BADGE
  Widget _buildStatusBadge(Map<String, dynamic> report) {
    String type = report['report_type'];
    String status = report['status'];
    
    String text = "";
    Color color = Colors.grey;
    IconData icon = Icons.info;

    // FOUND ITEM LOGIC
    if (type == 'found') {
      if (status == 'active') {
        text = "Waiting for owner";
        color = Colors.orange;
        icon = Icons.hourglass_empty;
      } else if (status == 'claimed') {
        text = "Claimed by Owner";
        color = Colors.green;
        icon = Icons.check_circle;
      }
    } 
    // LOST ITEM LOGIC
    else {
      if (status == 'claimed') {
        text = "Found & Returned";
        color = Colors.green;
        icon = Icons.check_circle;
      } else {
        bool matchFound = _checkForMatch(report['title'], report['brand']);
        
        if (matchFound) {
          text = "Potential Match Found!";
          color = Colors.blue;
          icon = Icons.notifications_active;
        } else {
          text = "Not found yet";
          color = Colors.redAccent;
          icon = Icons.search;
        }
      }
    }

    return Row(
      children: [
        Icon(icon, size: 14, color: color),
        const SizedBox(width: 4),
        Text(
          text,
          style: TextStyle(
            color: color,
            fontWeight: FontWeight.bold,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  bool _checkForMatch(String? lostTitle, String? lostBrand) {
    if (lostTitle == null) return false;
    
    final query = lostTitle.toLowerCase();
    
    for (var foundItem in _allFoundItems) {
      final foundTitle = (foundItem['title'] ?? '').toString().toLowerCase();

      if (foundTitle.contains(query)) return true;
      if (query.length > 3 && foundTitle.contains(query.substring(0, 4))) return true;
    }
    return false;
  }
}
