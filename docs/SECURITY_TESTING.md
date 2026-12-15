\# Our Lady of the Lake Parish App

\## Security Testing and Validation



\- Milestone: 9D

\- Application version: 0.9.0+1

\- Android application ID: org.ollsouthwick.parishapp

\- Validation date: December 15, 2026

\- Development platform: Windows 11



\## 1. Security Controls



\### Android Application



\- Reviewed merged Android release manifest.

\- No unnecessary sensitive permissions identified.

\- Application backup disabled.

\- Cleartext network traffic disabled by default.

\- Application components and exported activities reviewed.



\### WebView Navigation



\- Trusted parish domains explicitly defined.

\- HTTPS required for internal parish navigation.

\- Unsupported navigation schemes rejected.

\- External websites opened outside the application.

\- Telephone, email and mapping links validated.

\- JavaScript execution restricted to trusted parish pages

&#x20; for application-injected scripts.



\### PDF Security



\- Centralized secure PDF retrieval service.

\- HTTPS required for PDF retrieval.

\- Embedded URL credentials rejected.

\- HTTPS-to-HTTP redirects rejected.

\- Maximum of five redirects permitted.

\- Maximum PDF size of 50 MiB.

\- Maximum download duration of 60 seconds.

\- PDF file signature validation.

\- HTTP error response handling.

\- Temporary file management.

\- Atomic storage of completed bulletin downloads.



\## 2. Automated Test Files



\- test/secure\_pdf\_service\_test.dart

\- test/external\_link\_service\_test.dart

\- test/secure\_pdf\_network\_test.dart



\## 3. Verified Test Results



December 15, 2026:



| Test Suite | Passed |

|---|---:|

| PDF Security | 18 |

| External Link Security | 39 |

| HTTPS Network Security | 13 |

| Total | 70 |



Full testing result:



&#x20;   01:05 +70: All tests passed!



Static analysis:



&#x20;   No issues found!



Normal development testing:



&#x20;   00:02 +57 \~13: 13 skipped tests.

&#x20;   00:02 +57 \~13: All other tests passed!



\## 4. Standard Development Testing



Run from the project root:



```powershell

flutter analyze

flutter test

```



Expected results:



\- No analyzer issues.

\- 57 successful automated tests.

\- 13 intentionally skipped network tests.

\- Zero failed tests.



The network tests require temporary HTTPS credentials.



\## 5. Full HTTPS Security Testing



Run the following commands in PowerShell from the

project root.



\### Create Temporary Certificate Directory



```powershell

$testDir = "$env:TEMP\\oll\_parish\_security\_tests"

New-Item -ItemType Directory -Path $testDir -Force

```



\### Create Temporary Certificate



```powershell

$cert = New-SelfSignedCertificate `

&#x20;   -DnsName "localhost" `

&#x20;   -CertStoreLocation "Cert:\\CurrentUser\\My" `

&#x20;   -FriendlyName "OLL Parish Temporary HTTPS Test" `

&#x20;   -NotAfter (Get-Date).AddDays(7) `

&#x20;   -KeyExportPolicy Exportable

```



\### Export Public Certificate



```powershell

Export-Certificate `

&#x20;   -Cert $cert `

&#x20;   -FilePath "$testDir\\localhost.cer"

```



\### Convert Certificate to PEM



```powershell

certutil -encode `

&#x20;   "$testDir\\localhost.cer" `

&#x20;   "$testDir\\localhost.pem"

```



\### Export Temporary Private Key



```powershell

$pfxPassword = Read-Host `

&#x20;   "Enter a temporary certificate password" `

&#x20;   -AsSecureString



Export-PfxCertificate `

&#x20;   -Cert $cert `

&#x20;   -FilePath "$testDir\\localhost.pfx" `

&#x20;   -Password $pfxPassword

```



\### Configure Temporary Password



```powershell

$env:OLL\_TEST\_PFX\_PASSWORD = `

&#x20;   \[System.Net.NetworkCredential]::new(

&#x20;       "", $pfxPassword

&#x20;   ).Password

```



\### Execute All Tests



```powershell

flutter test

```



Expected result:



&#x20;   +70: All tests passed!



Allow approximately one to two minutes.



The network tests include the full production

60-second download timeout.



\## 6. Temporary Credential Cleanup



After testing, execute the following commands in

the same PowerShell session.



```powershell

Remove-Item Env:\\OLL\_TEST\_PFX\_PASSWORD `

&#x20;   -ErrorAction SilentlyContinue



Remove-Item `

&#x20;   -Path "Cert:\\CurrentUser\\My\\$($cert.Thumbprint)" `

&#x20;   -DeleteKey



Remove-Item `

&#x20;   -LiteralPath $testDir `

&#x20;   -Recurse -Force



Remove-Variable -Name pfxPassword,cert `

&#x20;   -ErrorAction SilentlyContinue

```



Confirm that temporary credentials and files have

been removed.



Run standard development testing again:



```powershell

flutter test

```



Expected result:



\- 57 passed.

\- 13 skipped.

\- Zero failures.



Never commit certificates, private keys or passwords

to GitHub.



Do not install the temporary certificate in the

Windows Trusted Root Certification Authorities store.



\## 7. Network Security Test Coverage



1\. Valid HTTPS PDF retrieval.

2\. Secure HTTPS redirects.

3\. HTTPS-to-HTTP redirect rejection.

4\. Redirects containing credentials rejected.

5\. Exactly five redirects accepted.

6\. Excessive redirects rejected.

7\. Missing redirect destination rejected.

8\. HTTP 404 response handling.

9\. HTTP 500 response handling.

10\. Oversized advertised content rejected.

11\. Oversized streamed content rejected.

12\. Invalid PDF content rejected.

13\. Production download timeout enforced.



\## 8. Known Limitations



\- Automated security testing is not a comprehensive

&#x20; penetration test.

\- PDF signature validation is not malware scanning

&#x20; or complete PDF structural validation.

\- WebView URL classification tests do not establish

&#x20; complete end-to-end WebView security enforcement.

\- WebView navigation restrictions are not a

&#x20; comprehensive network firewall.

\- Some Android manufacturers may permit device-to-device

&#x20; data transfer despite application backup restrictions.

\- iPhone security and functional testing remain pending.

\- Actual donation payment processing was not tested.

\- Temporary PDF files may remain after abrupt

&#x20; application termination.



\## 9. Maintenance Recommendations



Repeat security testing following:



\- Flutter SDK upgrades.

\- Dart SDK upgrades.

\- Android SDK or Gradle upgrades.

\- WebView dependency upgrades.

\- PDF rendering dependency upgrades.

\- Changes to external link handling.

\- Changes to PDF retrieval or storage.

\- Changes to Android application permissions.

\- Major application releases.



\## 10. Milestone Validation



Milestone 9D security testing successfully completed

on December 15, 2026.



All 70 automated security tests passed.



Temporary HTTPS testing credentials were removed

and their removal verified.



Normal development testing successfully completed

with 57 passed and 13 intentionally skipped tests.



Final repository review and commit remain pending.

