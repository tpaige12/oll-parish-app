# Our Lady of the Lake Parish App

## Android Release Build and Verification Record



Document created: December 15, 2026

Project milestone: 9F

Release designation: Initial Android Beta



## 1. Release Identification



\- Application name: Our Lady of the Lake

\- Launcher name: OLL Southwick

\- Application ID: org.ollsouthwick.parishapp

\- Android namespace: org.ollsouthwick.parishapp

\- Version name: 0.9.0

\- Version code: 1

\- Flutter version designation: 0.9.0+1

\- Build type: Release

\- Build date: December 15, 2026

\- GitHub repository: tpaige12/oll-parish-app

\- Source branch: milestone-9

\- Source commit: 6342c79



## 2. Development Environment



\- Operating system: Windows 11

\- Flutter: 3.50.3

\- Dart: 3.14.3

\- Java: OpenJDK 25.0.2

\- Gradle: 9.5.0

\- Android Gradle Plugin: 9.3.1

\- Kotlin: 2.4.20

\- Android SDK Build Tools: 37.0.0

\- Java compilation compatibility: Java 17

\- Kotlin JVM target: JVM 17



## 3. Release Build Procedure



Execute from the Flutter project root:



&#x20;   flutter analyze

&#x20;   flutter build apk --release



Build results:



\- Flutter analysis: PASS

\- Release compilation: PASS

\- Gradle assembleRelease: PASS

\- Build duration: 155.2 seconds

\- Build errors: None

\- Reported APK size: 70.8 MB



Generated APK:



&#x20;   build/app/outputs/flutter-apk/app-release.apk



The APK is a generated build artifact and is not

intended to be committed to the GitHub repository.



## 4. Build Optimization



Flutter reported successful font tree-shaking.



CupertinoIcons.ttf:



\- Original size: 257,628 bytes

\- Optimized size: 844 bytes

\- Reduction: 99.7 percent



MaterialIcons-Regular.otf:



\- Original size: 1,645,184 bytes

\- Optimized size: 3,920 bytes

\- Reduction: 99.8 percent



The universal APK contains native libraries for

multiple processor architectures.



Google Play App Bundle distribution is expected

to reduce device-specific download sizes.



## 5. Android Compatibility



Verified directly from the compiled APK:



\- Minimum SDK: 24

\- Minimum Android version: Android 7.0

\- Target SDK: 36

\- Target Android version: Android 16

\- Compile SDK: 36



Supported processor architectures:



\- arm64-v8a

\- armeabi-v7a

\- x86\_64



Supported screen categories:



\- Small

\- Normal

\- Large

\- Extra large



All screen densities are supported according to

the APK metadata.



Actual device compatibility requires functional testing.



## 6. Application Identity Verification



The compiled APK was inspected using Android SDK

Build Tools 37.0.0.



PowerShell verification command:



&#x20;   \& "$env:LOCALAPPDATA\\Android\\Sdk\\build-tools\\37.0.0\\aapt2.exe" dump badging ".\\build\\app\\outputs\\flutter-apk\\app-release.apk"



Verified results:



\- Application ID: org.ollsouthwick.parishapp

\- Version name: 0.9.0

\- Version code: 1

\- Application label: OLL Southwick

\- Application icon: Present

\- Launcher activity:

&#x20; org.ollsouthwick.parishapp.MainActivity



Application identity verification: PASS



## 7. Application Permissions



The compiled APK declares the following permissions:



\- android.permission.INTERNET

\- android.permission.ACCESS\_NETWORK\_STATE

\- org.ollsouthwick.parishapp.DYNAMIC\_RECEIVER\_NOT\_EXPORTED\_PERMISSION



Permission purposes:



INTERNET:

Provides access to the parish website and online

bulletin documents.



ACCESS\_NETWORK\_STATE:

Supports connectivity monitoring, offline detection,

and automatic recovery.



DYNAMIC\_RECEIVER\_NOT\_EXPORTED\_PERMISSION:

Provides internal broadcast receiver protection.



No unexpected permissions were identified.



Release APK permission review: PASS



## 8. Digital Signature Verification



The actual compiled APK was independently verified

using the Android SDK apksigner utility.



PowerShell verification command:



&#x20;   \& "$env:LOCALAPPDATA\\Android\\Sdk\\build-tools\\37.0.0\\apksigner.bat" verify --verbose --print-certs ".\\build\\app\\outputs\\flutter-apk\\app-release.apk"



Verification results:



\- Overall signature verification: PASS

\- APK Signature Scheme v1: Not present

\- APK Signature Scheme v2: Verified

\- APK Signature Scheme v3: Not present

\- APK Signature Scheme v3.1: Not present

\- APK Signature Scheme v3.2: Not present

\- APK Signature Scheme v4: Not present

\- SourceStamp verification: Not present

\- Number of signers: 1

\- Key algorithm: RSA

\- Key size: 2048 bits



APK Signature Scheme v2 is sufficient for the

application's declared minimum Android SDK of 24.



