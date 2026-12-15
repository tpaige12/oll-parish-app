# OLL Southwick - Android App Bundle Verification

## 1. Release record

- Date: December 15, 2026
- Milestone: 9H; branch: milestone-9; pre-build commit: 6168270
- Repository: tpaige12/oll-parish-app
- Application ID: org.ollsouthwick.parishapp
- Version: 0.9.0+1
- Artifact: build/app/outputs/bundle/release/app-release.aab
- Size: 65,335,096 bytes (62.31 MiB)
- Build: `flutter build appbundle --release` (23.5 seconds, successful)
- Generated artifacts are not committed to Git.

## 2. Toolchain

Windows 11; Flutter 3.50.3; Dart 3.14.3; OpenJDK 25.0.2; AGP 9.3.1; Gradle 9.5.0; Kotlin 2.4.20; Android build tools 37.0.0; NDK 28.2.13676358; standalone Bundletool 1.18.3. Versions are based on Milestone 9 environment checks. The Gradle-cached Bundletool library was not directly executable; the standalone distribution resolved this.

## 3. Signing verification

`jarsigner -verify -verbose -certs` and concise `jarsigner -verify` reported successful verification, with warnings and exit code 0. `keytool -printcert -jarfile` independently confirmed the permanent upload certificate.

- Alias: oll-parish-upload
- CN: Our Lady of the Lake; OU: Parish Administration; O: Our Lady of the Lake Parish; L: Southwick; ST: Massachusetts; C: US
- RSA 2048-bit; X.509 v3; certificate signature SHA384withRSA
- Valid December 15, 2026 through May 2, 2054
- SHA-1: `72:0C:78:87:13:03:8E:E4:78:FF:CE:72:71:03:6C:FC:ED:E0:FE:7A`
- SHA-256: `89:BB:BF:D5:AD:81:6A:67:70:8D:66:16:10:95:FA:96:5D:1F:53:04:D5:75:C3:F7:F5:B8:63:0E:2C:CE:15:D8`

Both fingerprints match Milestone 9E. Google Play App Signing enrollment remains pending.

## 4. Manifest and security

Bundletool `dump manifest --module=base` confirmed application ID and version above, label OLL Southwick, minimum SDK 24, target and compile SDK 36, allowBackup=false, debuggable absent, extractNativeLibs=false.

Permissions: INTERNET, ACCESS_NETWORK_STATE, and signature-protected org.ollsouthwick.parishapp.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION. No sensitive runtime permissions identified. MainActivity is the exported launcher; sharing provider is nonexported with temporary URI grants; sharing receiver, WebViewActivity and AndroidX startup provider are nonexported; profile installer receiver is exported but protected by DUMP. Manifest inspection alone does not establish complete security.

## 5. Native library alignment

Bundletool `dump config` confirmed uncompressed native libraries, PAGE_ALIGNMENT_16K and store archiving enabled. Fifteen native libraries were inventoried, five per ABI (arm64-v8a, armeabi-v7a, x86_64).

| Library | ARM64 ELF LOAD alignment | x86-64 ELF LOAD alignment |
|---|---|---|
| libapp.so | 64 KB | 64 KB |
| libdartjni.so | 16 KB | 16 KB |
| libflutter.so | 64 KB | 64 KB |
| libpdfium.so | 16 KB | 16 KB |
| libpdfrx_pdfium_gate.so | 16 KB | 16 KB |

NDK llvm-objdump -p inspection: 10 libraries, 32 LOAD segments, zero alignment failures. ARMv7 libraries inventoried but not included in the 64-bit ELF assessment.

## 6. APK alignment and runtime

- Original signed release APK: `zipalign -c -P 16 4`, exit 0.
- Bundletool `build-apks --mode=universal`: successful; universal.apk 74,273,733 bytes (70.83 MiB), debug-signed for local verification only.
- Universal APK: `zipalign -c -P 16 4`, exit 0; not installed or distributed.
- OnePlus 12 CPH2583, Android 17/API 37, ARM64: `adb shell getconf PAGE_SIZE` returned 4096.
- All performed static 16 KB checks passed. Actual 16 KB runtime testing and Play-generated APK verification remain pending.

## 7. Structural validation

Bundletool `validate` returned exit 0. Base module, compiled code, Flutter assets, parish logo, icons, splash resources, fonts, shaders, all 15 native libraries, PDF sharing resources and AndroidX/Kotlin metadata were confirmed. No structural validation errors reported.

## 8. Artifact integrity

PowerShell Get-FileHash -Algorithm SHA256 returned:

    52D3CF4177E3AA7B2F9DC1FA7AD35BF750F0715ABB6AC1B010127997C288AFF8

This is the file checksum, not the certificate fingerprint. Rebuilt artifacts require independent verification.

## 9. Warning assessment

- PKIX trust-chain and self-signed certificate warnings: consistent with the upload certificate.
- No trusted timestamp: may affect validation after certificate expiration.
- POSIX attributes: not protected by JAR signing; no associated structural validation failure observed.
- JarFile versus JarInputStream: the latter did not recognize the manifest or signatures. `jar tf` listed META-INF/OLL-PARI.SF at position 125, META-INF/OLL-PARI.RSA at 126, and META-INF/MANIFEST.MF at 127. This supports an archive ordering explanation, not a conclusive determination of Play acceptance. Retain the original signed bundle unchanged and revisit if Play rejects it.
- Java Unsafe warnings from Bundletool dependencies and existing Gradle/Kotlin deprecation warnings were nonblocking for the performed checks. Toolchain migration deferred.

## 10. Cleanup

Temporary extracted libraries and debug-signed universal APK were removed. Test-Path returned False for the temporary directory. Original release artifacts, upload key and standalone Bundletool were preserved.

## 11. Previous testing

Milestone 9D: 18 secure PDF unit tests, 39 external link unit tests, 13 HTTPS integration tests; 70 passed. Milestone 9G: 75 manual signed release APK regression tests passed on one physical device. These 145 successful executions were not tests performed directly against the App Bundle.

## 12. Readiness and outstanding work

Local bundle signing, identity, structural and static alignment verification completed. Proceed with internal testing preparation, not public distribution approval.

- Test on a genuine 16 KB runtime and additional devices; verify Play-generated APKs.
- Confirm parish authorization and ownership, developer account, current testing requirements, Play App Signing, upload certificate, store listing, screenshots, privacy policy, Data Safety and content rating; upload and confirm acceptance; establish internal testers.
- Confirm Acronis backup coverage, encryption, controlled key recovery and authorized administrative continuity. Recovery has not been verified.
- Review future AGP/Kotlin/Java maintenance and dependency updates.
- Establish macOS/Xcode environment, iOS identity/signing, iPhone testing and App Store preparation.

No application source changes or dependency upgrades were required during Milestone 9H.

## 13. Related records

- docs/SECURITY_TESTING.md
- docs/ANDROID_SIGNING.md
- docs/ANDROID_RELEASE_VERIFICATION.md
- docs/ANDROID_RELEASE_TESTING.md

Future releases should record source commit, version, toolchain, artifact checksum, certificate, test results and limitations. Never commit private signing keys or passwords.

End of document.
