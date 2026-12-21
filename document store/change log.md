# RoomOS Control – Change log

All changes to the RoomOS Control page (`RoomOS-control-V<main>.<MM>.<NNN>.html`), newest first.
The current version is in the project folder; all earlier versions are in `old HTML files`.

Season editions (separate from this numbering) are in the `season` folder: `RoomOS-control-Winter-V01.html` (winter theme with a snowfall toggle in Start here, based on V1.12.020).

## V1.12.024 – 21.12.2026
- **Video Input Source → control panel:** new sub-section **Selfview** between **Identify by** and **Layout**, so the panel now has the sub-titles *Identify by*, *Selfview* and *Layout* (and *PIP size* under *Layout* when PIP is chosen, as before).
  - The **Selfview** button toggles the selfview of the connected device on / off with `xCommand Video Selfview Set Mode: On|Off` (the other selfview settings are kept, the same command the Selfview popup uses).
  - Blue = selfview on, black = off. The button follows the real state (also changes made in the Selfview popup or on the device) and is disabled until you are logged in. In demo mode nothing is sent.
- Word manual rebuilt: `RoomOS-Control-User-Manual-V1.12.024.docx`. The oldest manual (V1.11.000) was removed so that `User Manuals` keeps five.

## V1.12.023 – 21.12.2026
- **Section header buttons: new colour behavior** (all sections with Fold / Unfold and Pop out buttons):
  - **Fold** (section is open) = blue background; **Unfold** (section is folded) = the normal button colour.
  - **Bring back** (section is in its own window) = blue background; **Pop out** = the normal button colour.
  - The disabled Fold button of a popped-out section stays grey. In IO Sources the Pop out button stays grey (its window is a live copy and has no Bring back).
- Word manual rebuilt: `RoomOS-Control-User-Manual-V1.12.023.docx`. `old HTML files` keeps the 5 newest versions (V1.12.017 removed automatically).

## V1.12.022 – 21.12.2026
- **Video Input Source → control panel** redesigned as in the mock-up:
  - **PIP size** is now two buttons, **Auto** and **Large**, instead of a dropdown. The active button is blue, the other one black; a click switches. **Auto** is the default (blue). The buttons are only shown with the **PIP** layout.
  - The **PIP position** dropdown was removed. The position is set in the preview (click a corner or drag the small picture).
  - PIP size and position are only sent with the PIP layout (PIPSize is always sent with PIP, default Auto).
  - **Clear selection** is renamed **Clear selection & reset**. Besides clearing the inputs and sending `SetMainVideoSource SourceId: 1`, it now sets the layout, PIP position and PIP size back to their defaults.
- **Old HTML files:** `new-version.ps1` now keeps only the 5 newest versions there (it removes older ones automatically). Removed now: V1.12.015 and V1.12.016.
- Word manual rebuilt: `RoomOS-Control-User-Manual-V1.12.022.docx`.

## V1.12.021 – 21.12.2026
- **Video Input Source → Clear selection:** the button now also resets the device. Besides clearing the inputs and slots on the screen, it sends `xCommand Video Input SetMainVideoSource SourceId: 1`, which sets the video system back to its original setup.
  - It always uses SourceId 1, whichever "Identify by" is chosen.
  - The result is shown in the status line and in the xAPI Monitor. If the device refuses the command, the selection is still cleared and the status line shows the error.
  - In demo mode nothing is sent. The button stays disabled until you are logged in.
  - Tooltip of the button and the section's intro text now mention this.
- Word manual rebuilt for this version: `RoomOS-Control-User-Manual-V1.12.021.docx`.

## Documents – 18.12.2026
- **Folder renamed:** `old version` → **`old HTML files`** (earlier HTML versions of the page). `new-version.ps1`, the versioning rule and the README were updated to the new name.
- **Old HTML files limited to 5:** only the 5 newest versions are kept (V1.12.015 to V1.12.019). The 16 older files were deleted (V1.12.000 to V1.12.014, including the old light page). They can still be restored from the GitHub history.
- **Word manual updated and versioned:** `RoomOS-Control-User-Manual.docx` (outdated, 26.11.2026) was rebuilt from the README with new screenshots of every section and saved as **`RoomOS-Control-User-Manual-V1.12.020.docx`** in the new folder **`document store\User Manuals`**. The old manual is kept there as `RoomOS-Control-User-Manual-V1.11.000.docx` (saved in November). The folder keeps the last five versions; it holds two so far, because no older manual versions exist.
- **README.md was rewritten completely** for V1.12.020 (it was still the manual of version 1.3 from 26.11.2026): new section names and buttons, Login / Logout, Pop out and Fold / Unfold, Recent calls, the new Video Input Source, Selfview presets, project folders, versioning, winter edition, the `**hochladen` upload, updated troubleshooting, and a "Latest update" section with the page version and date.
- The user manual was renamed from `USER-MANUAL.md` (in `document store`) to **`README.md`** and moved to the root of the project folder.

## V1.12.020 – 18.12.2026
- **Make a call → in-call indicator:** the flashing lamp during a call is now red instead of blue.

## V1.12.019 – 17.12.2026
- **Pop out and Fold / Unfold buttons for all sections except Start here:** Make a call, xAPI Monitor, Video Input Source, Monitor Roles, InCall Video Out Stream and Camera Control now have the same two buttons as IO Sources (the fold switch is replaced by the Fold / Unfold button).
  - **Pop out** moves the section's content into a new browser window. It stays fully usable there (buttons, drag and drop, camera controls, the xAPI log), on the same login.
  - While a section is out, its header stays in the main window with a note and a **Bring back** button; closing the window brings the content back too. The fold state from before is restored.
  - The window follows the Light / Dark theme.
  - IO Sources keeps its live copy (the section stays visible in the main window as well).
