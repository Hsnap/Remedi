# Remedi: Quick Guide

**What it does:** Remedi shows your prescriptions as cards in a stack, like Apple Wallet. Each card's pill shows how soon it expires or whether a repeat is ready, and the most urgent cards sit at the front.

**Adding a script:**
1. On the home screen, tap **Add a script** (or the ➕ button at the bottom).
2. Type or paste the token from your SMS or email, or tap **Scan QR code**.
3. On **Script found**, add a nickname or notes if you like, pick a colour with 🎨, then tap **Add to Wallet**.
4. A green tick shows, you go back to the wallet, and the new card slides into the stack.

**Using your cards:**
1. Tap a card to bring it to the front.
2. Tap it again (or press **Show QR Code**) and confirm with Face ID.
3. A page opens with a QR code to show your pharmacist. You can rename the card (✏️) or change its colour (🎨) here.
4. Tap **Prescription details** for the full details: repeats (Used / Not Used), notes, dates, patient and clinic. The **Archive** button sits below it.
5. Tap empty space to put the cards back.
6. Use the top-right list button to switch between the stack and a list grouped by status. Tap it again to return to the stack.

**Alerts:**
1. Tap **Alerts** in the bottom bar. Alerts are made from the scripts in your wallet:
   - **Urgent** (red): expired, or expiring today.
   - **Other updates** (teal): expiring within 14 days, or a repeat ready to collect.
2. Unread alerts have a dot and are counted at the top. Tap an alert, or **Mark all as read**. Read / unread is forgotten when the app closes.

**Profile and archive:**
1. Tap **Profile** in the bottom bar.
2. Tap **Script Archive** to see archived scripts. Swipe a card right to **restore** it to your wallet, or left to **delete** it (a full swipe left goes straight to Delete). Tap **Select** to restore or delete several at once. Restore and Delete both ask you to confirm first.
3. The other Profile rows open a "Coming soon" page for now.

**Home screen widget (by Andrew):**
1. Long-press the home screen → **Edit** → **Add Widget** → **Remedi**. It comes in small, medium, large and lock screen sizes.
2. It shows your scripts in the same order as the wallet (most urgent first), with each one's nickname, pill, repeats and colour. For privacy it never shows the medicine, doctor or QR code, because a widget can be seen without Face ID.
3. Tap a script on the widget to open the app on that card. Face ID still asks before the QR page opens.

## The files

