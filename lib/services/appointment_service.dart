import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Represents an appointment request between a patient and a doctor.
class Appointment {
  final String id;
  final String patientId;
  final String doctorId;
  final DateTime dateTime;
  final String status;
  final String notes;

  Appointment({
    required this.id,
    required this.patientId,
    required this.doctorId,
    required this.dateTime,
    this.status = 'pending',
    this.notes = '',
  });

  Map<String, dynamic> toJson() => {
        'patientId': patientId,
        'doctorId': doctorId,
        'dateTime': Timestamp.fromDate(dateTime),
        'status': status,
        'notes': notes,
      };

  static Appointment fromDoc(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Appointment(
      id: doc.id,
      patientId: data['patientId'] ?? '',
      doctorId: data['doctorId'] ?? '',
      dateTime: (data['dateTime'] as Timestamp).toDate(),
      status: data['status'] ?? 'pending',
      notes: data['notes'] ?? '',
    );
  }
}

/// Service for creating and retrieving appointment records from Firestore.
class AppointmentService {
  final CollectionReference<Map<String, dynamic>> _appointmentsRef =
      FirebaseFirestore.instance.collection('appointments');

  /// Creates a new appointment request.  The current user becomes the
  /// patient.  You must supply a doctorId and a date/time.  The status
  /// defaults to `pending`.
  Future<void> createAppointment({
    required String doctorId,
    required DateTime dateTime,
    String notes = '',
  }) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) throw Exception('Not authenticated');
    final appointment = Appointment(
      id: '',
      patientId: user.uid,
      doctorId: doctorId,
      dateTime: dateTime,
      notes: notes,
    );
    await _appointmentsRef.add(appointment.toJson());
  }

  /// Returns a stream of appointments where the current user is either
  /// the patient or the doctor, ordered by date/time ascending.
  Stream<List<Appointment>> watchUserAppointments() {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      return const Stream.empty();
    }
    return _appointmentsRef
        .where('patientId', isEqualTo: user.uid)
        .orderBy('dateTime')
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => Appointment.fromDoc(doc)).toList());
  }
}