class Booking {
  final int id;
  final int userId;
  final int classroomId;
  final String startTime;
  final String endTime;
  final String? purpose;
  final String status;

  Booking({
    required this.id,
    required this.userId,
    required this.classroomId,
    required this.startTime,
    required this.endTime,
    this.purpose,
    required this.status,
  });

  factory Booking.fromMap(Map<String, dynamic> map) {
    return Booking(
      id: map['id'],
      userId: map['user_id'],
      classroomId: map['classroom_id'],
      startTime: map['start_time'],
      endTime: map['end_time'],
      purpose: map['purpose'],
      status: map['status'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'classroom_id': classroomId,
      'start_time': startTime,
      'end_time': endTime,
      'purpose': purpose,
      'status': status,
    };
  }
}
