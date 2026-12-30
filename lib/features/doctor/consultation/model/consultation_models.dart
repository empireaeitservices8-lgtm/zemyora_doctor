class SaveConsultationNotesRequestModel {
  final String notes;

  const SaveConsultationNotesRequestModel({
    required this.notes,
  });

  Map<String, dynamic> toJson() => {
        'notes': notes,
      };
}

class SaveConsultationNotesResponseModel {
  final String message;
  final String notes;

  const SaveConsultationNotesResponseModel({
    required this.message,
    required this.notes,
  });

  factory SaveConsultationNotesResponseModel.fromJson(
    Map<dynamic, dynamic> json,
  ) {
    return SaveConsultationNotesResponseModel(
      message: json['message']?.toString() ?? '',
      notes: json['notes']?.toString() ?? '',
    );
  }
}

class PrescriptionOptionsModel {
  final List<String> frequencies;
  final List<String> timings;
  final List<String> anupanas;
  final List<String> routes;

  const PrescriptionOptionsModel({
    this.frequencies = const [],
    this.timings = const [],
    this.anupanas = const [],
    this.routes = const [],
  });

  factory PrescriptionOptionsModel.fromJson(Map<dynamic, dynamic> json) {
    List<String> parseList(dynamic value) {
      if (value is List) {
        return value.map((e) => e.toString()).toList();
      }
      return <String>[];
    }

    return PrescriptionOptionsModel(
      frequencies: parseList(json['frequencies']),
      timings: parseList(json['timings']),
      anupanas: parseList(json['anupanas']),
      routes: parseList(json['routes']),
    );
  }
}

class PrescriptionMedicineItemModel {
  final String name;
  final String dose;
  final String frequency;
  final String timing;
  final String duration;
  final String anupana;
  final String route;

  const PrescriptionMedicineItemModel({
    required this.name,
    required this.dose,
    required this.frequency,
    required this.timing,
    required this.duration,
    required this.anupana,
    required this.route,
  });

  Map<String, dynamic> toJson() => {
        'name': name,
        'dose': dose,
        'frequency': frequency,
        'timing': timing,
        'duration': duration,
        'anupana': anupana,
        'route': route,
      };

  factory PrescriptionMedicineItemModel.fromJson(Map<dynamic, dynamic> json) {
    return PrescriptionMedicineItemModel(
      name: json['name']?.toString() ?? '',
      dose: json['dose']?.toString() ?? '',
      frequency: json['frequency']?.toString() ?? '',
      timing: json['timing']?.toString() ?? '',
      duration: json['duration']?.toString() ?? '',
      anupana: json['anupana']?.toString() ?? '',
      route: json['route']?.toString() ?? '',
    );
  }
}

class CreatePrescriptionRequestModel {
  final int? appointmentId;
  final String diagnosis;
  final List<PrescriptionMedicineItemModel> medicines;
  final String instructions;

  const CreatePrescriptionRequestModel({
    this.appointmentId,
    required this.diagnosis,
    required this.medicines,
    required this.instructions,
  });

  Map<String, dynamic> toJson() => {
        if (appointmentId != null) 'appointment_id': appointmentId,
        'diagnosis': diagnosis,
        'medicines': medicines.map((e) => e.toJson()).toList(),
        'instructions': instructions,
      };
}

class CreatePrescriptionResponseModel {
  final String message;
  final int? id;
  final int? patientId;
  final int? appointmentId;
  final String diagnosis;
  final List<PrescriptionMedicineItemModel> medicines;
  final String instructions;
  final String createdAt;

  const CreatePrescriptionResponseModel({
    required this.message,
    this.id,
    this.patientId,
    this.appointmentId,
    required this.diagnosis,
    this.medicines = const [],
    required this.instructions,
    required this.createdAt,
  });

  factory CreatePrescriptionResponseModel.fromJson(Map<dynamic, dynamic> json) {
    int? parseInt(dynamic v) =>
        v is int ? v : int.tryParse(v?.toString() ?? '');

    final rawMedicines = json['medicines'];
    final parsedMedicines = rawMedicines is List
        ? rawMedicines
            .whereType<Map>()
            .map(PrescriptionMedicineItemModel.fromJson)
            .toList()
        : <PrescriptionMedicineItemModel>[];

    return CreatePrescriptionResponseModel(
      message: json['message']?.toString() ?? '',
      id: parseInt(json['id']),
      patientId: parseInt(json['patient_id']),
      appointmentId: parseInt(json['appointment_id']),
      diagnosis: json['diagnosis']?.toString() ?? '',
      medicines: parsedMedicines,
      instructions: json['instructions']?.toString() ?? '',
      createdAt: json['created_at']?.toString() ?? '',
    );
  }
}

class EndConsultationResponseModel {
  final String message;
  final int? appointmentId;
  final int? sessionId;
  final String status;
  final String startedAt;
  final String endedAt;
  final String duration;

  const EndConsultationResponseModel({
    required this.message,
    this.appointmentId,
    this.sessionId,
    this.status = '',
    this.startedAt = '',
    this.endedAt = '',
    this.duration = '',
  });

  factory EndConsultationResponseModel.fromJson(Map<dynamic, dynamic> json) {
    int? parseInt(dynamic v) =>
        v is int ? v : int.tryParse(v?.toString() ?? '');

    return EndConsultationResponseModel(
      message: json['message']?.toString() ?? '',
      appointmentId: parseInt(json['appointment_id']),
      sessionId: parseInt(json['session_id']),
      status: json['status']?.toString() ?? '',
      startedAt: json['started_at']?.toString() ?? '',
      endedAt: json['ended_at']?.toString() ?? '',
      duration: json['duration']?.toString() ?? '',
    );
  }
}
