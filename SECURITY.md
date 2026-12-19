# ClassTrack security controls

1. **Insecure storage:** Authentication tokens are managed by Firebase Auth; preferences use SharedPreferences only. Add `flutter_secure_storage` for any future sensitive token or private key data and never store API secrets in app assets.
2. **Exposed API keys:** P6 uses on-device ML Kit-compatible barcode scanning, so no external AI API key is stored in the app or backend.
3. **Insecure network traffic:** Firebase SDK traffic is HTTPS/TLS. No AI API is contacted, and deployment should remain HTTPS-only.
4. **Client-only validation:** Firestore rules and the callable backend re-check authentication, roles, enrollment, session expiry, location, and duplicate records. Attendance answers are scored in the backend.
5. **Mock/fake GPS:** The app requests device GPS and should enforce a `real` location provider in production builds. Treat repeated identical positions, impossible speeds, and emulator/mock-location flags as suspicious. The backend should retain distance and locationVerified for audit; add server-side consistency checks before final rollout.
6. **Firestore least privilege:** Rules allow signed-in users to read only appropriate records, restrict class/session writes to the owning teacher, and restrict user mutations to the owner.
7. **Maps/API key restriction:** Restrict the Android Maps/API key in Google Cloud by package name and SHA-1 fingerprint, and restrict it to required APIs only.
8. **Permissions:** Android requests location only for the attendance feature and should not request storage or contacts permissions.
