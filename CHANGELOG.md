## v4.0.8 (41)

- Added a **Biometric attendance** toggle in Profile. After successful Face ID, Touch ID, or supported Android biometric verification, check-in and check-out use the employee's profile photo. The usual selfie flow is available when biometrics are off, verification fails, or the profile photo is unavailable.
- Added a dismissible **New version available** ribbon above the bottom navigation bar. When the store reports an update, Profile settings also shows the available version or build number and links to the store. Dismissing the ribbon keeps the Profile option available.

## v4.0.9 (42)

- Added a compact Home banner to enable biometric attendance and refined the Profile switch.
- Hid **Apply Leave** in Attendance and Profile for employees on probation.

## v4.0.10 (43)

- Check-in uses a fresh Home location reading inside the 40 m office radius. On Android, approved office Wi-Fi can verify check-in when GPS is uncertain. A confirmed outside reading blocks check-in.
- Improved GPS sampling and shortened the location messages. Home now requires separate reliable readings before displaying an outside result.
- Added the attendance guide and a separate Home status strip showing when nine hours are complete, including lunch.
- Simplified the branded account recovery screen and added a retry for temporary verification failures.
- Added background office exit detection and offline checkout queuing. Automatic checkout remains disabled pending support on the existing attendance endpoint.

## v4.0.11 (44)

- Faster office check-in with improved GPS and an office Wi-Fi fallback.
- A simpler location card with clearer messages and quick retry.
- New attendance help and a Home status showing when your nine hours are complete.
- A clearer recovery screen when the app can’t load your account.

## v4.0.12 (46)

- Added missed-attendance and month-end reminders. Reminders stay in Notifications until cleared. Tapping one marks it as read and opens the relevant attendance record, date, or month.
- Added late-mark reminders showing how many late marks remain before loss of pay applies. Three late marks are allowed per calendar month. Loss of pay applies from the fourth, regardless of leave balance.
- Added a badge to the bottom-bar Notification icon for pending notifications, delivered pushes, and unread reminders.
- The top App Bar on Profile, Notifications, and Attendance hides when you swipe up and returns when you swipe down.

## v5.0.0 (47)

- Refreshed Home, Attendance, Updates, Profile, and sign-in with a consistent Glass UI, softer yellow backgrounds, and clearer spacing.
- Updated Regularize, Apply Leave, and Leave Data with matching forms, glass dropdowns, and yellow primary buttons.
- Added centered empty states across record screens and direct **Add** actions for Projects, Work Experience, and Education.
- Added licensed holiday thumbnails for common Indian holidays, with image credits and the standard holiday icon as a fallback.
- Updated dialogs, snackbars, and the shared loader to match the app. Added a short glass highlight animation to the splash logo.
- Added Bank document removal controls for PAN, Aadhaar, and passbook or cheque images. Saved documents can be restored before saving, and removal is reflected after the server confirms it.
