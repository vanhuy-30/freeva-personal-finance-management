/// MOB-P6-010: crash reports leave the phone only while the person has
/// switched "Cải thiện app" on (Cá nhân → Quyền riêng tư). Off by default.
/// Settings keeps this in step with the stored preference.
class DiagnosticsGate {
  bool allowed = false;
}

final diagnosticsGate = DiagnosticsGate();