The absence of other signature schemes did not

cause a signature verification failure.



## 9. Signing Certificate



Certificate identity:



\- Common Name: Our Lady of the Lake

\- Organizational Unit: Parish Administration

\- Organization: Our Lady of the Lake Parish

\- Locality: Southwick

\- State: Massachusetts

\- Country: US



Certificate expiration: May 2, 2054



SHA-256 certificate fingerprint:



89BB BFD5 AD81 6A67 708D 6616 1095 FA96 5D1F 5304 D575 C3F7 F5B8 630E 2CCE 15D8



SHA-1 certificate fingerprint:



720C 7887 1303 8EE4 78FF CE72 7103 6CFC EDE0 FE7A



MD5 certificate fingerprint:



DC7D CFD1 3CE9 227B 8474 C491 10B5 E00C



All three fingerprints match the previously

verified permanent Android upload certificate.



The release APK was not signed with the Android

debug certificate.



Signing certificate verification: PASS



## 10. APK File Integrity Checksum



Checksum algorithm: SHA-256



APK checksum:



0D86CA8809F09D5903A4B081064944292C4B841B0119270DB62AE30D55474A54



PowerShell verification command:



&#x20;   Get-FileHash ".\\build\\app\\outputs\\flutter-apk\\app-release.apk" -Algorithm SHA256 | Format-List



This checksum identifies the entire APK file.



It is different from the signing certificate

fingerprint documented in Section 9.



A matching checksum confirms that the file is

identical to the originally recorded artifact.



A newly generated APK may have a different

checksum, even when built from the same source.



Record a new checksum for each release artifact.



## 11. Security Verification



Previous security hardening was completed during

Milestone 9D.



The security test suite included:



\- 18 secure PDF service tests.

\- 39 external link validation tests.

\- 13 controlled HTTPS network tests.



Total automated security tests: 70



All 70 tests passed when executed with the required

local HTTPS test environment.



The release APK verification additionally confirmed:



\- Valid digital signature.

\- Correct permanent signing certificate.

\- Correct application identity.

\- Expected application permissions.

\- No debug signing certificate.



Release-mode functional security testing remains

part of Milestone 9G.



## 12. Known Build Warnings



The release build reported a Kotlin Gradle Plugin

deprecation warning.



The APK verification utility also reported a Java

restricted native-access warning.



Neither warning prevented successful compilation

or digital signature verification.



Migration to built-in Kotlin and the newer Android

Gradle Plugin DSL remains a future maintenance task.



The migration is deferred until after the initial

Android beta release.



## 13. Release Installation Considerations



The existing development application is signed

with the Android debug certificate.



The release APK is signed with the permanent

upload certificate.



Android normally prevents an application update

when the existing and replacement applications

have incompatible signing certificates.



Before installing the release APK:



1\. Identify the existing development application.

2\. Export any important saved parish bulletins.

3\. Confirm that removal of local application data

&#x20;  is acceptable.

4\. Uninstall the conflicting debug application

&#x20;  if necessary.

5\. Install the verified release APK.

6\. Perform release-mode regression testing.



The initial release test device will be the

OnePlus 12 Android smartphone.



Installation and functional testing are scheduled

for Milestone 9G.



## 14. Release Verification Checklist



Verification date: December 15, 2026



\- Flutter analysis: PASS

\- Release compilation: PASS

\- APK generation: PASS

\- Build optimization: PASS

\- APK signature verification: PASS

\- SHA-256 certificate fingerprint: PASS

\- SHA-1 certificate fingerprint: PASS

\- MD5 certificate fingerprint: PASS

\- Permanent upload key verification: PASS

\- Application ID verification: PASS

\- Version name verification: PASS

\- Version code verification: PASS

\- Minimum SDK verification: PASS

\- Target SDK verification: PASS

\- Compile SDK verification: PASS

\- Processor architecture verification: PASS

\- Application label verification: PASS

\- Launcher activity verification: PASS

\- Permission review: PASS

\- APK checksum generation: PASS



Overall APK build and static verification: PASS



## 15. Outstanding Verification



The following activities remain outstanding:



\- Release APK installation on the OnePlus 12.

\- Release-mode functional regression testing.

\- Release-mode offline and recovery testing.

\- Release-mode bulletin viewing and sharing.

\- Android App Bundle generation.

\- Android App Bundle signature verification.

\- Google Play App Signing enrollment.

\- Google Play internal testing.

\- Google Play distribution compatibility review.

\- Acronis keystore backup and recovery verification.

\- Future Kotlin and Gradle compatibility migration.

\- iPhone build and functional testing.



Successful APK compilation and signature verification

do not establish that all application features work

correctly in release mode.



## 16. Related Project Documentation



Android signing and key management:



&#x20;   docs/ANDROID\_SIGNING.md



Security testing procedures:



&#x20;   docs/SECURITY\_TESTING.md



This release verification record should be updated

or supplemented for subsequent application releases.



Never include actual passwords or private signing

keys in release documentation.



End of document.
