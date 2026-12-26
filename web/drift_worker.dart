// Drift web worker (compiled to drift_worker.js with `dart compile js`).
// Required by drift_flutter's DriftWebOptions on web. See
// app_database.dart — the wasm SQLite worker backing the web preview.
import 'package:drift/wasm.dart';

void main() {
  WasmDatabase.workerMainForOpen();
}
