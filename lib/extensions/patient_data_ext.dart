import 'package:exercice2/models/patient_data_model.dart';

extension PatientDataExt on PatientData {
  String get createdToLocalShort =>
      createdAt.toLocal().toString().substring(0, 16);
}