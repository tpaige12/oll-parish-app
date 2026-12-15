# Our Lady of the Lake Parish App

## Android Release Installation and Testing Record



Document date: December 15, 2026

Milestone: 9G

Status: Release testing completed with documented limitations



---



## 1. Purpose



This document records the installation, functional regression

testing, offline operation testing, and user experience assessment

of the first signed Android release of the Our Lady of the Lake

Parish application.



Testing was performed using the previously built and independently

verified release APK rather than a Flutter debug build.



The objective was to confirm that the production release retains

the functionality established during development and security

hardening.



## 2. Application Information



Application: Our Lady of the Lake Parish App

Launcher name: OLL Southwick

Application ID: org.ollsouthwick.parishapp

Version: 0.9.0

Build number: 1

Build mode: Release

Distribution format: APK

APK size: 70.8 MB

Minimum Android API: 24

Target Android API: 36

Compile Android API: 36



Parish website:

https://www.ollsouthwick.org/



Git repository:

tpaige12/oll-parish-app



Development branch:

milestone-9



Release source commit:

6342c79



Release verification documentation commit:

2701afe



## 3. Test Environment



Device manufacturer: OnePlus

Device model: OnePlus 12

Device identifier: CPH2583

ADB device identifier: 86b9e2d3

Processor architecture: ARM64

Operating system: Android 17

Android API level: 37



Development workstation: Windows 11

Development framework: Flutter

Installation method: Android Debug Bridge (ADB)

Email application used for sharing tests: Microsoft Outlook



Testing included both connected and disconnected network

conditions.



## 4. Release Artifact Identification



APK location:



build/app/outputs/flutter-apk/app-release.apk



APK SHA-256 checksum:



0D86CA8809F09D5903A4B081064944292C4B841B0119270DB62AE30D55474A54



Signing certificate SHA-256 fingerprint:



89:BB:BF:D5:AD:81:6A:67:70:8D:66:16:10:95:FA:96:5D:1F:53:04:D5:75:C3:F7:F5:B8:63:0E:2C:CE:15:D8



Signing certificate alias:

oll-parish-upload



Signature verification:

Passed



APK Signature Scheme v2:

Verified



The APK was installed without rebuilding or modifying the

previously verified release artifact.



## 5. Device Preparation



The Android device was successfully identified using Flutter

device discovery.



Two parish application installations were identified.



Original development application:



org.ollsouthwick.oll\_parish\_app



Current development application:



org.ollsouthwick.parishapp



The current development application was confirmed using the

Android package manager.



The original development application was intentionally retained.



The current development application was signed with a debug

certificate and therefore could not be directly replaced by the

release APK signed with the permanent parish upload key.



The tester explicitly approved a clean installation and confirmed

that previously downloaded test bulletins did not need to be

preserved.



The conflicting development application was successfully removed.



## 6. Release Installation



The verified release APK was installed directly using ADB.



PowerShell installation command:



\& "$env:LOCALAPPDATA\\Android\\Sdk\\platform-tools\\adb.exe" -s 86b9e2d3 install ".\\build\\app\\outputs\\flutter-apk\\app-release.apk"



Installation result:



Performing Streamed Install

Success



The release application was subsequently launched using its

permanent application ID.



PowerShell launch command:



\& "$env:LOCALAPPDATA\\Android\\Sdk\\platform-tools\\adb.exe" -s 86b9e2d3 shell am start -n org.ollsouthwick.parishapp/.MainActivity



Launch request:

Accepted



Application launch:

Passed



No installation errors were reported.



## 7. Launch and Branding Testing



Test L1: Application launches without crashing.

Result: PASS



Test L2: Branded splash screen displays correctly.

Result: PASS



Test L3: Parish home page loads successfully.

Result: PASS



Test L4: Application header displays correctly.

Result: PASS



Test L5: All four native navigation buttons appear.

Result: PASS



Test L6: No Flutter debug banner appears.

Result: PASS



Test L7: No unexpected error messages appear.

Result: PASS



Test L8: Application is responsive.

Result: PASS



Group result: 8 of 8 passed.



## 8. Group A - Native Navigation



Test A1: Home navigation loads the parish home page.

Result: PASS



Test A2: Bulletins navigation loads the bulletin page.

Result: PASS



Test A3: News navigation displays parish news.

Result: PASS



Test A4: Mass Times navigation displays the Mass Times section.

Result: PASS



Test A5: Home navigation returns to the home page.

Result: PASS



Test A6: Website hamburger menu opens and functions correctly.

Result: PASS



Test A7: Internal parish links remain within the application.

Result: PASS



Test A8: Android Back gesture returns to the previous page.

Result: PASS



Group result: 8 of 8 passed.



## 9. Group B - PDF Bulletin Viewing



Test B1: Bulletin page loads correctly.

Result: PASS



Test B2: View as PDF opens the native PDF viewer.

Result: PASS



Test B3: PDF loads without errors.