| File | What it's for |
|---|---|
| `RemediApp.swift` | Starts the app and opens `RemediHomeView` |
| **Models** (the data) | |
| `PrescriptionModel.swift` | What a prescription is (medicine, dosage, doctor, refills, expiry, colour, repeat ready, notes, added and archived dates) and how many days it has left. Also `EScript`, which reads the eScript JSON from a QR code. **The sample data lives here.** |
| `PillStatus.swift` | Decides each card's pill (Expired, Expiring today, Expires in X days, Repeat Ready, Active). The card order follows the pill. |
| `CardStyle.swift` | The card colours, and the text, button and shadow that go with each |
| **Views/Home** (the starting screen) | |
| `RemediHomeView.swift` | The main screen and native tab bar. **Holds the wallet and archive lists**, the selected tab, and every page you can go to (`RemediRoute`). Runs the add-script flow, and archiving and restoring. The card stack is always there; the empty "Add your first script" screen sits on top until the first script is added. Also holds the made-up test scripts (`makeMockScript`). |
| `RemediHomePage.swift` | The empty "Add your first script" screen |
| `RemediEmptyIllustration.swift` | The dashed folder picture on the empty screen |
| **Views/Alerts** (the Alerts tab) | |
| `AlertPage.swift` | The Alerts tab: builds alerts from the wallet's scripts (expired, expiring today, expiring soon, Repeat Ready), with unread dots and Mark all as read |
| **Views/Profile** (Profile tab pages, by a teammate) | |
| `ProfilePage.swift` | The Profile tab. Also `ComingSoonPage`, used by the rows that aren't built yet. |
| `ArchivePage.swift` | Archived scripts: restore to the wallet, delete, or select several |
| **Views/AddScript** (adding a script) | |
| `RemediEnterTokenPage.swift` | Type or paste the token, open the QR scanner, or tap **Link ASL** (a "Coming soon" page for now). Asks for camera access the first time you tap **Scan QR code**. The page scrolls, so the keyboard can't cover the title. |
| `QRReaderView.swift` | The camera QR scanner (`QRScannerView`), the frame drawn over the camera (`ViewfinderOverlay`), and the "Camera Access Required" message (`CameraAccessDeniedView`). The camera only runs while the scanner is on screen, and each scan reads one code. |
| `RemediScriptFoundPage.swift` | "Script found": nickname, notes and colour, then Add to Wallet |
| `RemediSuccessCheckView.swift` | The green tick animation after adding |
| **Views/Help** (help pages) | |
| `RemediEScriptHelpSheet.swift` | "How do I find my eScript?" |
| `RemediTokenHelpSheet.swift` | "Where do I find my token?" |
| **Views/Wallet** (the cards) | |
| `RemediParentView.swift` | Coordinates stack/list presentation, card taps, Face ID, haptics, QR sheets, and archive callbacks. |
| `PrescriptionListView.swift` | Grouped wallet list, with private section and row helpers. Receives scripts and passes QR requests back to the parent. Rows show text and a status pill, without a progress bar. |
| `ArchiveScriptButton.swift` | The compact outlined Archive button (drawn in code to match the artwork) with confirmation, used on the QR page below **Prescription details**. |
| `CardView.swift` | One card: nickname, pill, medicine, repeats bar (filled = used) |
| `QRCodePage.swift` | The QR page, with the doctor and expiry date. You can also rename a prescription or change its colour here, and open **Prescription details**. |
| `ScriptDetailsPage.swift` | Full details of one script, opened with "Prescription details" on the QR page. Expiry date first (red warning icon), then prescription date and dosage. Repeats show as Used / Not Used pictures, up to 5 per row (3 at the largest text sizes), and grow with the phone's text size. Notes are saved. The archive action is on the QR page. |
| **Views/Shared** (small pieces used on several screens) | |
| `RemediBackground.swift` | The screen background with the peach glow at 30% opacity, used on most screens |
| `PillView.swift` | The status pill, used on the cards, the list and the information page |
| `RepeatProgressBar.swift` | The segmented repeats bar, used on the cards and "Script found". Filled segments are used repeats, so a new script starts empty. |
| `CardColourMenu.swift` | The 🎨 colour menu, with a coloured dot beside each colour name. Used on the QR page and the "Script found" page |
| **Helpers** (shared tools) | |
| `WalletHelpers.swift` | The teal button colour (legacy name `remediCrimson`), the card animation (`.wallet`), the Face ID check, and the scroll effect |
| `Palette.swift` | Every design colour by name (e.g. `Palette.cardPeach`), so code doesn't have to type colour names as text. Shared with the widget. |
| **Remedi folder, other files** | |
| `Info.plist` | Registers the `remedi://` link the widget uses to open a card |
| `Remedi.entitlements` | Lets the app share data with the widget (App Group `group.com.hasnapriyazpersonalteam.remedi`) |
| **Views/RemediWidget** (the home screen widget, its own target `RemediWidgetExtension`, by Andrew) | |
| `RemediWidgetBundle.swift` | The widget's starting point |
| `RemediWidget.swift` | The widget's settings and sizes, the card order (same as the wallet), and when it refreshes (just after midnight, so "days left" stays right) |
| `RemediWidgetViews.swift` | What each widget size looks like, and its status pills (same colours as `PillView`) |
| `ScriptSnapshot.swift` | The privacy-safe copy of a script the widget shows (no medicine, doctor or QR), and how the app and widget share it. Used by the app and the widget. |
| `ScriptSnapshot+Model.swift` | Turns a wallet script into a `ScriptSnapshot`. App only. |
| `Info.plist`, `RemediWidget.entitlements`, `Assets.xcassets` | The widget's settings, its App Group permission and its background colour |
| **Drafts** | |
| `OldVersion_DoNotEdit.swift` | Old version, switched off. Don't edit. |
| `RemediBottomBar.swift` | The old custom tab bar, switched off. Replaced by the native tab bar in `RemediHomeView.swift`. |

## Card colours

Each script has a **fixed colour** (`cardColour`). It has nothing to do with expiry or the pill.
There are five asset-backed colours: peach, yellow, lime, blue and lavender (the menu shows them as Orange, Yellow, Green, Blue and Lavender). New scripts default to peach. There's no red card colour: the team removed it on 9 Dec 2026. All cards use dark text and teal buttons.

**To pick a card's colour:** tap the 🎨 palette button at the top right, either on the "Script found" page before adding, or on the card's QR page afterwards. Both use the same menu (`CardColourMenu.swift`).

`CardStyle.swift` maps the colour choices to named colours in `Assets.xcassets`. The widget uses the same colours.

