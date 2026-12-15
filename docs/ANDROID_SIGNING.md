# Our Lady of the Lake Parish App

## Android Release Signing and Key Management



Document created: December 15, 2026

Project milestone: 9E

Application: OLL Southwick



## 1. Application Identity



\- Application name: Our Lady of the Lake

\- Launcher name: OLL Southwick

\- Android application ID: org.ollsouthwick.parishapp

\- Android namespace: org.ollsouthwick.parishapp

\- Initial beta version: 0.9.0+1

\- GitHub repository: tpaige12/oll-parish-app

\- Development branch: milestone-9



The application ID should remain unchanged after publication

to Google Play.



## 2. Android Upload Keystore



The permanent Android upload keystore was created on

December 15, 2026.



Keystore details:



\- Filename: oll-parish-upload.p12

\- Keystore format: PKCS12

\- Key alias: oll-parish-upload

\- Key algorithm: RSA

\- Key size: 2048 bits

\- Validity period: 10,000 days

\- Certificate expiration: May 2, 2054



Certificate identity:



\- Common Name: Our Lady of the Lake

\- Organizational Unit: Parish Administration

\- Organization: Our Lady of the Lake Parish

\- Locality: Southwick

\- State: Massachusetts

\- Country: US



## 3. Certificate Fingerprints



SHA-1:



72:0C:78:87:13:03:8E:E4:78:FF:CE:72:71:03:6C:FC:ED:E0:FE:7A



SHA-256:



89:BB:BF:D5:AD:81:6A:67:70:8D:66:16:10:95:FA:96:5D:1F:53:04:D5:75:C3:F7:F5:B8:63:0E:2C:CE:15:D8



These fingerprints identify the public upload certificate.

They are not passwords or private signing credentials.



## 4. Keystore Storage



The keystore is stored outside the Git repository.



Current development computer location:



C:\\Users\\TimPaige\\AndroidSigning\\OLLParish\\oll-parish-upload.p12



Recommended directory on another Windows computer:



%USERPROFILE%\\AndroidSigning\\OLLParish\\



The keystore must not be committed to GitHub, distributed

with application source code, or shared publicly.



## 5. Local Signing Configuration



The local signing properties file is:



android/key.properties



Required properties:



&#x20;   storePassword=<actual keystore password>

&#x20;   keyPassword=<actual keystore password>

&#x20;   keyAlias=oll-parish-upload

&#x20;   storeFile=C:/Users/TimPaige/AndroidSigning/OLLParish/oll-parish-upload.p12



Replace the entire password placeholder, including the

angle brackets, with the actual password.



Both passwords must be identical for the existing

PKCS12 keystore.



Property names are case-sensitive.



Do not surround passwords with quotation marks.



Use forward slashes in the Windows keystore path.



Literal backslashes in passwords must be escaped

according to Java Properties syntax.



The properties file contains plaintext credentials.

Restrict access to authorized administrators.



Never include actual passwords in documentation,

GitHub commits, screenshots, or support conversations.



## 6. Git Credential Protection



The project Git exclusion rules include:



&#x20;   key.properties

&#x20;   \*.keystore

&#x20;   \*.jks

&#x20;   \*.p12

&#x20;   \*.pfx



Verify the properties file is ignored:



&#x20;   git check-ignore -v android/key.properties



Verify the properties file is not tracked:



&#x20;   git ls-files -- android/key.properties



The second command should return no output.



Git exclusions do not encrypt files or protect files

that were previously tracked or forcibly added.



## 7. Gradle Signing Configuration



Configuration file:



android/app/build.gradle.kts



The Gradle configuration loads release signing credentials

from android/key.properties.



Signing assignments:



\- Debug: Android debug keystore

\- Profile: Android debug keystore

\- Release: Permanent parish upload keystore



Release builds are not configured to fall back to

the debug signing key.



Do not distribute a release artifact until its signature

has been independently verified.



## 8. Java Environment



The current development environment uses the Java

runtime included with Android Studio.



If JAVA\_HOME is not configured, execute the following

PowerShell commands:



&#x20;   $env:JAVA\_HOME = "C:\\Program Files\\Android\\Android Studio\\jbr"

&#x20;   $env:Path = "$env:JAVA\_HOME\\bin;$env:Path"



Verify Java and keytool availability:



&#x20;   java -version

&#x20;   Get-Command keytool



These environment changes apply to the current

PowerShell session.



## 9. Verify the Upload Keystore



From PowerShell:



&#x20;   keytool -list -v -keystore "$env:USERPROFILE\\AndroidSigning\\OLLParish\\oll-parish-upload.p12" -storetype PKCS12 -alias oll-parish-upload



Enter the keystore password when prompted.



Verify:



\- Entry type is PrivateKeyEntry.

\- Key alias is oll-parish-upload.

\- SHA-256 fingerprint matches Section 3.

\- Certificate expiration is May 2, 2054.



## 10. Verify Gradle Signing



From the Flutter project root:



&#x20;   .\\android\\gradlew.bat -p android :app:signingReport



Verify that the release variant reports:



\- Config: release

\- Store: oll-parish-upload.p12

\- Alias: oll-parish-upload

\- SHA-256 fingerprint matching Section 3



Debug and profile variants should continue to use

the Android debug keystore.



A BUILD SUCCESSFUL message alone does not establish

that release signing authentication passed.



Inspect the release variant for errors.



## 11. Generate a Release APK



From the Flutter project root:



