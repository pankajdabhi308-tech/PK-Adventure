# Repository secret-material audit

The CI secret-material audit scans Git-tracked files for:
- Private-key PEM headers.
- Common GitHub, AWS, OpenAI and OpenRouter credential signatures.
- Keystore and private credential container extensions (`.jks`, `.keystore`, `.p12`, `.pfx`, `.key`).

It intentionally permits documentation that names required GitHub secret variables; it does not read GitHub Actions secret values or prove whether a remote secret is correct. It is a lightweight regression guard, not a full secret-scanning service. If a real credential is ever committed, revoke/rotate it immediately and remove it from repository history using an approved incident process.

The audit runs in Godot validation, Android debug APK and signed-release workflows. Signing keys remain in GitHub Actions secrets and must never be committed.