Result: PASS



Test B4: Bulletin pages display and scroll correctly.

Result: PASS



Test B5: Pinch-to-zoom functionality operates correctly.

Result: PASS



Test B6: Native Download and Share controls appear.

Result: PASS



Test B7: Android Back returns to the bulletin page.

Result: PASS



Test B8: A different bulletin opens correctly.

Result: PASS



Test B9: Returning to Home restores normal navigation.

Result: PASS



Group result: 9 of 9 passed.



Normal HTTPS bulletin retrieval and native PDF rendering were

successfully verified in release mode.



## 10. Group C - Bulletin Downloading and Storage



Test C1: Bulletin page loads correctly.

Result: PASS



Test C2: Native PDF viewer opens correctly.

Result: PASS



Test C3: Bulletin download completes successfully.

Result: PASS



Test C4: Download confirmation appears.

Result: PASS



Test C5: Downloaded bulletin appears in Saved Bulletins.

Result: PASS



Test C6: Saved bulletin opens correctly.

Result: PASS



Test C7: A second bulletin downloads successfully.

Result: PASS



Test C8: Both downloaded bulletins appear in Saved Bulletins.

Result: PASS



Test C9: Repeated download does not create a duplicate entry.

Result: PASS



Test C10: Selected bulletin can be deleted without removing

the remaining bulletin.

Result: PASS



Group result: 10 of 10 passed.



Local bulletin storage, duplicate prevention, retrieval, and

deletion were successfully verified.



## 11. Group D - Bulletin Sharing



Test D1: Bulletin page loads correctly.

Result: PASS



Test D2: An unsaved bulletin opens in the native PDF viewer.

Result: PASS



Test D3: Native Share button opens Android sharing options.

Result: PASS



Test D4: Microsoft Outlook opens an email composition window.

Result: PASS



Test D5: Correct online bulletin PDF is attached.

Result: PASS



Test D6: Canceling email composition returns to the parish app.

Result: PASS



Test D7: Previously downloaded bulletin appears in Saved

Bulletins.

Result: PASS



Test D8: Sharing a saved bulletin opens Android sharing options.

Result: PASS



Test D9: Correct saved bulletin PDF is attached in Outlook.

Result: PASS



Test D10: Canceling email composition and returning Home

preserves normal application functionality.

Result: PASS



Group result: 10 of 10 passed.



Both online and locally saved PDF sharing were successfully

verified.



Actual email delivery was not required or tested.



Testing used the native PDF viewer Share button rather than

the parish website's separate social sharing controls.



## 12. Group E - External Websites and Donations



Test E1: Parish home page loads correctly.

Result: PASS



Test E2: External website opens outside the parish application.

Result: PASS



Test E3: Returning to the parish application preserves navigation.

Result: PASS



Test E4: Online donation website opens externally.

Result: PASS



Test E5: Correct donation website loads securely.

Result: PASS



Test E6: Returning from the donation website restores normal

application operation.

Result: PASS



Test E7: Parish Facebook link opens externally.

Result: PASS



Test E8: Returning from Facebook produces no unexpected errors.

Result: PASS



Test E9: Internal parish links remain within the application.

Result: PASS



Test E10: Home navigation continues functioning correctly.

Result: PASS



Group result: 10 of 10 passed.



External website handling, donation website navigation, and

social media navigation were successfully verified.



Actual donation transactions, payment processing, and external

account authentication were not tested.



## 13. Group F - Telephone, Email, and Maps



Test F1: Parish contact information displays correctly.

Result: PASS



Test F2: Telephone link opens the Android dialer.

Result: PASS



Test F3: Correct parish telephone number appears.

Result: PASS



Test F4: Returning from the dialer restores normal operation.

Result: PASS



Test F5: Email link opens an email application or selection menu.

Result: PASS



Test F6: Correct parish email recipient appears.

Result: PASS



Test F7: Canceling email composition restores normal operation.

Result: PASS



Test F8: Map or directions link opens an external application.

Result: PASS



Test F9: Correct parish destination appears.

Result: PASS



Test F10: Returning to the parish application and selecting Home

restores normal operation.

Result: PASS



Group result: 10 of 10 passed.



Actual telephone calls, email delivery, and driving navigation

were not required or tested.



## 14. Offline Operation and Automatic Recovery



Test O1: Airplane Mode with Wi-Fi disabled removes network

connectivity.

Result: PASS



Test O2: Application displays the branded offline screen.

Result: PASS



Test O3: Parish logo and offline message display correctly.

Result: PASS



Test O4: Retry while offline does not crash the application.

Result: PASS



Test O5: Saved Bulletins remains accessible without connectivity.

Result: PASS



Test O6: Saved bulletin opens without internet access.

Result: PASS



Test O7: Saved bulletin can be attached to an Outlook email

while offline.

Result: PASS



Test O8: Canceling email composition returns to the offline

screen without errors.

Result: PASS



