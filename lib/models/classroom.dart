class Classroom {
  final int id;
  final String roomNumber;
  final String building;
  final int capacity;
  final String? amenities;
  final String status;

  Classroom({
    required this.id,
    required this.roomNumber,
    required this.building,
    required this.capacity,
    this.amenities,
    required this.status,
  });

  factory Classroom.fromMap(Map<String, dynamic> map) {
    return Classroom(
      id: map['id'],
      roomNumber: map['room_number'],
      building: map['building'],
      capacity: map['capacity'],
      amenities: map['amenities'],
      status: map['status'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'room_number': roomNumber,
      'building': building,
      'capacity': capacity,
      'amenities': amenities,
      'status': status,
    };
  }
}
