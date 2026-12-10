# Remedi Change Log

## 2026-12-03

### Fixed: expired scripts showed "Expires today"
- **File:** `Remedi/Remedi/ContentView.swift`, `WalletCardView.pillLabel`
- **Problem:** `daysLeft <= 0` also matched negative numbers, so a script that had already expired still said "Expires today".
- **Fix:** negative days now show **"Expired"**. Exactly 0 days still shows "Expires today".

### Changed: rewrote the badge logic with `else if`
- **File:** `Remedi/Remedi/ContentView.swift`, `WalletCardView.pillLabel`
- Swapped the stacked early-return `if`s in the `.critical` and `.high` cases for `if / else if / else` chains, so they're easier to read.
- Apart from the fix above, the app behaves exactly as before.

### Changed: a blank nickname now resets to the medicine name
- **File:** `Remedi/Remedi/ContentView.swift`, `WalletDetailSheet` edit-nickname alert
- **Problem:** saving a blank nickname did nothing and showed no message, so Save looked broken.
- **Fix:**
  - Saving a blank nickname now sets it to the medicine name, e.g. "Omeprazole".
  - The text field's placeholder now shows the medicine name instead of "Nickname", so users can see what a blank name will become.

### Fixed: nicknames made only of line breaks weren't treated as blank
- **File:** `Remedi/Remedi/ContentView.swift`, `WalletDetailSheet` Save button
- **Problem:** trimming used `.whitespaces`, which removes spaces and tabs but not line breaks, so a nickname of only line breaks was saved as-is.
- **Fix:** switched to `.whitespacesAndNewlines`. These nicknames now count as blank and reset to the medicine name. Line breaks at the start or end of a real nickname are also removed.

### Fixed: the Face ID permission message was missing
- **Where:** Remedi target build settings, `INFOPLIST_KEY_NSFaceIDUsageDescription`
- **Problem:** the app uses Face ID, but the message iOS shows when asking permission was empty. Apple requires this message.
- **Fix:** set it to "Remedi uses Face ID to keep your prescriptions private."

### Fixed: haptics played when closing the sheet
- **File:** `Remedi/Remedi/ContentView.swift`, `ScriptWalletFinalView`
- **Problem:** `.sensoryFeedback` fires on every value change, including going back to `nil`. Closing the sheet played both the "success" and "impact" haptics.
- **Fix:** added a condition (`newValue != nil`) to both, so they only fire when a card is selected or the sheet opens.

### Improved: VoiceOver support for the cards
- **File:** `Remedi/Remedi/ContentView.swift`
- **Problem:** cards used `.onTapGesture`, so VoiceOver didn't announce them as tappable, and it read each piece of text separately.
- **Fix:**
  - `WalletCardView`: added `.accessibilityElement(children: .combine)` so the card is read as one item.
  - `ScriptWalletFinalView`: added the `.isButton` trait, a hint that changes with the card's state ("Brings this script to the front." / "Verifies it's you, then shows the script details.") and an `.accessibilityAction`.
  - Moved the tap logic into a new `handleTap(on:)` function. Touch and VoiceOver both use it, so they always behave the same.

### Fixed: card order went stale after midnight
- **File:** `Remedi/Remedi/ContentView.swift`, `ScriptWalletFinalView`
- **Problem:** cards were sorted by urgency only once, when the app opened. If the app stayed open, or sat in the background, past midnight, the order and colours could be out of date.
- **Fix:** added a `.task` that listens for `UIApplication.significantTimeChangeNotification` and re-sorts the cards with a spring animation. iOS sends this at midnight, and when the app returns from the background if the day has changed. Updating `scripts` also redraws every card, so the colours and badges refresh too.
- Uses Swift's `async`/`await` (`for await`) instead of Combine.

### Copied all of the above into `ScriptWalletFinalView.swift`
- **File:** `Remedi/Remedi/ScriptWalletFinalView.swift`
- Applied the same changes made to `ContentView.swift`:
  - `pillLabel`: added the "Expired" label and switched to `if / else if / else`.
  - `WalletDetailSheet`: a blank nickname resets to the medicine name, the placeholder shows the medicine name, and trimming uses `.whitespacesAndNewlines`.
  - `ScriptWalletFinalView`: haptics only fire when something opens, not when it closes.
  - VoiceOver: `.accessibilityElement(children: .combine)` on the card, plus the `.isButton` trait, hint, and action on each card in the stack.
  - New `handleTap(on:)` function shared by touch and VoiceOver.
  - `.task` that re-sorts the cards when the day changes.
- The Face ID permission message is a target setting, so it already covered this file. Nothing to change.
- This file's own design was kept: the "Show QR Code" button, light pastel colours, and custom shadows.

### Changed: split `ScriptWalletFinalView.swift` into 6 files
- **Problem:** one ~420-line file did 5 different jobs, which made it hard to read and change.
- **New layout** (the app looks and behaves the same):
  - `Models/WalletScript.swift`: the prescription shape, `daysLeft`, sample data
  - `Models/WalletUrgency.swift`: the 5 colour groups, with all card colours and shadows
  - `Views/WalletCardView.swift`: one card
  - `Views/WalletDetailSheet.swift`: the QR page and nickname editing
  - `Views/ScriptWalletFinalView.swift`: the main stacked screen
  - `Helpers/WalletHelpers.swift`: shared animation, Face ID check, scroll effect
- `WalletCardView` and `WalletDetailSheet` now each have their own `#Preview`.

### Changed: simplified the code
- The spring animation was typed out 5 times. It's now one shared value, `Animation.wallet`.
- Removed `backgroundOpacity`, which was never used.
- The 3 shadow `switch` blocks and the button colours moved into `WalletUrgency` as short properties.
- `darkCard` compared two colours (`urgency.text == .white`). The code now checks `urgency == .critical` directly.
- Sample dates use `.daysFromNow(120)` instead of `Date().addingTimeInterval(60 * 60 * 24 * 120)`.
- The stack's layout numbers have names: `stackSpacing` (70), `selectedGap` (320), `belowSpacing` (60), `scrollRoom` (300).
- The scroll effect is now one line in the main screen, `.walletScrollEffect(...)`.
- The Face ID check is now `authenticateOwner(reason:)`, which returns true or false.

### Fixed: mock data could break the layout
- **Progress bar:** `progress` is kept between 0 and 1. Before, `repeatsLeft` greater than `repeatsTotal` made the bar stick out of the card, and negative refills gave it a negative width.
- **Scroll lag:** each card's trailing speed is capped at 50% of the scroll, and its distance at 100 points. Before, with 10 or more cards, back cards moved against your finger and could slide out of the scroll area. Nothing changes with 5 cards.
- **Long medicine names:** the medication line is limited to 2 lines so it can't push the bar out of the card.
- **Empty list:** `stackHeight` no longer goes below one card's height when there are 0 scripts.

### Changed: kept `ContentView.swift` as a switched-off draft
- Moved and renamed it to `Drafts/ContentView_Draft1.swift`.
- Wrapped all of its code in `#if false` … `#endif` so it can never clash with the live code, and added a note at the top explaining how to switch it back on.

### Changed: clearer names
- **Problem:** the names `ScriptWalletFinalView` and `WalletUrgency` didn't make it obvious what each file was for.
- **Fix:**
  - `ScriptWalletFinalView` → **`RemediParentView`** (file and type). `MyApp.swift` and the preview were updated to match.
  - `WalletUrgency` → **`CardStyle`** (file and type). Inside `WalletCardView`, the `urgency` property is now called `style`.
- Older changelog entries and the switched-off draft still use the old names.

### Changed: file names now hint at what's inside
- **Problem:** names like `WalletHelpers` and `MyApp` didn't say what each file contained.
- **Fix:** renamed the files, and the code names inside them to match:

| Old file | New file | Code name change |
|---|---|---|
| `MyApp.swift` | `RemediApp.swift` | `MyApp` → `RemediApp` |
| `Models/WalletScript.swift` | `Models/PrescriptionModel.swift` | `WalletScript` → `PrescriptionModel`, `sampleWalletScripts` → `samplePrescriptions` |
| `Views/WalletCardView.swift` | `Views/PrescriptionCardView.swift` | `WalletCardView` → `PrescriptionCardView` |
| `Views/WalletDetailSheet.swift` | `Views/PrescriptionQRSheet.swift` | `WalletDetailSheet` → `PrescriptionQRSheet` |
| `Helpers/WalletHelpers.swift` | `Helpers/SharedTools.swift` | none (it has no type of its own) |
| `Drafts/ContentView_Draft1.swift` | `Drafts/OldVersion_DoNotEdit.swift` | none (switched off) |

- `CardStyle.swift` and `RemediParentView.swift` kept their names.
- Smaller names like `script` and `scripts` were kept, since "script" is short for prescription.

