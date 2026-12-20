enum VerificationState {
  waitingForScan,
  scanningPatientCard,
  patientIdentified,
  scanningMedicationCard,
  medicationIdentified,
  checkingMedicationOrder,
  verified,
  mismatch,
  invalidOrder,
  expiredOrder,
  deviceError,
}
