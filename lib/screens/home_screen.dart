import 'package:flutter/material.dart';
import '../helpers/database_helper.dart';
import '../models/classroom.dart';
import 'classroom_details_screen.dart';
import 'search_screen.dart';
import 'my_bookings_screen.dart';
import 'profile_screen.dart';
import 'settings_screen.dart';
import 'login_screen.dart';

class HomeScreen extends StatefulWidget {
  final Map<String, dynamic> user;

  HomeScreen({required this.user});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final DatabaseHelper _db = DatabaseHelper();
  int _selectedIndex = 0;
  List<Classroom> classrooms = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadClassrooms();
  }

  Future<void> _loadClassrooms() async {
    try {
      final List<Map<String, dynamic>> classroomData = await _db.getAllClassrooms();
      setState(() {
        classrooms = classroomData.map((data) => Classroom.fromMap(data)).toList();
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error loading classrooms: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  void _handleLogout() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => LoginScreen()),
          (route) => false,
    );
  }

  Widget _buildClassroomsList() {
    if (_isLoading) {
      return Center(child: CircularProgressIndicator());
    }

    if (classrooms.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.class_, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text(
              'No classrooms available',
              style: TextStyle(fontSize: 18, color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadClassrooms,
      child: ListView.builder(
        itemCount: classrooms.length,
        itemBuilder: (context, index) {
          final classroom = classrooms[index];
          return Card(
            margin: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: classroom.status == 'available'
                    ? Colors.green
                    : Colors.red,
                child: Icon(
                  Icons.meeting_room,
                  color: Colors.white,
                ),
              ),
              title: Text(
                '${classroom.roomNumber} (${classroom.building})',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Capacity: ${classroom.capacity}'),
                  Text('Status: ${classroom.status}'),
                  if (classroom.amenities != null)
                    Text('Amenities: ${classroom.amenities}'),
                ],
              ),
              trailing: Icon(
                classroom.status == 'available'
                    ? Icons.check_circle
                    : Icons.cancel,
                color: classroom.status == 'available'
                    ? Colors.green
                    : Colors.red,
              ),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ClassroomDetailsScreen(
                      classroom: classroom,
                      user: widget.user,
                    ),
                  ),
                ).then((_) => _loadClassrooms()); // Refresh after returning
              },
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> _screens = [
      _buildClassroomsList(),
      SearchScreen(user: widget.user),
      MyBookingsScreen(user: widget.user),
      ProfileScreen(user: widget.user),
      SettingsScreen(onLogout: _handleLogout),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text('Campus Helper'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        automaticallyImplyLeading: false,
      ),
      body: _screens[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        selectedItemColor: Colors.blue,
        unselectedItemColor: Colors.grey,
        items: [
          BottomNavigationBarItem(
            icon: Icon(Icons.class_),
            label: 'Classrooms',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.search),
            label: 'Search',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.book_online),
            label: 'My Bookings',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Profile',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}