### Changed: renamed 3 files again
| Old file | New file | Code name change |
|---|---|---|
| `Helpers/SharedTools.swift` | `Helpers/WalletHelpers.swift` | none (it has no type of its own) |
| `Views/PrescriptionCardView.swift` | `Views/CardView.swift` | `PrescriptionCardView` → `CardView` |
| `Views/PrescriptionQRSheet.swift` | `Views/QR+MoreInfo.swift` | `PrescriptionQRSheet` → `QRMoreInfoView` (Swift names can't contain `+`) |

### Changed: `QR+MoreInfo.swift` → `QRMoreInfoView.swift`
- The file name now matches the code name `QRMoreInfoView`, so searching for either one finds the other.

### Added: team guide
- **File:** `README.md` at the project root, next to this changelog.
- A short guide for the team: what the app does, what each file is for, the card colours, how to add test data, known limits, and team rules.
- **Keep it up to date** when files are added or renamed.

## 2026-12-04

### Added: the "add a script" flow from the Archive folder
- **Source:** 9 files copied from `~/Desktop/Archive/`. The Archive folder itself was not changed.
- **Where they went:**
  - `Views/Home/`: `RemediHomeView`, `RemediHomePage`, `RemediEmptyIllustration`, `RemediBottomBar`
  - `Views/AddScript/`: `RemediEnterTokenPage`, `RemediScriptFoundPage`, `RemediSuccessCheckView`
  - `Views/Help/`: `RemediEScriptHelpSheet`, `RemediTokenHelpSheet`
- Moved `RemediParentView`, `CardView` and `QRMoreInfoView` into a new `Views/Wallet/` folder.

### Changed: connected the new flow to the existing app
- **`RemediApp.swift`:** the app now opens on `RemediHomeView` instead of `RemediParentView`.
- **`RemediHomeView.swift`:**
  - The Archive files used a type called `Script` and a card called `ScriptCardView`, which don't exist in Remedi. Switched them to `PrescriptionModel` and the existing card stack.
  - Once a script is added, the screen shows `RemediParentView` (the card stack) instead of the Archive's simple list.
  - New scripts are sorted into wallet order, so they land in the right place in the stack.
  - The 3 made-up scripts in `makeMockScript()` now have `repeatsTotal` (equal to `repeatsLeft`, since a new script has all its repeats) and use `.daysFromNow(…)`.
  - The add animation uses the shared `.wallet` animation. It's the same spring that was typed out before.
- **`RemediParentView.swift`:**
  - **Problem:** it held its own copy of the list, so scripts added on the home screen would never show up.
  - **Fix:** it now takes the list from `RemediHomeView` (`@Binding var scripts`). Its own `NavigationStack` and "My Scripts" title were removed, because `RemediHomeView` already provides them. Two navigation stacks inside each other cause problems.
- **`RemediScriptFoundPage.swift`:** `Script` → `PrescriptionModel`, and the preview's script now has `repeatsTotal`.
- **`PrescriptionModel.swift`:** added `sortedForWallet()`. The same sorting rule was needed in 3 places, so it now lives in one.
- **Note:** the app now starts with no scripts, so the 5 sample cards no longer appear on launch. See "Adding test data" in `README.md` to bring them back.
- **Checked:** all 17 Swift files type-check with Swift 6 against the iOS 27 SDK, with 0 errors and 0 warnings. Xcode's own build tool wasn't responding, so this was done from the command line.
- Updated `README.md` with the new files, folders and steps.

### Changed: one shared crimson colour
- **Problem:** the crimson button colour was typed out in 7 places, in two slightly different shades: `0.67, 0.24, 0.35` in 5 places and `0.72, 0.20, 0.35` in 2.
- **Fix:** added `Color.remediCrimson` in `Helpers/WalletHelpers.swift` and pointed all 7 places to it. Kept the Figma shade (`0.67, 0.24, 0.35`).
- **Visible change:** the "Show QR Code" button on light cards (`CardStyle.swift`) and the empty-screen illustration (`RemediEmptyIllustration.swift`) are now very slightly darker, matching the other buttons.

### Changed: the Script Found page reuses `daysLeft`
- **File:** `Views/AddScript/RemediScriptFoundPage.swift`
- **Problem:** the page had its own copy of the days-until-expiry calculation, identical to `PrescriptionModel.daysLeft`. A future fix to one copy could miss the other.
- **Fix:** deleted the copy. The page now uses `script.daysLeft`. Nothing looks different.

### Fixed: nicknames made only of line breaks weren't treated as blank when adding
- **File:** `Views/Home/RemediHomeView.swift`, `addToWallet(_:)`
- **Problem:** trimming used `.whitespaces`, which doesn't remove line breaks. This is the same issue fixed earlier in the edit-nickname box.
- **Fix:** switched to `.whitespacesAndNewlines`. Adding and editing now follow the same rule.

### Removed: leftover test code
- **File:** `Views/Home/RemediHomeView.swift`
- Deleted the empty `.onAppear` and `.onDisappear` blocks, which only held commented-out test code. Confirmed with the teammate who wrote them.

- **Checked:** all 17 Swift files still type-check with Swift 6, with 0 errors and 0 warnings.

### Changed: cards are now arranged by their pill
- **Problem:** cards were sorted only by days until expiry. The team wants them arranged by the pill on each card.
- **New order**, from the back of the stack to the front: **Active → Repeat Ready → Expires soon → Expired**. Cards with the same pill are ordered by days left, soonest at the front.
- **New file:** `Models/PillStatus.swift`
  - `PillStatus`: the 4 pill types. Their numbers set the stack order.
  - `PrescriptionModel.pillStatus`: works out which pill a script gets. Same rules as before: red cards are Expired or Expires soon, orange cards are Repeat Ready (or Expires soon if no repeats are left), and all others are Active.
- **`Models/PrescriptionModel.swift`:** `sortedForWallet()` sorts by pill first, then by days left.
- **`Views/Wallet/CardView.swift`:** `pillLabel` now reads the pill type from `pillStatus` and only decides the words. Every pill shows the same text as before.
- **Where you'd notice:** an orange card with no repeats left ("Expires in 25 days") now sits in front of an orange "Repeat Ready" card, even if the Repeat Ready card has fewer days left. Before, it sat behind it.
- **Not changed:** card colours still come from days left (`CardStyle.swift`).
- **Checked:** all 18 Swift files type-check with Swift 6, with 0 errors. A test with 7 mixed scripts came out in the expected order.

### Changed: new pill rules
- **Decided by the team.** The pills no longer follow the card colours.

| Order | Pill | When |
|---|---|---|
| Front | Expired | Expiry date has passed |
| | Expiring today | Expires today (was "Expires today") |
| | Expires in X days | 1–13 days left, even if a repeat is ready (was 1–7 days) |
| | Repeat Ready | 14+ days left and `isRepeatReady` is true (was: orange card with repeats left) |
| Back | Active | Everything else, including scripts with no repeats or used-up repeats |

- **`Models/PrescriptionModel.swift`:** added `isRepeatReady` (true or false, false by default). The prescription data decides when a repeat is ready, instead of the app guessing from days left. Existing code that creates prescriptions doesn't need changing. The sample Metoprolol script is set to true so the pill can be tested.
- **`Models/PillStatus.swift`:** added the `expiringToday` pill and the new rules. The 14-day warning is one number, `expiryWarningDays`. The pill no longer depends on `CardStyle`.
- **`Views/Wallet/CardView.swift`:** added the "Expiring today" wording.
- **Not changed:** card colours still come from days left (red 7 days or fewer, orange 8–30), so the colour and the pill can differ. For example, a card with 10 days left is orange but says "Expires in 10 days".
- **Checked:** all 18 Swift files type-check with Swift 6, with 0 errors. A test of 9 scripts covering every rule and edge case (13 vs 14 days, repeats used up, Repeat Ready inside 14 days) came out as expected.
- Added a "Pills and card order" section to `README.md`.

### Changed: card colours no longer depend on expiry
- **Decided by the team:** keep the 5 colours, but each card's colour should be fixed rather than worked out from days left. A colour picker may come later.
- **`Models/PrescriptionModel.swift`:** added `cardColour` (lavender by default). The 5 sample scripts are set to the colours they had before, so testing looks the same.
- **`Models/CardStyle.swift`:**
  - Removed `init(daysLeft:)`, the rule that picked a colour from days left.
  - Renamed the colours from urgency names to colour names: `critical` → `red`, `high` → `orange`, `medium` → `mint`, `low` → `lightGreen`, `minimal` → `lavender`.
  - Red cards keep their white text, white button and stronger shadow.
- **`Views/Wallet/CardView.swift`:** the card now uses `script.cardColour`.
- **Effect:** colours stay the same as time passes, and new scripts added through the token flow are lavender. Colours no longer have any link to the pills or the card order.
- **`README.md`:** replaced the old "days until expiry" colour table (marked `tbr`) with a short note about fixed colours.
- **Checked:** all 18 Swift files type-check with Swift 6, with 0 errors. A test confirmed that two scripts with the same expiry can have different colours.

### Added: card colour picker
- **`Views/Wallet/QRMoreInfoView.swift`:** a 🎨 palette button next to the Edit nickname pencil. It opens a menu of the 5 colours with a tick next to the current one.
  - Picking a colour changes the card at the top of the QR page straight away, and the same card in the wallet stack, because the page edits the original script.
- **`Models/CardStyle.swift`:** added `CaseIterable`, so the picker can list all 5 colours, and `name` ("Red", "Orange", "Mint", "Light green", "Lavender") for the menu.
- **Limit:** like nicknames, colour changes are lost when the app closes.
- **Checked:** all 18 Swift files type-check with Swift 6, with 0 errors. Not yet tried in the Simulator.

### Fixed: colour and nickname changes didn't show until the QR page was closed
- **Found by:** testing the colour picker in the app.
- **Problem:** `RemediHomeView.swift` (from the Archive) told Swift that two prescriptions are equal whenever their IDs match. SwiftUI uses that check to decide whether a card needs redrawing. A recoloured or renamed card still had the same ID, so SwiftUI thought nothing had changed and skipped the redraw. It only redrew after the page closed, because the card stopped being "selected".
- **Fix:**
  - Deleted the ID-only comparison (4 lines) from `Views/Home/RemediHomeView.swift`.
  - Added `Hashable` to `PrescriptionModel` itself in `Models/PrescriptionModel.swift`, so Swift compares every field.
- **Checked:** all 18 Swift files type-check with Swift 6, with 0 errors. A test confirmed that a colour change and a nickname change now each count as "different". Needs checking in the Simulator.

### Added: colour picker on the "Script found" page
- **New file, `Views/Wallet/CardColourMenu.swift`:** the 🎨 colour menu, moved into its own file so the QR page and the Script Found page share one copy.
- **`Views/AddScript/RemediScriptFoundPage.swift`:**
  - Added the 🎨 button at the top right.
  - **Decided by the team:** the card previews the picked colour, starting at lavender, so you see exactly what will be added. Before, it was always red.
  - On light colours, the text, input boxes and bar switch from white to black so they stay readable. On red they stay white.
  - The red preview now uses the wallet's red card colour. It's very slightly brighter than the page's old red, so the preview matches the card that gets added.
  - The colour change fades in smoothly with the shared `.wallet` animation.
- **`Views/Home/RemediHomeView.swift`:** remembers the picked colour (`cardColour`), resets it for each new script (to the script's own colour, lavender by default), and gives it to the card when you tap Add to Wallet.
- **`Views/Wallet/QRMoreInfoView.swift`:** now uses the shared `CardColourMenu`. It works the same as before.
- **Checked:** all 19 Swift files type-check with Swift 6, with 0 errors. Not yet seen in the Simulator. Xcode's preview tool wasn't responding.

## 2026-12-07

### Fixed: build error on the Enter Token page callback
- **File:** `Views/Home/RemediHomeView.swift`, the `.enterToken` navigation destination
- **Problem:** `showFoundScript` now takes a `String` (the QR scanner passes in the scanned value). It was also handed to `onAddScript`, which takes no input (`() -> Void`), so the app didn't build.
- **Fix:** `onAddScript` now uses `{ showFoundScript(tokenText) }`, which passes along the typed token. `onScanQR` still passes the scanned value straight through.

### Added: scanning an eScript QR code reads its JSON
- **Decided by the team:** the QR code holds the eScript JSON itself (`remedi.escript.v1`). There are no bundled JSON files.
- **`Models/PrescriptionModel.swift`:**
  - New `EScript` type that matches the JSON's names and nesting: token ID, medication (name, form, strength, dosage instructions, quantity), repeats, patient, prescriber, clinic, and the prescribed, last dispensed and expiry dates.
  - Dates like `"2027-09-15"` are read as midnight in the phone's time zone, so `daysLeft` works the same as before.
  - The fields the screens show (medication name and strength, repeats, prescriber, expiry date) are required. A QR code without them is rejected. The other fields are optional.
  - `PrescriptionModel` has a new `eScript` property that keeps all of the JSON so other screens can use it later. It's `nil` for sample and mock scripts.
  - New `PrescriptionModel(eScript:)` fills in the existing fields: `medication` ← `medication.name`, `dosage` ← `medication.strength`, `doctor` ← `prescriber.name`, `repeatsLeft`/`repeatsTotal` ← `repeats`, `expiry` ← `expiryDate`.
- **`Views/Home/RemediHomeView.swift`:**
  - Scanning now decodes the JSON (`showScannedScript`) instead of picking a random mock script.
  - If the scan isn't a compatible eScript, an alert says "Couldn't read this QR code".
  - Typing a token still uses `makeMockScript()` for now.
- **`Views/AddScript/RemediScriptFoundPage.swift`:** "Prescribed date" shows the real date from the JSON. Scripts without one still show 12 months before expiry.
- **Nothing else looks different:** labels and layout are unchanged, and only the values come from the scan. For example, the card title reads "Estradiol 50 mcg/24 hr".
- **Checked:** the project builds. The sample JSON decoded with every field correct, and plain text and unrelated JSON were both rejected. Not yet tried with a real QR code in the app.

### Added: `repeatReady` in the eScript JSON
- **File:** `Models/PrescriptionModel.swift`
- `EScript` has a new optional top-level key, `"repeatReady": true/false`. `PrescriptionModel(eScript:)` copies it into `isRepeatReady`, which drives the "Repeat Ready" pill.
- If the key is missing, it's treated as `false`, so existing QR codes still scan.
- **Checked:** missing → `false` (Active pill), `false` → `false` (Active), `true` → `true` (Repeat Ready pill).

### Merged: 4 of Andrew's changes (from `REMEDI_ANDREW` / `CHANGELOG_Andrew.md`)
- **Source:** compared every file in `~/Desktop/REMEDI_ANDREW` with this project. Brought over his changes 1–4 below, with approval. Nothing on our side was removed: QR scanning, the shared crimson colour and everything else stays.
- **1. Pill colours follow the pill, not the card** (`Views/Wallet/CardView.swift`)
  - **Decided by the team:** the pill depends only on days until expiry and whether a repeat is ready. The card colour plays no part.
  - New `pillFill` and `pillTextColour` in `CardView`: red for Expired / Expiring today / Expires in X days, yellow for Repeat Ready, green for Active.
  - Before, the pill took its colours from the card (`style.pillFill` / `style.pillText`), so the same pill looked different on different cards.
  - `pillFill` and `pillText` in `CardStyle.swift` are now unused. They were left in place.
- **2. Cards slide in when added** (`Views/Wallet/RemediParentView.swift`)
  - Each card has `.transition(.move(edge: .bottom).combined(with: .opacity))`.
  - The stack has `.animation(.wallet, value: scripts.map(\.id))`, so the other cards glide to their new places.
- **3. The wallet stack is always on screen** (`Views/Home/RemediHomeView.swift`)
  - `RemediParentView` is always there, and the empty "Add your first script" page sits on top of it and fades out when the first script arrives. Before, the two swapped instantly, so the first card couldn't animate in.
- **4. New order when adding a card** (`Views/Home/RemediHomeView.swift`, `addToWallet`)
  - Before: tick → card added → back to the wallet, so the card arrived while the page was still covering it.
  - Now: tick (1.4 seconds) → back to the wallet → wait 0.5 seconds → the card slides in, so you can see it arrive.
- **Not brought over:** his older copies of the home, token, illustration and help screens. Ours are newer.
- **Checked:** the project builds in Xcode with no errors. One existing warning in `QRReaderView.swift` (`canOpenURL` is deprecated in iOS 27) is unrelated to this merge. Not yet tried in the Simulator.

### Merged: Andrew's changes 5 and 6
- **5. Better test data for typed tokens** (`Views/Home/RemediHomeView.swift`, `makeMockScript`)
  - **Problem:** typing a token picked 1 of 3 test scripts at random. All 3 came out "Active", so the other pills never appeared, and the same script could repeat.
  - **Fix:** it now cycles through 5 scripts in order (`mockIndex`), then starts again: Omeprazole (Expiring today), Atorvastatin (Repeat Ready), Amoxicillin (Expires in 5 days, no repeats), Ventolin (Active), Metformin (Active).
  - **Different from Andrew's version:** all 5 start lavender instead of each having its own colour, so nobody mistakes the card colour for meaning something about the pill. The function still takes the typed token (`makeMockScript(_:)`), because our Enter Token page passes it in.
  - Scanning a QR code is unchanged and still reads the real eScript.
- **6. Plain ➕ add button** (`Views/Home/RemediBottomBar.swift`)
  - The round add button uses `plus` instead of `rectangle.badge.plus`.
  - Added the VoiceOver label "Add a script". Andrew's changelog listed it, but it was missing from his code.
- **Checked:** the project builds in Xcode with no errors. A test confirmed the 5 scripts give Expiring today → Repeat Ready → Expires in 5 days → Active → Active, all lavender, then start again.

### Removed on purpose: help pictures and the token footnote
- **Decided by the team.** These were removed earlier on our side and aren't wanted. Andrew's copies still have them, so **don't bring them back when merging his files**:
  - `Views/Help/RemediEScriptHelpSheet.swift`: the pretend "message from your doctor" picture (`messageMock`).
  - `Views/Help/RemediTokenHelpSheet.swift`: the pretend eScript picture with the token ID highlighted (`eScriptMock`).
  - `Views/AddScript/RemediEnterTokenPage.swift`: the line "You'll find it in the SMS or email from your doctor." under the Token ID box.
- They were briefly put back by mistake during the merge, then removed again, so all 3 files are back to how they were.
- **Checked:** the project builds in Xcode with no errors.

### Changed: stronger card-tap haptic, and the tick only buzzes once
- **`Views/Wallet/RemediParentView.swift`:** tapping a card to bring it forward now uses `.impact(weight: .heavy)` instead of `.medium`. This is iOS's strongest tap.
- **`Views/Home/RemediHomeView.swift`:**
  - **Problem:** the green tick's `.success` haptic fired on every change to `showSuccess`, so it buzzed when the tick appeared and again when it disappeared.
  - **Fix:** added a condition so it only fires when the tick appears. This matches the other haptics.
- **Not changed:** both `.success` haptics (QR page opening, tick appearing). iOS plays these as a fixed pattern, so their strength can't be raised.
- **Checked:** the project builds in Xcode with no errors. Haptics can only be felt on a real iPhone, not in the Simulator.

### TEMPORARY: haptic test logging (remove when the bug is fixed)
- **Why:** after opening one script with Face ID, closing it and opening the next, a haptic doesn't play. The logging shows whether the code asked for the haptic, and whether the app was active at that moment (iOS drops haptics when it isn't).
- **`Helpers/WalletHelpers.swift`:** new `hapticTestLog(_:)` prints `🧪 HAPTIC TEST [time] app: active / NOT ACTIVE | message` to Xcode's console.
- **`Views/Wallet/RemediParentView.swift`:** logs card taps, when Face ID finishes, when the QR page closes, and each time the two haptics are asked to play. Every added line is marked `// TEMPORARY`.
- **To remove:** delete `hapticTestLog` from `WalletHelpers.swift` and every line marked `// TEMPORARY` in `RemediParentView.swift`. The two haptic conditions go back to `newValue != nil`.

### Removed: haptic test logging. Recorded the haptic bug instead.
- **Test result** (real iPhone): every haptic is triggered by the code, but iOS drops the ones that play while the app isn't active. After Face ID, the app stays not active for about 2–4 seconds:
  - The QR-page "success" haptic is always triggered during that time, so it never plays, not even for the first script.
  - A card tap within those seconds (e.g. opening the next script straight after closing one) also has no haptic.
  - Tapping too quickly after closing the QR page was ruled out as a cause.
- **Not fixed, by team decision** (other work comes first). The cause and suggested fix are under "Good to know" in `README.md`.
- **Removed:** `hapticTestLog` from `Helpers/WalletHelpers.swift`, and every `// TEMPORARY` line from `Views/Wallet/RemediParentView.swift`. The haptics work exactly as before the test.

### Docs: README updated for typed tokens and QR scanning
- **`README.md`:** "Good to know" said any token or tapping Scan QR code gave a random made-up script. It now says that typed tokens give the 5 test scripts in order, and that scanning reads the real eScript (with an alert if it can't). "Adding test data" now describes the 5 test scripts.

### Docs: README brought fully up to date
- **`README.md`**, documentation only, no code changed:
  - **Intro:** the pill (not the colour) shows how soon a script expires. Added the colour picker, the tick and the card sliding in to the steps.
  - **File table:** added `PillStatus.swift`, `QRReaderView.swift` and `ViewfinderOverlay.swift`. Fixed `CardStyle.swift` (5 colour options, not based on days left) and `RemediHomeView.swift` (the stack is always there, with the empty screen on top). Mentioned `EScript` in `PrescriptionModel.swift`, and `remediCrimson` in `WalletHelpers.swift`.
  - **Flagged:** `ViewfinderOverlay.swift` is entirely commented out. The working viewfinder is in `QRReaderView.swift`.
  - **Good to know:** added that notes aren't saved to the card yet, that the camera scanner needs a real iPhone, and the `canOpenURL` build warning. Merged the "lost when the app closes" lines.
  - **Team rules:** added "keep this README up to date".

### Changed: the placeholder QR codes now show the `QRCode_Sarah` image
- **Asset:** `QRCode_Sarah` in `Assets.xcassets` (added by the team).
- **`Views/Wallet/QRMoreInfoView.swift`:** the "Show this to your pharmacist" QR code now uses the image instead of the `qrcode` icon.
  - Added a white rounded background with a 12-point border. The image has almost no white space around the code, and scanners need some to find it. It also keeps the code readable in dark mode, where the page is black.
- **`Views/AddScript/RemediScriptFoundPage.swift`:** the QR code on the "Script found" card now uses the image. It already had a white background. Removed `.foregroundStyle(.black)`, which only applied to the old icon.
- Both have the VoiceOver label "QR code for this script".
- **Decided by the team:** every script shows the same sample QR code for now.
- **Checked:** the project builds in Xcode with no errors. The Script Found preview shows the QR code correctly. The QR page preview timed out, so check it in the Simulator.

### Connected the teammate's Profile, Archive and Information pages to the app
- **Source:** `Archive/ProfilePage.swift`, `Archive/ArchivePage.swift`, `Archive/InformationPage.swift` (by a teammate). They built but nothing opened them, and they used typed-in data.
- **Decided by the team:** connect them with as few changes as possible to the existing files, and keep the teammate's designs.

**1. The Profile tab opens the Profile page**
- `Views/Home/RemediBottomBar.swift`: new `RemediTab` (wallet, alert, profile). The bar now takes `selection`, so Wallet and Profile switch screens. Alert has no page yet, so it does nothing. Added the VoiceOver "selected" trait to the current tab.
- `Views/Home/RemediHomeView.swift`: shows the wallet or `ProfilePage` depending on the tab. Adding a script from the Profile tab switches back to Wallet afterwards.
- `RemediAddStep` is renamed `RemediRoute`, with two new pages: `.archive` and `.comingSoon(title)`.
- `Archive/ProfilePage.swift`:
  - Removed its own `NavigationStack`, so it uses the home screen's. Two stacks inside each other cause problems.
  - Its rows now use `NavigationLink(value: RemediRoute…)`.
  - The "Coming soon" page is now a small reusable view, `ComingSoonPage`.

**2. "More info" on the QR page opens the Information page**
- `Views/Wallet/QRMoreInfoView.swift`: added a **More info** button, which pushes `InformationPage` inside the QR page. It's behind Face ID, which suits the patient details.
- **Archive** on the Information page closes the QR page, then moves the script to the archive.
  - `Views/Wallet/RemediParentView.swift`: new `onArchive`, and `archiveAfterClose` waits until the page has closed. Removing the script while its page is open would crash.

**3. The pages use the real `PrescriptionModel`**
- `Models/PrescriptionModel.swift`:
  - New `notes`, `addedDate` and `archivedDate` (all with defaults, so existing code is unchanged).
  - New `prescribedDate`, moved from `RemediScriptFoundPage.swift` so the rule lives in one place.
- `Archive/ArchivePage.swift`:
  - Removed the separate `ArchivedPrescription` type and its sample data.
  - Takes the real archived scripts (`@Binding`) and an `onRestore` action.
  - The row text is worked out from real dates: "Medicine · Expired/Expires date", and "Today / Yesterday / X days ago" since archiving.
- `Archive/InformationPage.swift`:
  - Shows the opened script: nickname, "medicine dosage", the real pill, repeats, notes, prescribed and expiry dates, dosage, prescriber and added date.
  - Patient, clinic and last dispensed come from a scanned eScript, or show "Not provided".
  - A blank nickname now resets to the medicine name, like the rest of the app.
  - The repeats bar can't break on 0 repeats.
  - Shows only Archive (restoring happens on the Archive page).
- `Views/Home/RemediHomeView.swift`: holds `archivedScripts`. `archive(_:)` moves a script out of the wallet (newest first), and `restore(_:)` sorts scripts back into the wallet. Notes typed on "Script found" are now saved, and `addedDate` is set when a script is added.
- **New file, `Views/Wallet/PillView.swift`:** the pill code, moved out of `CardView.swift` so the card and the Information page show the same pill. Cards look the same.

**4. One tab bar and one crimson**
- Removed the 3 copies of the tab bar from the teammate's pages. Only `RemediBottomBar` is left. It shows on the Wallet and Profile tabs, and pushed pages don't show it, the same as the add-script pages.
- The teammate's `accent` (0.77, 0.08, 0.30) now uses `Color.remediCrimson` in all 3 files.

**Problems this also fixed** (from the review of the teammate's files)
- Restored scripts now go back to the wallet. Before, they went into an unused list and disappeared.
- The "Atorvastatin 500g" typo is gone, because the page shows real data.
- "X days ago" and expiry dates update by themselves.
- Notes and archiving are kept on the script while the app is open.

**Not changed**
- Icon-only buttons on the teammate's pages still have no VoiceOver labels.
- The tab label text size is still fixed.
- The pages use fixed light colours, so there's no dark mode yet.
- The folder is still called `Archive`.
- Nothing is saved after the app closes.

- **Checked:** the project builds in Xcode with no errors and no new warnings. Previews of the Profile, Archive and Information pages show real data correctly. Not yet tried end to end in the Simulator.

## 2026-12-08

### Merged: a teammate's Figma UI update (from `Remedi_Updated 3.zip` / their `CHANGELOG_2026-12-08.md`)
- **Source:** compared every file in the zip with this project. Their copy started from our latest version, so there were no clashing edits. Took their version of every changed file, with approval.
- **New files:**
  - `Views/Wallet/PrescriptionListView.swift`: the list view. The top-right button on My Scripts switches between the card stack and a list grouped by Expired, Expiring Soon, Repeat ready and Active. Tapping a row goes straight to Face ID, then the QR page.
  - `Views/Wallet/RepeatProgressBar.swift`: the repeats bar, with one segment per repeat. Used on the cards and the "Script found" page.
  - `Views/Home/RemediBackground.swift`: the peach glow background used on most screens.
  - `Views/Wallet/ArchiveScriptButton.swift`: the Archive button (an image) with the "Archive prescription?" confirmation.
  - About 50 colours and 7 images in `Assets.xcassets` (Figma palette, archive button, repeat icons, empty-wallet picture).
- **Changed behaviour:**
  - **Native iPhone tab bar** (`Views/Home/RemediHomeView.swift`): Wallet, Alerts, Profile and a ➕ tab replace our custom `RemediBottomBar`. ➕ now opens Enter Token. Alerts shows "Coming soon". The tab bar is hidden on "Script found".
  - **Archive moved** from the Information page to the QR page (`QRMoreInfoView.swift`). `InformationPage` no longer takes `onArchive`.
  - **Removed the stack button** next to the list button. Decided at today's feedback: the app already arranges the cards by status.
  - `RemediParentView.swift` switches between stack and list, and ignores a second tap while Face ID is already open.
  - The Information page shows repeats as pictures (collected / remaining) and has a share button for the token ID.
  - Pills: two sizes, Repeat Ready is now blue, Active is solid green, expiry pills are outlined, and a new "Archived" pill.
- **Changed look:**
  - Teal buttons instead of crimson. `Color.remediCrimson` keeps its name but is now teal.
  - Card colours are coral, peach, yellow, lime, blue and lavender. New scripts start **peach**. All cards use dark text.
  - Cards are shorter (185, or 250 when selected). New fonts and spacing to match Figma.
  - The drawn empty-wallet folder is now an image (`remedi-logo-dashed`).
  - Every other screen only got the new colours and background.
- **Not brought over:**
  - Their project settings (bundle ID `com.wendy` and their Apple team), so the app still signs and runs on our phones.
  - `Assets.xcassets.zip`, an exact duplicate of the asset folder.
- **Known gaps (not fixed):** the "Link ASL" button on Enter Token is missing. The new colours have no dark mode version. In `CardStyle`, the case names no longer match the colours (`.orange` is peach, `.mint` is yellow, `.red` is coral, `.lightGreen` is lime).
- **Backup:** `~/Desktop/Remedi_Updated_backup_2026-12-08.zip` is the project as it was before the merge.
- **Checked:** the project builds in Xcode with no errors. The only warning is the existing `canOpenURL` one in `QRReaderView.swift`. Not yet tried in the Simulator.

### Changed: tidied the folders
- **Moved** `InformationPage.swift` from `Archive/` to `Views/Wallet/`. It's the "More info" page opened from a wallet card's QR page.
- **Renamed** the `Archive/` folder to `Views/Profile/`. It now only holds `ProfilePage.swift` and `ArchivePage.swift`, both Profile tab pages, and sits with the other screen folders.
- **Moved** `RemediBottomBar.swift` to `Drafts/` and switched it off in the project (like `OldVersion_DoNotEdit.swift`). Nothing used it after the native tab bar replaced it.
- **One changelog each:** deleted `CHANGELOG_Andrew.md` and the teammate's `CHANGELOG_2026-12-08.md` from this project. Everyone keeps and shares their own changelog; this one is mine. Copies are in the backup zip and the teammate's zip.
- **`README.md`:** updated the file table and the team rules for the new folders and the changelog rule.
- **`Views/Home/RemediHomeView.swift`:** two comments now point to `Views/Profile/` instead of `Archive/`. No code changed.
- **Checked:** the project builds in Xcode with no errors. Every moved file compiles from its new folder, and `RemediBottomBar.swift` is no longer built.

### Changed: new `Views/Shared` folder, and deleted `ViewfinderOverlay.swift`
- **New folder `Views/Shared`** for small pieces used on more than one screen, so they don't sit in one screen's folder:
  - `RemediBackground.swift` (from `Views/Home`): the peach glow background, used on 12 screens.
  - `PillView.swift` (from `Views/Wallet`): the status pill, used on the cards, the list and the information page.
  - `RepeatProgressBar.swift` (from `Views/Wallet`): the repeats bar, used on the cards and "Script found".
  - `CardColourMenu.swift` (from `Views/Wallet`): the 🎨 colour menu, used on the QR page and "Script found".
- **Deleted `Views/AddScript/ViewfinderOverlay.swift`.** It was entirely commented out because it was an exact copy of the `ViewfinderOverlay` at the bottom of `QRReaderView.swift`, which is the one the scanner uses. Swift doesn't allow two with the same name, so this copy could never be switched on. The scanner is unchanged.
- **`README.md`:** added the `Views/Shared` section, removed the `ViewfinderOverlay.swift` row, and added `Views/Shared` to the folder rule.
- **Checked:** the project builds in Xcode with no errors. All 4 moved files compile from `Views/Shared`. No code inside any file changed.

## 2026-12-09

### Changed: renamed the QR page and the details page
- **Why:** `QRMoreInfoView` sounded like the "more info" page, but it's the QR page that *has* the More info button. The real "more info" page was `InformationPage`. The new names say what each page is.
- `Views/Wallet/QRMoreInfoView.swift` → **`Views/Wallet/QRCodePage.swift`** (`struct QRCodePage`): the QR code page that opens after Face ID.
- `Views/Wallet/InformationPage.swift` → **`Views/Wallet/ScriptDetailsPage.swift`** (`struct ScriptDetailsPage`): the full details page opened with "More info".
- **Updated the places that use them:** `RemediParentView.swift` (opens the QR page), `QRCodePage.swift` (opens the details page, plus a comment and its preview), `ScriptDetailsPage.swift` (its preview), and `README.md` (file table and "Good to know").
- Nothing else changed. Both pages look and work exactly the same.
- **Checked:** the project builds in Xcode with no errors.

### Merged: Andrew's home screen widget (from `Remedi_Updated 4`)
- **Source:** Andrew's copy started from the Dec 7 version, so I compared it against that version (the backup zip) to find only his changes. His `CHANGELOG_Andrew.md` wasn't updated, so the list below comes from his code.
- **Backup first:** `~/Desktop/Remedi_backup_2026-12-09_before_widget.zip`.
- **What the widget does:** shows the scripts on the home screen or lock screen (small, medium, large, lock screen), most urgent first. It only shows the nickname, pill, repeats and colour, never the medicine, doctor or QR code, because widgets can be seen without Face ID. Tapping a script opens the app on that card and asks for Face ID. It refreshes just after midnight.
- **Added (his files):**
  - New folder `RemediWidget/` (its own target, `RemediWidgetExtension`): `RemediWidgetBundle.swift`, `RemediWidget.swift`, `RemediWidgetViews.swift`, `ScriptSnapshot.swift`, `ScriptSnapshot+Model.swift`, `Info.plist`, `Assets.xcassets`, `RemediWidget.entitlements`.
  - `Remedi/Helpers/Palette.swift`: every design colour by name. Shared with the widget.
  - `Remedi/Info.plist` (the `remedi://` link) and `Remedi/Remedi.entitlements` (the App Group).
- **Connected to the app** (his changes, fitted to the new tab bar):
  - `Views/Home/RemediHomeView.swift`: sends the scripts to the widget whenever the wallet changes. A widget link switches to the Wallet tab, closes any add-script pages or help sheet, and passes the card on. **Different from Andrew's version:** it also syncs when the app opens (`initial: true`). Scripts aren't saved yet, so without this the widget kept showing scripts the app no longer had.
  - `Views/Wallet/RemediParentView.swift`: new `pendingCardID` and `openFromWidget`, which lift the card, wait 0.6 s, then ask for Face ID like a normal tap.
- **Changed from Andrew's version:**
  - **Our IDs:** App Group `group.com.hasnapriyazpersonalteam.remedi`, widget ID `com.hasnapriyazpersonalteam.Remedi.RemediWidget`. His were `com.andrew…`.
  - **Current colour rule:** the widget cards use the colour the person picked (`ScriptSnapshot.cardBackground`). His version made expiring cards coral and Repeat Ready cards peach. **The team still has to decide on this.**
  - **Widget pills** use the same colours as the app's `PillView` (outlined for expiring, blue for Repeat Ready, green for Active). His used the old light red, yellow and green.
  - A script with an unreadable colour falls back to peach (our default), not lavender.
  - The widget uses our existing `Assets.xcassets` colours instead of his `Palette.xcassets`, which was an exact duplicate.
- **Not brought over:**
  - `Palette.xcassets` (duplicate colours), the widget's own `AccentColor` (would clash with ours), and the empty bridging header (unused template file).
  - His `CardStyle.swift` (4 colours), `CardView.swift` and `PrescriptionModel+Card.swift`: these are his colour rule, waiting on the team.
  - His `RemediScriptFoundPage.swift` change. It also had a bug: `background(...)` was missing its dot, so the "Script found" card lost its colour and shadow.
  - His project settings (his team and bundle ID).
- **Checked:**
  - The project builds for the iPhone Simulator from the command line (`xcodebuild`) with no errors, for both the app and the widget. The only warning is the existing `canOpenURL` one.
  - The built app contains the widget, registers the `remedi://` link and uses our widget ID.
  - Xcode's own Build button couldn't be used, because the open Xcode window still pointed at the old `Remedi_Updated` folder after it was renamed to `Remedi`.

### Fixed: build broke after moving the widget folder
- **Where:** `RemediWidgetExtension` target build settings
- **Problem:** the `RemediWidget` folder was moved into `Remedi/Views/`. Xcode updated the file memberships but not two build settings, so the build failed with "RemediWidget.entitlements could not be opened".
- **Fix:** `CODE_SIGN_ENTITLEMENTS` → `Remedi/Views/RemediWidget/RemediWidget.entitlements`, and `INFOPLIST_FILE` → `Remedi/Views/RemediWidget/Info.plist`.

### Fixed: the camera could switch back on after leaving the scanner
- **File:** `Views/AddScript/QRReaderView.swift`, `ScannerUIView.didMoveToSuperview`
- **Problem:** this runs when the scanner appears *and* when it's removed. On removal it set up and started a brand-new camera session. The camera was also never stopped if you went back without scanning.
- **Fix:** it starts the camera only when the scanner is shown (and only once), and stops it when the scanner is removed.

### Fixed: one QR code could be read twice
- **File:** `Views/AddScript/QRReaderView.swift`, `ScannerUIView.metadataOutput`
- **Problem:** the camera can report the same code again before it finishes stopping, which could open the "Script found" page twice.
- **Fix:** new `hasScanned` flag. Only the first code is used.

### Fixed: the widget listed cards in a different order from the wallet
- **Files:** `Views/RemediWidget/RemediWidget.swift` (`mostUrgentFirst`), `Views/RemediWidget/ScriptSnapshot.swift` (`WidgetPill`)
- **Problem:** the widget sorted only by days left, so Repeat Ready didn't come before Active like it does in the wallet. E.g. Repeat Ready (40 days) sat below Active (20 days).
- **Fix:** `WidgetPill` now has an order (most urgent first). The widget sorts by pill, then by fewest days left, matching `sortedForWallet()`.

### Changed: README
- Widget folder is now `Views/RemediWidget`, added to the folder rule, and a note on the two build settings to update if it moves again.
- Widget order and the `QRReaderView.swift` row describe the fixes above.

**Checked:**
- The project builds in Xcode with no errors, for both the app and the widget. The only warning is the existing `canOpenURL` one.
- Ran 7 test scripts (one of each pill, plus two Active and two Expires soon) through the app and widget sorting. Both gave: Expired → Expiring today → Expires 5d → Expires 9d → Repeat Ready 40d → Active 20d → Active 60d.
- The scanner fixes need a real iPhone to try, since the Simulator has no camera.

### Changed: small cleanups (nothing the app does has changed)
- **`Views/Home/RemediHomeView.swift`, `makeMockScript`:** removed `print("=>\(value)")`. It only printed the typed token to Xcode's console for debugging. The other `print` in `showScannedScript` (why a QR code couldn't be read) is kept.
- **`Views/AddScript/RemediEnterTokenPage.swift`, Scan QR code button:** removed the switched-off line `// onScanQR()`. It was left over from before the scanner opened on this page. The working line `showQRScanner = true` is unchanged.
- **`Models/CardStyle.swift`:** deleted `pillFill` and `pillText`, the old rule where the pill took its colour from the card. Nothing used them since the team decided pills follow their status (`PillView`). Updated the comment at the top to match.
  - **Nothing lost:** the six `LegacyPill…` colours are still in `Assets.xcassets` and `Palette.swift` (e.g. `Palette.legacyPillRed`), and the old version is still in `Drafts/OldVersion_DoNotEdit.swift`, which isn't built.
- **`Helpers/Palette.swift`:** the top comment pointed at `Palette.xcassets`, which doesn't exist in this project. It now says the colours live in the app's `Assets.xcassets`, which must be ticked for both targets. Comment only.
- **Not changed:** `QRScannerScreen` in `QRReaderView.swift` is kept for now, because its camera permission handling is worth keeping. The real scanner doesn't have it yet.

**Checked:**
- Searched the whole project before deleting: `pillFill` / `pillText` were only used in `Drafts/OldVersion_DoNotEdit.swift`, which has its own copies and isn't built.
- Built from the command line (`xcodebuild`): the app and the widget both build with no errors. The widget was also built on its own, since `CardStyle.swift` and `Palette.swift` are shared with it. The only warning is the existing `canOpenURL` one.
- Re-read every edited line afterwards.

### Added: "Camera Access Required" message when camera access is off
- **Problem:** if camera access was denied, **Scan QR code** showed the scanning frame with no camera behind it and no explanation. The only "Camera Access Required" message was in `QRScannerScreen`, which the app never opens.
- **`Views/AddScript/QRReaderView.swift`:** moved that message out of `QRScannerScreen` into a shared `CameraAccessDeniedView`, so both can use it. It keeps the camera-slash icon, the title and the **Open Settings** button (opens Remedi's page in Settings), and is now teal like the rest of the add-script pages.
  - New wording: "Remedi needs your camera to scan your eScript's QR code. To turn it on, tap Open Settings, then turn on Camera." (Was: "Please enable camera access in Settings to scan QR codes and barcodes.") `QRScannerScreen` shows the new wording too.
  - Optional **Not now** button, which closes the message.
- **`Views/AddScript/RemediEnterTokenPage.swift`:** **Scan QR code** now calls `openScanner()`. The first time, it asks for camera access and waits for the answer. If access is allowed, the scanner opens as before. If not, the page shows `CameraAccessDeniedView`; **Not now** closes it and goes back to typing the token.

### Fixed: wording in two messages
- **`Views/Home/RemediHomeView.swift`, wrong QR code alert:** "Check you're scanning your eScript and try again." → "Check that you're scanning your eScript and try again."
- **Remedi target build setting `INFOPLIST_KEY_NSCameraUsageDescription`** (the message iOS shows when asking for the camera): "Remedi accesses camera to scan QR codes for escript" → "Remedi accesses camera to scan QR codes for eScripts".

### Changed: README
- `RemediEnterTokenPage.swift` and `QRReaderView.swift` rows describe the camera access message, and mention `QRScannerScreen`.
- "Good to know" explains the camera access message and how to test it in the Simulator.

**Checked:**
- Built for the iPhone 18 Pro Max Simulator from the command line (`xcodebuild`): the app and the widget build with no errors. The only warning is the existing `canOpenURL` one.
- The built app's `Info.plist` contains the new camera text.
- Re-read every edited line afterwards.
- **Not yet seen on screen:** Xcode's tools weren't responding, so there's no screenshot of the new message yet.
- **Later the same day:** seen in the Simulator with camera access denied. It shows "Camera Access Required", the message, **Open Settings** and **Not now**. **Not now** goes back to the token page.

### Fixed: Archive page (`Views/Profile/ArchivePage.swift`, Ramanan's file)
- **Stuck in Select mode:** restoring the last scripts by swiping left the page in Select mode with **Done** disabled and no back button. You could only leave through the tab bar.
  - **Fix:** new `.onChange(of: archivedScripts.isEmpty)`. When the archive empties, Select mode ends, so the back button comes back.
- **Swipe-delete cleared the whole selection:** deleting one row by swiping also unselected every other row and ended Select mode.
  - **Fix:** new `deleteEndsSelection`. A swipe sets it to `false`; the bottom-bar bin sets it to `true`. `deletePrescriptions()` now only unselects the deleted rows (`selectedIDs.subtract`) and only ends Select mode after a bin delete.
- **"1 Items":** the count now says "1 Item" for one script. Other numbers still say "Items".
- **Delete alert wording:** it always said "Delete prescriptions?" / "The selected prescriptions…", even for one swiped row.
  - Now one script: "Delete prescription?" / "This prescription will be removed from your archive."
  - Several: "Delete 2 prescriptions?" / "The selected prescriptions will be removed from your archive."
  - `pendingDeleteIDs` is no longer cleared on Cancel or Delete, so the wording can't change while the alert closes. It's always set fresh before the alert opens.
- **Disabled Restore looked tappable:** the bottom-bar Restore used a fixed green (`.foregroundStyle`), so it stayed green when disabled. It now uses `.tint(Color("SuccessGreen"))`, which greys out like the bin.
- **Disabled Select/Done looked tappable:** its text colour is fixed, so it now fades (`.opacity(0.4)`) when the archive is empty.
- **Two greens:** the swipe Restore used the system `.green`. It now uses `SuccessGreen` like the bottom bar.
- **"N Selected" was off-centre:** Restore, the count and the bin now get equal-width slots, so the count sits in the middle of the bar.

### Added (not confirmed working): hide the token form from VoiceOver behind the camera message
- **File:** `Views/AddScript/RemediEnterTokenPage.swift`
- **Problem:** while the scanner or the camera message covers the token form, VoiceOver can still reach the hidden form underneath.
- **Change:** `.accessibilityHidden(showQRScanner)` on the form.
- **Result:** ⚠️ **not confirmed.** In the Simulator test, the form's text field and buttons still appeared in the accessibility list while the message was showing. It isn't known yet whether VoiceOver really reads them, or whether the testing tool just lists hidden items. Needs a check with VoiceOver on a real iPhone.

**Checked:**
- Built in Xcode with no errors. The only warning is the existing `canOpenURL` one.
- Re-tested in the Simulator with 5 archived scripts, and looked at the screenshots:
  - Swipe-delete with one row selected: the alert says "Delete prescription?". Afterwards Select mode stays on, the other row stays selected, and the count reads "4 Items".
  - Bin with 2 selected: the alert says "Delete 2 prescriptions?". Cancel deletes nothing. Delete removes both and ends Select mode.
  - With nothing selected, Restore and the bin are both grey. "1 Selected" is centred on screen.
  - Restoring rows by swiping: "1 Item" shows. After the last one, Select mode ends, the back button is back, and "Select" is faded.
- Not checked: whether restored scripts appear back in the Wallet. That code wasn't changed.

### Merged: the teammate's later Figma changes (from `Remedi_Updated 4.zip`)
- **Source:** despite its name, `Remedi_Updated 4.zip` (saved 9 Dec, 10:08) holds the `Remedi_Updated 3` folder, an exact copy of the one on the Desktop. Its files go up to 8 Dec, 22:44. Our 8 Dec merge ("Merged: a teammate's Figma UI update") missed the changes they made later that evening. Their `CHANGELOG_2026-12-08.md` lists them.
- **Backup first:** `~/Desktop/Remedi_backup_2026-12-09_before_updated3_items.zip`.
- **How:** each change was added into our files by hand. Copying their files over ours would have undone everything since (Archive page fixes, camera message, grammar fixes, widget links, renames).
- **Brought over:**
  - **Colour dots in the menu** (`Views/Shared/CardColourMenu.swift`): each colour has a dot in its colour beside the name. Still all 6 colours (their menu shows only 4, which is part of their colour rule; see below).
  - **"Lime" is now "Green"** in the menu (`Models/CardStyle.swift`, `name`). Only the shown name changed: the case is still `.lime`, because the widget saves colours by case name.
  - **Link ASL button** (`Views/AddScript/RemediEnterTokenPage.swift`) below Scan QR code. It opens the existing "Coming soon" page (`RemediRoute.comingSoon("Link ASL")`). This was the missing button noted on 8 Dec.
  - **Token page scrolls** (same file): wrapped in a `ScrollView`, so the keyboard can't push the content over the title. Dragging down closes the keyboard. Today's camera message, `openScanner()` and VoiceOver line are kept.
  - **Archive button drawn in code** (`Views/Wallet/ArchiveScriptButton.swift`): archive-box icon and "Archive" in red on a light capsule, instead of the `ArchiveButton` picture. Same confirmation. The picture is still in `Assets.xcassets` but no longer used.
  - **Matching More info / Archive buttons** (`Views/Wallet/QRCodePage.swift`): both 128×48, stacked 12 points apart, with icon and text lined up. More info is 16-point semibold.
  - **Black page titles** (`TextPrimary`): "Profile" (was teal) and the "Coming soon" title in `ProfilePage.swift`, "Archive" in `ArchivePage.swift`, "Script found" in `RemediScriptFoundPage.swift`.
  - **Repeat pictures on the details page** (`Views/Wallet/ScriptDetailsPage.swift`, `RepeatIllustration`): each picture is cropped to just its icon so both are the same size, with "Collected" / "Remaining" as real text underneath. The icon grows with the person's text size (`@ScaledMetric`). Checked first: our two images are identical to theirs (288×321 and 324×321 pixels), which the cropping relies on.
- **Not brought over (waiting on the team):** their colour rule. The two most urgent cards are always red and orange, people can only pick yellow, green, blue or lavender, and new cards start lavender (`walletCardStyles()`, `selectableColours`, `defaultColour`, `displayStyle`).

**Checked:**
- Builds in Xcode with no errors. All 9 edited Swift files compiled.
- In the Simulator (screenshots looked at):
  - The token page shows Link ASL below Scan QR code, and it opens "Link ASL / Coming soon".
  - The page scrolls and the title stays visible.
  - The colour menu shows Red, Orange, Yellow, Green, Blue, Lavender, each with a dot. Picking Green turns the card green.
  - "Script found" is black.
- **Not yet seen on screen:** the QR page buttons, the details page repeat pictures, and the Profile / Archive / Coming soon titles. The Simulator test stopped when the test tools lost their connection and Face ID enrolment was lost.
- **Not tested:** the token page with the on-screen keyboard (the Simulator was using a hardware keyboard).

### Decided by the team: card colours
- **Keep the current rule:** the person picks the card's colour, and it never changes. Andrew's idea (colour follows the status) and the Figma teammate's idea (the two most urgent cards always red and orange) won't be used.
- **Remove the red card colour.** Done below.

### Removed: the red card colour
- **`Models/CardStyle.swift`:** removed the `coral` case ("Red" in the menu). There are now 5 colours: Orange, Yellow, Green, Blue, Lavender. Also removed red's special shadow (deeper and lower); every other colour's shadow is unchanged.
- **`Views/Wallet/CardView.swift`:** removed the white outline. It only showed on red cards (invisible on every other colour).
- **`Models/PrescriptionModel.swift`:** sample script 5 (Atorvastatin) was red. It's now blue, the one colour no other sample uses. It's used by the `CardView` and `QRCodePage` previews.
- **Widget:** a script saved as red before this change shows as orange (peach), the existing fallback for unknown colours. Updated the comments in `ScriptSnapshot.swift` to match.
- **Kept:** the `CardCoral` colour in `Assets.xcassets` and `Palette.cardCoral`, as part of the design palette. Nothing uses it for cards.
- **`Views/Shared/CardColourMenu.swift`:** comment now says 5 colours.

### Removed: `QRScannerScreen` (decided by the team)
- **File:** `Views/AddScript/QRReaderView.swift`
- Deleted the old full scanner screen (about 80 lines) that the app never opened, with its "Scanned Successfully" result screen and its own permission check. Its "Camera Access Required" message was already moved into `CameraAccessDeniedView`, which stays.
- Also gone: the project's only build warning (`canOpenURL`), which came from that screen.
- **Kept:** `QRScannerView`, `ScannerUIView`, `CameraAccessDeniedView` and `ViewfinderOverlay`, which the real scanner uses.

### Fixed: the double-scan fix was missing
- **File:** `Views/AddScript/QRReaderView.swift`, `ScannerUIView.metadataOutput`
- **Problem:** the earlier entry "Fixed: one QR code could be read twice" says a `hasScanned` check was added. The `hasScanned` variable was in the file, but the check that uses it wasn't. That edit was made through Xcode's editing tool, which started failing soon after, and it didn't reach the saved file. Every other edit from that time was checked and is in place.
- **Fix:** added the check again: `guard !hasScanned` before reading a code, then `hasScanned = true`.

### Changed: README
- Card colours: 5 colours, no red, and the team's decision replaces the "Not decided yet" note.
- `QRReaderView.swift` row no longer mentions `QRScannerScreen`. Removed the `canOpenURL` build warning note.

**Checked:**
- Builds in Xcode with **no errors and no warnings**. `CardStyle.swift` compiled for both the app and the widget.
- Searched the project: nothing uses `.coral` any more.
- Re-read `QRReaderView.swift` after the edits. Only `QRScannerScreen` was removed.
- **Not yet seen on screen:** the 5-colour menu and the blue sample card.

### Changed: bold pill text
- **File:** `Views/Shared/PillView.swift`
- The pill text (Expired, Expiring today, Expires in X days, Repeat Ready, Active, Archived) is now bold so it's easier to read. Same size and colours as before.
- Affects every place `PillView` is used: the cards, the list view, the QR page and the details page. The widget draws its own pills, so they're unchanged.

### Changed: full month names on the details page
- **File:** `Views/Wallet/ScriptDetailsPage.swift`
- **Prescription Date** and **Expiry Date** now show the full month, e.g. "16 October 2026" instead of "16 Oct 2026". New `fullDate()` helper.
- Follows the phone's own language and date order, as before. On an Australian or UK English phone: "16 October 2026". On a US English phone: "October 16, 2026".
- **Not changed:** "Added to Remedi" and "Last Dispensed" on the same page still use the short month (`formatted()`). (This line first said only "Added to Remedi"; "Last Dispensed" was missed.) The expiry date on the QR page ("EXPIRES"), the "Prescribed date" on Script found (shown as numbers, e.g. 09/12/2025) and the Archive rows are also unchanged.

**Checked:**
- Builds in Xcode with no errors and no warnings.
- Tested the date format in en_AU, en_GB and en_US before changing it.
- Rendered the previews and looked at them: the pills are bold, and the details page shows "29 December 2025" / "29 December 2026". The same preview shows the Collected / Remaining repeat pictures (from this morning's merge) at equal size with labels underneath.

### Changed: "Added to Remedi" date in numbers
- **File:** `Views/Wallet/ScriptDetailsPage.swift`
- **Added to Remedi** now shows the date in numbers, e.g. "16/10/2026" instead of "16 Oct 2026". New `numericDate()` helper, the same format as "Prescribed date" on the Script found page. Follows the phone's date order, so a US English phone shows "10/16/2026".
- **Last Dispensed** shared the old helper and stays as it was ("16 Oct 2026"). The first build failed because I renamed the helper without spotting that it was also used there (written as `.map(formatted)`, without brackets). The helper was put back for Last Dispensed only.
- The details page now formats its dates like this: Prescription Date and Expiry Date with the full month, Last Dispensed with the short month, Added to Remedi in numbers.

**Checked:**
- Builds in Xcode with no errors and no warnings.
- Tested the numeric format in en_AU, en_GB and en_US before changing it.
- Searched the file for every use of the three date helpers (with and without brackets). Each row uses the intended one.
- **Not yet seen on screen:** the Added to Remedi row (it's below the part of the page the preview shows).

### Undone: "Added to Remedi" date in numbers
- **File:** `Views/Wallet/ScriptDetailsPage.swift`
- Decided against it. **Added to Remedi** is back to the short month ("16 Oct 2026") using `formatted()`, like Last Dispensed. Removed the `numericDate()` helper. The file is back to how it was after "Changed: full month names on the details page".
- **Checked:** builds in Xcode with no errors and no warnings. Searched the file: Prescription Date and Expiry Date use `fullDate()`; Last Dispensed and Added to Remedi use `formatted()`.

### Merged: restore confirmation and full-swipe delete (from `~/Desktop/ArchivePage 3.swift`)
- **Source:** a new version of the Archive page, saved on the Desktop on 9 Dec at 13:22. It was built from an older copy of the page (before the Figma colours and before today's Archive fixes), so only its 2 new features were brought over, by hand. Nothing from today was lost.
- **File:** `Views/Profile/ArchivePage.swift`
- **Restore now asks first.** Swiping a row right and tapping Restore, or tapping Restore in the bottom bar, shows a confirmation before anything moves.
  - One script: "Restore prescription?" / "Are you sure you want to restore this prescription to your wallet?"
  - Several: "Restore 2 prescriptions?" / "Are you sure you want to restore the selected prescriptions to your wallet?"
  - New: `showRestoreConfirmation`, `pendingRestoreIDs`, `restoreEndsSelection` and `restorePrescriptions()`, set up the same way as delete. Replaces `restoreScript()` and the bottom bar's own restore code.
- **Different from that version (kept today's behaviour):**
  - Its wording was always plural ("the selected prescriptions"), even for one swiped row. Ours matches the count, like the delete alert.
  - Its swipe-restore cleared every selection and ended Select mode. Ours only unselects the restored row; the bottom bar's Restore still ends Select mode.
- **Full swipe to delete:** `allowsFullSwipe` is now `true` for Delete. Swiping a row all the way left starts Delete straight away, and the confirmation still appears. Restore still needs a partial swipe and a tap.
- **Not brought over:**
  - its `.tint(.red)` on Delete (Delete is already red, so it made no difference)
  - its "Done always enabled" change (today's fix already ends Select mode when the archive empties)
  - its older colours and background

**Checked:**
- Builds in Xcode with no errors and no warnings. Searched the file: every restore path goes through the confirmation.
- Tested in the Simulator with 4 archived scripts, and looked at the screenshots:
  - Swipe-restore with another row selected: the alert says "Restore prescription?". Cancel changes nothing. Restore removes just that row, and the other row stays selected in Select mode.
  - Bottom-bar Restore with 2 selected: "Restore 2 prescriptions?". After Restore the count reads "1 Item" and Select mode ends.
  - Full swipe left: the "Delete prescription?" alert appears. After Cancel the row is back and looks normal. After Delete it's gone ("0 Items").
  - The restored scripts appear as cards in the Wallet.

### Changed: README
- "Profile and archive": a full swipe left goes straight to Delete, and Restore and Delete both ask you to confirm.

### Merged: the Figma teammate's 9 Dec changes (from `Remedi_Updated 5`)
- **Source:** `~/Desktop/Remedi_Updated 5` (the zip is identical and, like before, holds a folder named `Remedi_Updated 3`). It's their 8 Dec folder with 6 files changed on 9 Dec, 14:03–14:30. Two of those are only their README and changelog. Everything else was already merged this morning.
- **Backup first:** `~/Desktop/Remedi_backup_2026-12-09_before_updated5.zip`.
- **How:** added by hand to our files, keeping everything from today.
- **A. QR page buttons** (`Views/Wallet/QRCodePage.swift`, `Views/Wallet/ArchiveScriptButton.swift`)
  - **"More info" is now "Prescription details"**, in a wider teal button (208×48).
  - The Archive button below it is compact (124×44, 16-point text and icon). The buttons are 16 points apart.
  - Updated the comments in `QRCodePage.swift` and `ScriptDetailsPage.swift` that said "More info".
- **B. Details page dates section** (`Views/Wallet/ScriptDetailsPage.swift`, `prescriptionCard`, `informationRow`)
  - Each row has an icon. **Expiry Date comes first, with a red warning icon** (`DestructiveRed`), then Prescription Date (calendar icon) and Dosage / Strength (medical-case icon).
  - Titles are semibold and values regular.
  - **Different from theirs (decided by the user):** both dates keep the full month ("16 October 2026"). Theirs showed Expiry Date with the short month.
- **C. Repeat pictures on the details page** (same file, `PrescriptionRepeatsCard`, `RepeatIllustration`)
  - New pictures **"Used" (green)** and **"Not Used" (grey)**, replacing "Collected" and "Remaining". Copied `UsedRepeat` and `UnusedRepeat` (292×289) into `Assets.xcassets`; identical to theirs.
  - Up to 5 per row. The icons get smaller as the number of repeats grows (40 / 34 / 28 points). The labels are 15 / 14 / 13 points at the default text size.
  - VoiceOver reads "Used repeat" / "Not used repeat".
  - **Different from theirs (decided by the user):** the icons and labels **grow with the phone's text-size setting** (`@ScaledMetric`). Theirs were fixed sizes.
  - **Added:** at the accessibility text sizes (AX 1–5), up to 3 per row instead of 5, so the bigger labels fit. Labels can wrap onto two lines instead of being cut off.
  - The old `CollectedRepeat` / `RemainingRepeat` pictures are still in `Assets.xcassets` but no longer used.
- **D. Repeat bar on cards and "Script found": filled = used** (`Views/Shared/RepeatProgressBar.swift`)
  - Was: filled = repeats remaining. Now: filled = repeats used, to match the details page. A new script with all its repeats left shows an empty bar. Decided by the user.
  - VoiceOver still reads "X of Y remaining", which is still correct.
- **Not brought over:** nothing else changed in their folder.

### Changed: README
- "Using your cards": **Prescription details** instead of More info, and repeats as Used / Not Used.
- File table: `ArchiveScriptButton`, `CardView`, `QRCodePage`, `ScriptDetailsPage` and `RepeatProgressBar` rows describe the changes above.

**Checked:**
- Builds in Xcode with no errors and no warnings. All 4 changed Swift files and the asset catalogue compiled.
- Rendered the previews and looked at them:
  - Details page: Expiry Date first with the red icon, both dates with the full month, and 2 Used + 2 Not Used in one row, matching "2/4 Left".
  - QR page: wide "Prescription details" button with the compact Archive button below.
  - Card: 3 repeats with 1 left shows 2 filled segments.
  - Text size XXX Large: 4 per row, everything bigger. ⚠️ The two "Not Used" labels sit very close together.
  - Text size AX 3: 3 per row, and "Not Used" wraps neatly onto two lines.
- **Not yet seen:** 5 or more repeats at large text sizes (the preview's sample script has 4), and these screens in the Simulator.

## 2026-12-10

### Fixed: the swipe Delete button on the Archive page was blue
- **File:** `Views/Profile/ArchivePage.swift`
- **Problem:** the swipe Delete button didn't set its own colour, so it took the app-wide blue tint (`.tint(Color("SelectedTab"))` in `RemediHomeView.swift`).
- **Correction:** on 9 Dec ("Merged: restore confirmation and full-swipe delete") I left out `ArchivePage 3`'s `.tint(.red)` and wrote "Delete is already red, so it made no difference". That was wrong. I hadn't checked the colour.
- **Fix:** `.tint(Color("DestructiveRed"))` on the swipe Delete button. The bottom-bar bin and the Delete button in the confirmation were already red.

### Changed: delete confirmation wording (from `~/Desktop/ArchivePage 5.swift`)
- **Source:** `ArchivePage 5.swift` (saved 10 Dec, 11:33) is `ArchivePage 3` with one change: the delete message. Nothing else was new.
- **File:** `Views/Profile/ArchivePage.swift`
- The message now says the delete is permanent:
  - One script: "Are you sure you want the eScript to be deleted permanently? This action cannot be undone."
  - Several: "Are you sure you want the selected eScripts to be deleted permanently? This action cannot be undone."
- **Corrected from theirs:** added the missing space after "?" and the full stop, and wrote "eScript" instead of "e script". Kept our one / several wording. The title is unchanged ("Delete prescription?" / "Delete 2 prescriptions?").

### Added: the Alerts page (from `~/Desktop/AlertPage 2.swift`)
- **Source:** `AlertPage 2.swift` (saved 10 Dec, 11:33).
- **New file:** `Views/Alerts/AlertPage.swift` (new `Views/Alerts` folder).
- **Connected:** the Alerts tab in `RemediHomeView.swift` now shows `AlertPage(scripts: scripts)` instead of "Coming soon".
- **What it does:** builds alerts from the scripts in the wallet, most urgent first.
  - **Urgent:** "Your prescription has expired", "Don't forget — expires today!"
  - **Other updates:** "A little reminder!" (expires in fewer than 14 days, the same rule as the pill), "Time for a refill!" (Repeat Ready with repeats left)
  - Unread dots, an "N unread" count, tap an alert to mark it read, **Mark all as read**, and "You're all caught up!" when there are no alerts.
  - Read / unread is kept while the app is open, and forgotten when it closes (like the scripts).
- **Changed from theirs:**
  - **Urgent is red** (`UrgentRed`). Theirs used `Color.remediCrimson`, which is now teal, so Urgent and Other updates were almost the same colour. Other updates and the unread dots use the app's teal.
  - **Figma colours:** the peach-glow background (`RemediBackground`) instead of a hard-coded grey, and `TextPrimary` / `TextSupporting` instead of the system's `.primary` / `.secondary`.
  - **VoiceOver** says "Unread" for unread alerts (the dot is only visual), and the "Marks this alert as read" hint only appears while unread.
  - Fixed a build warning in `markAsRead` (`_ = readAlertIDs.insert(id)`).
- Their wording, logic and layout are unchanged.

### Changed: README
- New "Alerts" section in the how-to, a `Views/Alerts` row in the file table, `Alerts` added to the folder rule, and "Alerts show Coming soon" removed from "Good to know".

**Checked:**
- Builds from the command line (`xcodebuild`) with **no errors and no warnings**, for the app and the widget. `AlertPage.swift` compiled.
- **Not yet seen on screen:** the Alerts page, the red swipe Delete, and the new delete message. Xcode's tools (previews and Simulator control) stopped responding.