- **xAPI Monitor:** its in-page button "Pop out" (floating window inside the page) is renamed **Float**, to avoid confusion with the new Pop out.

## V1.12.018 – 17.12.2026
- **IO Sources:** the two functions are now separate buttons in the section header.
  - **Fold / Unfold** (replaces the switch): only folds or unfolds the section. It no longer opens a window.
  - **Pop out:** only opens the section in a new browser window (live copy, as in V1.12.017). Folding the section does not close the window.
- "Collapse all / Expand all" also works with the new Fold / Unfold button.

## V1.12.017 – 17.12.2026
- **IO Sources (test):** unfolding the section with its switch also opens it in a **new browser window**.
  - The window is a live copy of the section (Inputs and Outputs tables) and uses the existing login, so no second login is needed.
  - The "Active only / Show all" switches and the monitor role dropdowns work in the new window too.
  - The window follows the Light / Dark theme, and closes when the section is folded or the page is closed.
  - "Expand all" does not open the window; only a click on the section's own switch does.
  - If the browser blocks the window, a message asks to allow pop-ups for the page.

## V1.12.016 – 16.12.2026
- **Start here → Login:** Connect and Disconnect are combined into **one button** at the right edge of the Login sub-section.
  - Not connected: green button **Login**.
  - Connected: red button **Logout** (ends the session).
  - Pressing Enter in a field while connected does not log out by mistake.

## V1.12.015 – 16.12.2026
- **Start here → Login:** the red **Disconnect** button moved down into the button row, on the same line and at the same height as Connect, at the right edge of the Login sub-section.

## V1.12.014 – 16.12.2026
- **Start here → Login:**
  - The **Connect** button turns green while the connection is established.
  - The "Log out" button is now called **Disconnect**, is red, and sits on the right side of the Login sub-section title, next to the session indicator.

## V1.12.013 – 11.12.2026
- **Redesign following the Apple Design guidelines** (look and feel only; all functions unchanged):
  - Apple system colors for light and dark (pure black background in dark mode); softer cards with rounded corners and light shadows instead of borders.
  - System font with tighter letter spacing on large titles; larger section titles.
  - Title bar stays at the top as a translucent, blurred bar while the page scrolls under it.
  - Buttons with a soft gray fill, instant press feedback (slight shrink while pressed); iOS-style switches; segmented controls with a raised selection.
  - Popups (Recent calls, are-you-sure, directory list) appear with a short smooth zoom-in over a blurred, dimmed background.
  - Respects the system settings for reduced motion, reduced transparency and higher contrast.

## V1.12.012 – 09.12.2026
- **All sections start folded** every time the page is opened or reloaded. The open/folded state is no longer remembered between visits.
- Start here (with the Login) has no fold switch and stays open.

## V1.12.011 – 08.12.2026
- **Make a call → Directory → Recent calls:** the popup now opens every time you choose "Recent calls".
  - When you are not logged in, the popup tells you to connect first (before, there was only a small message in the Login box).
  - As the popup opens, the dropdown switches back to the directory used before, so choosing "Recent calls" again always works.

## V1.12.010 – 08.12.2026
- **Make a call → Directory:** the option "Local" is renamed to **Recent calls**.

## V1.12.009 – 08.12.2026
- **Make a call → Directory → Local:** opens a popup with the recent calls read from the device (`xCommand CallHistory Recents`, falling back to `CallHistory Get` on older software).
  - Shows "empty" when there are no recent calls.
  - Clicking an entry starts a call to it.

## V1.12.008 – 08.12.2026
- **SpeakerTrack behavior** moved from Camera options to **Camera control**, as its first sub-section. The Camera options section was removed.

## V1.12.007 – 08.12.2026
- **Desk Pro G2:** the "Group" button sends `xCommand Cameras SpeakerTrack Set Behavior: BestOverview`.

## V1.12.006 – 08.12.2026
- **Desk Pro G2:** the "Portrait" button sends `xCommand Cameras SpeakerTrack Set Behavior: Desktop`.

## V1.12.005 – 07.12.2026
- **Start here:** sub-section order is now Be careful !, Graphical Interface, Section Control, Refresh.
- **Be careful !** has a transparent red background.

## V1.12.004 – 07.12.2026
- **Start here → Refresh:** transparent green background; the button is renamed from "Refresh" to ".. do it".

## V1.12.003 – 07.12.2026
- **Login → Password:** the field starts with a closed eye and the password hidden as dots; clicking shows the password and an open eye.

## V1.12.002 – 07.12.2026
- **Login → Password:** a small eye icon inside the field toggles showing the password.

## V1.12.001 – 07.12.2026
- **Light / Dark theme toggle** on the right of the title header. Both color themes are now in one page; the separate light page is retired.

## V1.12.000 – 04.12.2026
First version under the versioning system (version bubble next to the title). It includes the changes made before versioning started:
- Pin toggle in Start here.
- Video Input Source with the same look and feel as InCall Video Out Stream.
- Start here: Refresh at the far right; new sub-section **Be careful !** with **Restart** and **Factory reset** (are-you-sure popups, plus a red CONFIRM popup for factory reset).
- Section Connection renamed to **Make a call**; the Calling sub-section title removed.
- Desk Pro G2: Camera options limited to Dynamic, Portrait, Group and Frames.
