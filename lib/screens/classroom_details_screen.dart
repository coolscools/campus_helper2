import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/classroom.dart';
import '../helpers/database_helper.dart';
import 'booking_confirmation_screen.dart';

class ClassroomDetailsScreen extends StatelessWidget {
  final Classroom classroom;
  final Map<String, dynamic> user;
  final DatabaseHelper _db = DatabaseHelper();

  ClassroomDetailsScreen({
    super.key,
    required this.classroom,
    required this.user,
  });

  Future<void> _bookClassroom(BuildContext context) async {
    try {
      final now = DateTime.now();
      final endTime = now.add(const Duration(hours: 1));

      // Create booking
      final booking = {
        'user_id': user['id'],
        'classroom_id': classroom.id,
        'start_time': now.toIso8601String(),
        'end_time': endTime.toIso8601String(),
        'purpose': 'Study session',
      };

      await _db.insertBooking(booking);

      // Update classroom status to occupied
      await _db.updateClassroomStatus(classroom.id, 'occupied');

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => BookingConfirmationScreen(
            roomNumber: classroom.roomNumber,
            building: classroom.building,
          ),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Booking failed: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('${classroom.roomNumber} Details'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.meeting_room,
                          size: 32,
                          color: Colors.blue,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            classroom.roomNumber,
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 4),
                          decoration: BoxDecoration(
                            color: classroom.status == 'available'
                                ? Colors.green
                                : Colors.red,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Text(
                            classroom.status.toUpperCase(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Room Information',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.blue[800],
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildInfoRow(
                        Icons.location_on, 'Building', classroom.building),
                    _buildInfoRow(Icons.people, 'Capacity',
                        '${classroom.capacity} students'),
                    _buildInfoRow(
                      Icons.featured_play_list,
                      'Amenities',
                      classroom.amenities ?? 'Basic facilities',
                    ),
                    _buildInfoRow(
                      Icons.access_time,
                      'Current Time',
                      DateFormat('MMM dd, yyyy - hh:mm a')
                          .format(DateTime.now()),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            if (classroom.status == 'available') ...[
              Card(
                color: Colors.green[50],
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.check_circle,
                        color: Colors.green,
                        size: 48,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'This classroom is available for booking!',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.green[800],
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: () => _bookClassroom(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Book This Classroom',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ] else ...[
              Card(
                color: Colors.red,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.cancel,
                        color: Colors.red,
                        size: 48,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'This classroom is currently occupied',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.red[800],
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Colors.grey[600]),
          const SizedBox(width: 12),
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w500,
                color: Colors.grey[700],
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              value,
              style: const TextStyle(
                fontWeight: FontWeight.w400,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
