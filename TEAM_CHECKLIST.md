# Remedi: Team Checklist (9 Dec 2026, 10am)

## Check on a real iPhone (the Simulator can't test these)
- [ ] **VoiceOver behind the camera message (Fix A):** turn camera access off, tap **Scan QR code**, turn on VoiceOver and swipe through. Does it read only the message and its buttons, or also the hidden token box? Then decide: keep Fix A, add the "modal" option, or undo it.
- [ ] **Camera permission:** the first time you tap **Scan QR code**, iOS asks "Remedi accesses camera to scan QR codes for eScripts". Say **Don't Allow**: does "Camera Access Required" show? Does **Open Settings** open Remedi's settings page?
- [ ] **Camera turns off:** open the scanner, then go back without scanning. Does the green camera dot disappear?
- [ ] **One scan, one page:** scan an eScript QR code. Does "Script found" open only once?
- [ ] **Face ID:** in the Simulator test, Face ID once didn't open the QR page on the first try. Probably the test's timing, but check it on the iPhone.
- [x] **Restore puts the script back in the Wallet** (checked in the Simulator, 9 Dec).

## Still to see on screen (Simulator is fine)
- [x] QR page: the **Prescription details** and **Archive** buttons (seen in the preview, 9 Dec).
- [ ] Details page with **5 or more repeats** at a large text size: do the Used / Not Used labels fit?
- [x] Details page: the **Collected / Remaining** repeat pictures (seen in the preview, 9 Dec).
- [ ] Black titles on **Profile** and **Coming soon** (**Archive** seen black, 9 Dec).
- [ ] Colour menu shows **5 colours** (no Red).
- [ ] **Alerts tab** (added 10 Dec): add a few test scripts (they include expiring today and Repeat Ready). Check the Urgent section is red, Other updates is teal, and tapping an alert / Mark all as read clears the dots.
- [ ] **Archive page:** swipe a card left. Is the Delete button **red** now (it was blue)? Does the message say "…deleted permanently? This action cannot be undone."?

## Questions for the team (answered 9 Dec)
- [x] **Card colours:** keep the colour the person picks, and remove red. Done.
- [x] **Ramanan:** Archive page fixes shared.
- [x] **Andrew:** told about the widget order and folder move.
- [x] **`QRScannerScreen`:** deleted. The `canOpenURL` warning is gone.
- Dropped for now: Archive page dark mode, the haptic bug after Face ID, and the old `AFPExperimentLabStudent` file headers.

## Tidy-up
- [ ] The iPhone 18 Pro Max Simulator still has camera access denied for Remedi (for testing). To undo: `xcrun simctl privacy booted reset camera com.hasnapriyazpersonalteam.Remedi`
