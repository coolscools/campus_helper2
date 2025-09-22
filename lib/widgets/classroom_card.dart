import 'package:flutter/material.dart';
import '../models/classroom.dart';

class ClassroomCard extends StatelessWidget {
  final Classroom classroom;
  final VoidCallback onTap;

  const ClassroomCard({
    super.key,
    required this.classroom,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor:
              classroom.status == 'available' ? Colors.green : Colors.red,
          child: const Icon(
            Icons.meeting_room,
            color: Colors.white,
          ),
        ),
        title: Text(
          '${classroom.roomNumber} (${classroom.building})',
          style: const TextStyle(fontWeight: FontWeight.bold),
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
          classroom.status == 'available' ? Icons.check_circle : Icons.cancel,
          color: classroom.status == 'available' ? Colors.green : Colors.red,
        ),
        onTap: onTap,
      ),
    );
  }
}