Test O9: Restoring connectivity automatically recovers the

application without requiring manual Retry.

Result: PASS



Test O10: All four native navigation buttons function normally

after connectivity is restored.

Result: PASS



Group result: 10 of 10 passed.



Offline bulletin access, offline PDF sharing, branded offline

handling, manual retry, and automatic recovery were successfully

verified in release mode.



## 15. Release Performance Assessment



The tester reported the following overall assessment:



"No defects, looks great!"



Qualitative user experience assessment:

Satisfactory



Reported performance defects:

None



Reported functional defects:

None



Corrective code changes required:

None identified



A forced application restart and Android startup timing procedure

was provided to the tester.



However, quantitative startup timing results were not supplied.



Saved bulletin persistence following a forced application restart

was not explicitly confirmed.



These items are therefore recorded as unverified rather than

included in the confirmed test totals.



No measured performance comparison between debug and release

builds was recorded.



## 16. Release Testing Scorecard



Launch and branding:

8 of 8 passed



Native navigation:

8 of 8 passed



PDF bulletin viewing:

9 of 9 passed



Bulletin downloading and storage:

10 of 10 passed



Bulletin sharing:

10 of 10 passed



External websites, donations, and social media:

10 of 10 passed



Telephone, email, and maps:

10 of 10 passed



Offline operation and automatic recovery:

10 of 10 passed



Total confirmed tests: 75

Total passed: 75

Total failed: 0

Success rate: 100 percent



Reported defects: 0

Reported release blockers: 0



The test results are based on explicit tester confirmations

for each completed test group.



## 17. Previous Automated Security Testing



Milestone 9D established an automated security test suite.



Secure PDF service tests: 18

External link service tests: 39

Controlled HTTPS network tests: 13



Total automated security tests: 70



All 70 automated security tests passed during the controlled

security testing session.



The automated security tests are separate from the 75 confirmed

manual Android release tests.



The combined results represent 145 successful test executions

across the security and release testing phases.



The automated tests were not independently repeated against

the installed release APK.



Additional details are available in:



docs/SECURITY\_TESTING.md



## 18. Defect Register



No defects were reported during the signed release installation

and manual regression testing.



No corrective application source code changes were identified

as necessary during Milestone 9G.



This finding applies to the tested device, application version,

and documented test conditions.



It does not establish that the application is free of all

potential defects.



## 19. Testing Limitations



The following limitations remain:



- Release testing was performed on one physical Android device.

- Additional Android manufacturers and screen sizes remain

&#x20; untested.

- Older supported Android versions remain untested.

- Tablet-specific behavior remains untested.

- Quantitative cold startup timing remains unverified.

- Saved bulletin persistence following a forced application

&#x20; restart remains unverified.

- Long-duration application stability remains unverified.

- Actual donation transactions were not tested.

- Actual email delivery and telephone calls were not tested.

- Connected Wi-Fi without internet access was not independently

&#x20; tested.

- Google Play distribution and installation remain untested.

- Android App Bundle verification remains outstanding.

- Native library 16 KB memory page compatibility remains

&#x20; unverified.

- iPhone release testing remains outstanding.



Successful testing on the OnePlus 12 does not replace broader

device compatibility testing or Google Play validation.



## 20. Release Readiness Assessment



The signed Android release APK was successfully installed and

tested.



All 75 explicitly confirmed manual release tests passed.



No functional defects or release blockers were reported under

the tested conditions.



The application is considered ready to proceed to Android App

Bundle generation and subsequent Google Play internal testing

preparation.



This assessment does not constitute approval for unrestricted

public distribution.



Additional distribution, compatibility, policy, and device

testing requirements must be addressed before public release.



## 21. Remaining Milestone 9 Activities



Milestone 9H:

Generate and verify the signed Android App Bundle.



Milestone 9I:

Prepare Google Play internal testing.



Milestone 9J:

Finalize the Android beta release milestone.



Additional outstanding activities:



- Verify native library and package alignment compatibility.

- Complete Google Play App Signing enrollment.

- Prepare applicable privacy and data safety disclosures.

- Confirm parish authorization and administrative ownership.

- Verify Acronis signing key backup and recovery.

- Conduct additional Android device compatibility testing.

- Address future Gradle and Kotlin compatibility requirements.

- Complete iPhone build and testing activities.



## 22. Related Documentation



docs/SECURITY\_TESTING.md



docs/ANDROID\_SIGNING.md



docs/ANDROID\_RELEASE\_VERIFICATION.md



docs/ANDROID\_RELEASE\_TESTING.md



## 23. Milestone Completion Record



Milestone: 9G

Description: Android release installation and regression testing

Application version: 0.9.0

Build number: 1

Test device: OnePlus 12

Confirmed manual tests: 75

Confirmed passed tests: 75

Confirmed failed tests: 0

Reported defects: 0



Disposition:



Proceed to Milestone 9H following documentation verification

and Git repository synchronization.



---



End of document.
