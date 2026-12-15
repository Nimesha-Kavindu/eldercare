/// Represents an upcoming hospital or doctor clinic appointment.
class ClinicModel {
  final String id;
  final String seniorId;
  final String hospitalOrDoctor;
  final DateTime appointmentDate;
  final String notes;

  const ClinicModel({
    required this.id,
    required this.seniorId,
    required this.hospitalOrDoctor,
    required this.appointmentDate,
    this.notes = '',
  });

  factory ClinicModel.fromJson(Map<String, dynamic> json) {
    return ClinicModel(
      id: json['id']?.toString() ?? '',
      seniorId: json['senior_id']?.toString() ?? '',
      hospitalOrDoctor: json['hospital_or_doctor']?.toString() ?? '',
      appointmentDate:
          DateTime.tryParse(json['appointment_date']?.toString() ?? '') ??
              DateTime.now().add(const Duration(days: 7)),
      notes: json['notes']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'senior_id': seniorId,
      'hospital_or_doctor': hospitalOrDoctor,
      'appointment_date': appointmentDate.toIso8601String(),
      'notes': notes,
    };
  }
}