✅ **Decided by the team (9 Dec 2026):** keep this rule, where the person picks the colour. The other ideas (Andrew's colour-follows-status, and the top two urgent cards always red and orange) won't be used.

## Pills and card order

Each card has a pill, and the stack is arranged by pill:

| Order | Pill | When |
|---|---|---|
| Front | **Expired** | The expiry date has passed |
| | **Expiring today** | Expires today |
| | **Expires in X days** | 1–13 days left, even if a repeat is ready |
| | **Repeat Ready** | 14+ days left and `isRepeatReady` is true |
| Back | **Active** | Everything else, including scripts with no repeats |

Cards with the same pill are ordered by days left, soonest at the front.
The pill's colour comes from the pill only, never from the card: 🔴 red for Expired / Expiring today / Expires in X days, 🔵 blue for Repeat Ready, 🟢 green for Active.
You can change these rules in `PillStatus.swift`. The 14-day warning is `expiryWarningDays`.
If the app stays open past midnight, the cards re-sort themselves.

## Adding test data

The app starts with no scripts. To open it with test cards instead:
1. Edit `samplePrescriptions` in `PrescriptionModel.swift`. For dates, use `.daysFromNow(30)`, or `.daysFromNow(-5)` for an expired script.
2. In `RemediHomeView.swift`, change `@State private var scripts: [PrescriptionModel] = []` to `= samplePrescriptions.sortedForWallet()`.

**Typed tokens** give made-up scripts from `makeMockScript()` in `RemediHomeView.swift`. Each new token gives the next of 5, then it starts again: Expiring today, Repeat Ready, Expires in 5 days, Active, Active. All start peach.
**Scanning a QR code** uses the real eScript inside it instead. A scanned eScript can include `"repeatReady": true` to show the Repeat Ready pill.

## Good to know

- Every script shows the same sample QR code for now: the `QRCode_Sarah` image in `Assets.xcassets`. It appears on the QR page (`QRCodePage.swift`) and the "Script found" card (`RemediScriptFoundPage.swift`).
- Typed tokens aren't checked yet. Any token of 6 or more characters gives one of 5 made-up test scripts, in order (see "Adding test data").
- **Scan QR code** reads the real eScript JSON stored in the QR code. If the code isn't a compatible eScript, an alert says "Couldn't read this QR code".
- **Camera access:** iOS asks once, showing "Remedi accesses camera to scan QR codes for eScripts" (the `NSCameraUsageDescription` build setting). If the person says no, **Scan QR code** shows "Camera Access Required" with an **Open Settings** button and a **Not now** button. To test this in the Simulator: `xcrun simctl privacy booted revoke camera com.hasnapriyazpersonalteam.Remedi` (and `reset` instead of `revoke` to undo).
- The Profile rows other than Script Archive show “Coming soon.” Log out and Delete account have confirmation prompts but no account functionality.
- The Profile page always shows "Sarah Parker". There are no real accounts yet.
- Everything (scripts, archive, nicknames, colours and notes) is lost when the app closes.
- Patient name, clinic and last dispensed only come from a scanned eScript. Typed-token and sample scripts show "Not provided".
- The Archive folder's pages use fixed light colours, so they don't switch to dark mode yet.
- In the Simulator, turn on **Features → Face ID → Enrolled** to test Face ID. The camera scanner needs a real iPhone.
- **Known haptic bug (not fixed yet):** after Face ID, iOS treats the app as not active for about 2–4 seconds and drops any haptic played in that time. So the "success" haptic when the QR page opens never plays, and tapping another card within those seconds gives no haptic. Confirmed with test logging on a real iPhone. **Fix when there's time:** wait until the app is active again (`UIApplication.didBecomeActiveNotification`) before playing the haptic. Code is in `RemediParentView.swift`.
- **Widget:** the app sends its scripts to the widget whenever the wallet changes, including when the app opens. Scripts aren't saved yet, so the widget empties when the app is reopened, just like the wallet. The App Group must be ticked on both the Remedi and RemediWidgetExtension targets under **Signing & Capabilities**.
- **If you move the widget folder:** the widget target's **Code Signing Entitlements** and **Info.plist File** build settings point at `Remedi/Views/RemediWidget/`. Update both, or the build fails with "could not be opened".

## Team rules

1. Each person logs their own changes in their own changelog and shares it with the team, so everyone can keep up.
2. Build before sharing.
3. Put new files in the right folder: `Models`, `Helpers`, or the matching `Views` subfolder (`Home`, `AddScript`, `Help`, `Wallet`, `Alerts`, `Profile` or `RemediWidget`). Small pieces used on more than one screen go in `Views/Shared`.
4. Keep this README up to date when files are added, renamed or change what they do.