&#x20;   flutter analyze

&#x20;   flutter build apk --release



Expected output:



build/app/outputs/flutter-apk/app-release.apk



Use the Android SDK apksigner utility to independently

verify the APK signature and certificate fingerprint.



The expected release certificate is the upload

certificate documented in Section 3.



Do not distribute an unsigned APK or an APK signed

with the debug certificate.



Release APK generation and verification are scheduled

for Milestone 9F.



## 12. Generate an Android App Bundle



From the Flutter project root:



&#x20;   flutter build appbundle --release



Expected output:



build/app/outputs/bundle/release/app-release.aab



The Android App Bundle is intended for Google Play

distribution.



Verify the bundle signature and signing certificate

before uploading it to Google Play.



Android App Bundle generation and verification are

scheduled for Milestone 9H.



## 13. Google Play App Signing



The project is intended to use Google Play App Signing.



Two separate signing keys are involved:



Upload key:



\- Maintained by authorized parish app administrators.

\- Used to sign Android App Bundles submitted to Google Play.

\- Identifies authorized application uploads.



App signing key:



\- Managed by Google Play when enrolled.

\- Used to sign applications distributed through Google Play.

\- May have a different certificate fingerprint.



The upload certificate documented in Section 3 must

not be confused with the Google Play app signing

certificate.



Google Play enrollment has not yet been completed.



If the upload key is lost or compromised, an authorized

Google Play administrator can generally request an

upload key reset after enrollment.



## 14. Android Installation Considerations



Android requires compatible signing certificates

when updating an existing application.



A release APK signed with the upload key generally

cannot replace a debug APK with the same application ID.



Uninstalling the debug application may be necessary

before installing the release APK.



Uninstalling the application removes locally stored

application data, including saved parish bulletins.



Export important saved bulletins before uninstalling.



Google Play distributed builds may also use a different

signing certificate from locally signed release APKs.



## 15. Backup and Recovery



Selected backup solution: Acronis



The following directory should be included in the

encrypted backup configuration:



C:\\Users\\TimPaige\\AndroidSigning\\OLLParish\\



Backup requirements:



\- Include the complete keystore file.

\- Enable backup encryption.

\- Maintain multiple backup versions.

\- Protect backup access credentials.

\- Store the keystore password separately in a secure

&#x20; password manager.

\- Restrict access to authorized administrators.

\- Periodically test restoration.



Recovery verification:



1\. Restore the keystore to a temporary secure location.

2\. Verify the restored keystore using keytool.

3\. Confirm the original password is accepted.

4\. Compare the SHA-256 fingerprint with Section 3.

5\. Confirm the private key entry is present.

6\. Securely remove unnecessary restored copies.



Backup strategy selected: December 15, 2026.



Backup completion and recovery testing have not yet

been independently verified.



## 16. Configure a New Development Computer



1\. Install Flutter and Android Studio.

2\. Clone the parish application GitHub repository.

3\. Configure the Flutter and Android development tools.

4\. Restore the original upload keystore securely.

5\. Create android/key.properties locally.

6\. Enter the authorized signing credentials.

7\. Update storeFile to the restored keystore location.

8\. Verify Git credential exclusions.

9\. Run flutter pub get.

10\. Run flutter analyze.

11\. Run the Gradle signing report.

12\. Verify the certificate fingerprints.

13\. Generate and verify a signed release build.



Do not generate a replacement upload key simply because

the application is moved to a new computer.



## 17. Administrator Handover



Future authorized parish app administrators should

receive secure access to:



\- GitHub repository.

\- Google Play Console account.

\- Original upload keystore.

\- Keystore password.

\- Encrypted backup and recovery procedures.

\- Application development documentation.

\- Application release procedures.



Passwords and private keys must be transferred using

an approved secure method, not ordinary email.



Google Play account access and parish authorization

should be reviewed during administrator transitions.



## 18. Known Technical Maintenance Items



The current Android build configuration uses legacy

Kotlin and Android Gradle Plugin compatibility settings.



Current settings include:



&#x20;   android.builtInKotlin=false

&#x20;   android.newDsl=false



The project also explicitly applies the Kotlin

Android Gradle plugin.



Gradle and Flutter currently report deprecation warnings.



Migration to built-in Kotlin and the newer Android

Gradle Plugin DSL is deferred until after the initial

Android beta release.



The migration should be completed and regression tested

before upgrading to incompatible future build tools.



## 19. Signing Verification Record



Verification date: December 15, 2026



\- Upload keystore generated: PASS

\- Private key entry verified: PASS

\- Original password authentication: PASS

\- SHA-1 certificate fingerprint: PASS

\- SHA-256 certificate fingerprint: PASS

\- Gradle release signing configuration: PASS

\- Independent debug signing configuration: PASS

\- Profile signing configuration: PASS

\- Git credential exclusions: PASS

\- Flutter analysis: PASS

\- Git diff validation: PASS

\- Backup strategy selected: COMPLETE

\- Backup recovery test: PENDING

\- Signed release APK verification: PENDING

\- Signed Android App Bundle verification: PENDING

\- Google Play App Signing enrollment: PENDING



## 20. Document Maintenance



Update this document whenever there is a change to:



\- Signing keys or certificates.

\- Keystore storage location.

\- Backup or recovery procedures.

\- Application identity.

\- Google Play App Signing configuration.

\- Authorized application administrators.

\- Android build and release procedures.



Never record actual passwords or private signing keys

in this document.



End of document.
