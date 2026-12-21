# RoomOS Control

RoomOS Control is a single web page for operating a Cisco RoomOS codec (Room Bar, Room Kit, Codec Pro, Codec EQ, Desk Pro …) directly from your browser. It talks to the codec through the xAPI over a secure WebSocket connection. No installation and no server are needed: you open one HTML file.

| | |
|---|---|
| **Current version** | **V1.12.024** (`RoomOS-control-V1.12.024.html`) |
| **Latest update** | **21 December 2026** – *Video Input Source*: new **Selfview** button that switches the selfview of the device on and off (details in [Latest update](#latest-update)) |
| **Season edition** | Winter V01 (`season/RoomOS-control-Winter-V01.html`), based on V1.12.020 |
| **Owner** | mthissen |
| **GitHub** | https://github.com/mthissen-cisco/roomos-control |

---

## Contents

1. [Project files and folders](#1-project-files-and-folders)
2. [Versioning and saving updates](#2-versioning-and-saving-updates)
3. [Before you start](#3-before-you-start)
4. [General handling](#4-general-handling)
5. [Start here](#5-start-here)
6. [Make a call](#6-make-a-call)
7. [xAPI Monitor](#7-xapi-monitor)
8. [IO Sources](#8-io-sources)
9. [Video Input Source](#9-video-input-source)
10. [Monitor Roles](#10-monitor-roles)
11. [InCall Video Out Stream](#11-incall-video-out-stream)
12. [Camera Control](#12-camera-control)
13. [Selfview (popup)](#13-selfview-popup)
14. [Pop out: sections in their own window](#14-pop-out-sections-in-their-own-window)
15. [Appearance and the winter edition](#15-appearance-and-the-winter-edition)
16. [Upload to GitHub: `**hochladen`](#16-upload-to-github-hochladen)
17. [Troubleshooting](#17-troubleshooting)
18. [Latest update](#latest-update)

---

## 1. Project files and folders

```
multi matrix helper
├── README.md                          this file (user manual)
├── RoomOS-control-V1.12.024.html      the current page (only version in the root)
├── old HTML files/                    the 5 newest earlier versions of the page
├── document store/
│   ├── change log.md                  every change, version by version
│   └── User Manuals/                  the last 5 versions of the Word manual
├── season/
│   └── RoomOS-control-Winter-V01.html winter edition
├── new-version.ps1                    saves an update under the next version
├── sync-github.ps1                    uploads to GitHub (**hochladen)
├── .cursor/rules/                     project rules (versioning, GitHub sync)
├── roomos-control-v1.2.zip            package of the earlier version 1.2
├── test-codec-login.ps1               checks why a codec login fails
└── matrix-helper.js                   separate touch panel macro (not used by page)
```

- **Open the page:** double-click `RoomOS-control-V1.12.024.html` (or drag it into Edge or Chrome).
- **Everything that changed** is listed in `document store/change log.md`.
- **Word manual:** `document store/User Manuals/RoomOS-Control-User-Manual-V1.12.024.docx` has the same content as this README, with screenshots of every section. The `User Manuals` folder keeps the last five versions.
- The zip is an earlier package (version 1.2) and is not updated.

---

## 2. Versioning and saving updates

File names follow `RoomOS-control-V<main>.<MM>.<NNN>.html`, for example `RoomOS-control-V1.12.024.html`:

- **V1** – main version.
- **MM** – month in which the file was saved (12 = December).
- **NNN** – counter 000 to 999, plus 1 on every update.

The version is shown as a **bubble next to the page title** and in the `version` meta tag of the page; both always match the file name.

**Saving an update:** run `new-version.ps1` first. It copies the current page to the next version number and moves the previous version into `old HTML files`. Then the new file is edited. Only the current version stays in the root folder.

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\new-version.ps1
```

**The Word manual** is versioned the same way: `RoomOS-Control-User-Manual-V1.12.024.docx` describes page version V1.12.024. When the manual is updated, the new file is saved in `document store/User Manuals` and only the last five versions are kept there.

**Season editions** (for example *Winter V01*) are kept in the `season` folder. They are not counted in the normal versioning and never appear in the root folder.

---

## 3. Before you start

1. **Network:** your computer must reach the codec's IP address (HTTPS, port 443).
2. **Account:** you need a user on the codec with admin rights (Admin or Integrator).
3. **Certificate:** most codecs use a self-signed certificate. The browser refuses the connection until you accept it once:
   - Open `https://<codec-ip>/` in the **same browser** (Edge or Chrome) you use for the page.
   - Click *Advanced* → *Continue to …*.
   - When the connection fails, the page shows an **Accept certificate** button that does this for you.
4. **Open the page:** double-click the HTML file, or drag it into the browser.

> Tip: Cursor's built-in browser cannot accept self-signed certificates. Use Edge or Chrome.

---

## 4. General handling

- **Sections:** the page is split into sections. The default order is *Start here, Make a call, xAPI Monitor, IO Sources, Video Input Source, Monitor Roles, InCall Video Out Stream* and *Camera Control*. Selfview opens as a popup (see section 13).
- **All sections start folded** (except *Start here*) every time the page is opened or reloaded. The open/folded state is not remembered.
- **Fold / Unfold:** the **Fold** / **Unfold** button in a section header hides or shows its content. The label shows what the next click does. While the section is open, the button reads **Fold** and is **blue**; while it is folded, it reads **Unfold** and has the normal grey colour. *Start here* has no fold button and always stays open.
- **Pop out:** every section except *Start here* also has a **Pop out** button (see section 14). **Pop out** has the normal grey colour; while the section is in its own window, the button reads **Bring back** and is **blue**.
- **Reorder:** drag a section by the **☰** handle in front of its title and drop it where you want it. With the keyboard, focus the handle and use ↑ / ↓. Your order is remembered in the browser. **Reset section order** (in *Start here*) restores the default order.
- **Instant apply:** almost every change (dropdowns, switches, drag and drop) is sent to the codec immediately. There is no separate "Save". Exceptions are marked in the sections below (for example *Video Input Source* waits for **Send command**; **Clear selection & reset** there also sends a command).
- **Touch screens:** wherever drag and drop is used, you can also tap the item first and then tap the target.
- **Demo mode:** tick *Demo mode* in the login to try everything without a codec. Nothing is sent; the xAPI Monitor shows the commands as *demo*.

---

## 5. Start here

The **Pin** switch next to the title keeps *Start here* at the top of the window while you scroll (the label then reads **Pinned**). The other sections scroll underneath it. The setting is remembered. *(In the winter edition a **Snow** switch sits next to the title as well, see section 15.)*

### Login

| Field | Meaning |
|---|---|
| Device address | IP address or host name of the codec |
| User / Password | Codec account. The password is never stored or logged. The small **eye** inside the field shows (open eye) or hides (closed eye) the password; it starts hidden. |
| Protocol | `wss (encrypted)` – recommended. `ws (unencrypted)` only if the codec allows it. |
| Demo mode | Try the page without a codec. |

**One button for login and logout**, at the right edge of the Login box:

- **green "Login"** – you are not connected. Click it to connect.
- **red "Logout"** – you are connected. Click it to end the session.

Pressing Enter in a field logs you in; while you are connected it does nothing, so you cannot log out by accident. When the connection fails because of the certificate, an **Accept certificate** button appears to the left of the Login button.

The two **lamps** next to "Login" show the session state: while a session is active they light up light green in turn. Without a session both lamps are grey. The line at the bottom of the Login box is the status line of the whole page: it shows the connection state and the result of every action.

### Four boxes

Below the Login box are four boxes in one row:

| Box | Button | What it does |
|---|---|---|
| **Be careful !** (red) | Restart | Restarts the device. A small popup asks **Are you sure?** with *Yes / No*. The connection drops; log in again when the device is back. |
| | Factory reset | After *Yes*, a second dark red popup warns that all data will be lost and the device returns to factory settings. Only the black **CONFIRM** button sends the reset (`xCommand SystemUnit FactoryReset Confirm: Yes`); **Cancel** stops. |
| **Graphical Interface** | Open Terminal | Starts an SSH session to the codec in MobaXterm (via an `ssh://` link). Type the password in the terminal. SSH must be enabled on the codec. |
| | Device Web GUI | Opens the web interface of the codec in a new browser window. Log in there with your codec account. Before you connect, it uses the address in the *Device address* field. |
| **Section Control** | Reset section order | Puts all sections back in their default order. |
| | Collapse all / Expand all | Folds or unfolds every section at once (sections that are popped out are skipped). |
| **Refresh** (green) | .. do it | Reloads all data from the codec without logging in again. |

Messages from these buttons appear in the small status box underneath.

---

## 6. Make a call

The two lamps in the header show the call state: while a call is active they flash **red** ("In call"); without a call both are grey ("No call").

1. Type a SIP address or number into **Address or name** and click **Dial**.
2. **Directory search:** type at least two letters of a name. A list with matching entries from the codec's directory appears.
   - The **Directory** dropdown has two choices. After login, the first entry shows the name of the Webex organisation the device is registered to (taken from its SIP address, e.g. `room@acme.rooms.webex.com` → *acme*); without Webex registration it shows *Corporate*. The second entry is **Recent calls**.
   - Pick an entry with the mouse, or with ↑ / ↓ and Enter. Escape closes the list.
   - The field shows the **name**; the number is dialled in the background (hover to see it).
3. **Recent calls:** choosing **Recent calls** in the *Directory* dropdown opens a popup with the calls stored on the device (direction, name or address, time).
   - Click an entry to call it straight away.
   - **Reload** reads the list from the device again; **Close** closes the popup. If there are no calls, the popup says *empty*.
   - If you are not connected, the popup tells you to connect first. After closing it, the dropdown shows the previous directory, so you can choose *Recent calls* again at any time.
4. **Bandwidth:** call rate; *Default (device)* uses the codec setting.
5. During a call the red **Disconnect** button appears, and the line below shows the call status. A **Selfview** button opens the Selfview popup.
6. **Microphone button** (dark button with a microphone icon) mutes and unmutes the microphones of the device:
   - **green microphone** – microphones on; click to mute,
   - **red crossed-out microphone** – muted; click to unmute,
   - **light grey microphone** – no active call; the button is not available.
   A mute on the touch panel or remote control is shown here too.
7. **Share content** (only during a call): choose a source in the dropdown and click **Share content**. The dropdown lists only sources that are connected right now. Click the button again to stop sharing. Sharing started on the touch panel is shown here too.

---

## 7. xAPI Monitor

Shows, in CLI syntax, every xAPI call the page sends and every change the codec reports. Useful for learning the xAPI or for building macros.

- **→** sent by this page, **←** reported by the codec, **✓** answered, **✗** error (with response time). The password is never shown.
- **Filters:** Commands, Configuration, Status reads.
- **Feedback: Off / On** – when **On** (green), the codec reports *every* change: touch panel, buttons, cables, calls, volume … When **Off**, the codec is told to stop sending it.
- **Pause** stops the list from scrolling, **Clear** empties it, **Copy** copies it to the clipboard.
- **Float** turns the monitor into a floating window inside the page that stays visible while you scroll:
  - **Move:** drag its title bar. The window always stays inside the browser window.
  - **Resize:** drag its lower right corner. The log grows with the window.
  - **Reset:** double-click the title to put it back in the lower right corner.
  - Position and size are remembered. **Dock** puts the monitor back into the page.

> *Float* keeps the monitor inside the page. **Pop out** (header button, section 14) opens it in its own browser window.

---

## 8. IO Sources

Overview of the codec's inputs and outputs.

- **Inputs:** connector, type and connection status.
- **Outputs:** connector, type/resolution and **Monitor role**. Choosing a role in the dropdown sets it on the codec immediately.
- **Active only** switches (one for inputs, one for outputs): off = only connected inputs/outputs, on = all.
- **Pop out** opens a live copy of this section in a new window; the section also stays in the main window (see section 14).

---

## 9. Video Input Source

Sets the main video source with `xCommand Video Input SetMainVideoSource`, at any time (also outside a call). **Nothing is sent until you click Send command.** The exceptions are the **Selfview** button (step 2) and **Clear selection & reset** (step 6), which act immediately.

1. **Identify by:** *ConnectorId* (the physical connector) or *SourceId* (the logical source). With *SourceId*, **AirPlay** and **Miracast** are offered as well.
2. **Selfview:** a button of its own between *Identify by* and *Layout*. Click it to switch the selfview of the connected device on or off straight away (`xCommand Video Selfview Set Mode: On` / `Off`; the other selfview settings stay as they are). The button is **blue** while the selfview is on and black while it is off. It also follows changes made elsewhere, for example in the Selfview popup or on the touch panel.
3. **Inputs** (list below the preview): click an input to put it into the next free slot; click it again to remove it. You can also drag an input onto a slot or onto the preview, and drag a filled slot onto another slot to swap them. Up to four inputs can be combined. **Slot 1 is the main picture.** The dot shows whether an input is connected.
4. **Layout:** *Not sent* (default: the codec keeps its current layout; the preview then shows Equal), *Equal* (same-sized images, at most four), *PIP* (picture in picture, exactly two inputs) or *Prominent* (the first input large, the others smaller). The preview shows the result.
5. **PIP size** (appears when the *PIP* layout is chosen): two buttons, **Auto** (default, blue when active) and **Large**. The chosen button is blue, the other one is black; click the other button to switch. The **PIP position** is set in the preview: click a corner or drag the small picture (default: lower right). PIP size and position are only sent with the *PIP* layout.
6. The line below shows the command in CLI syntax. **Send command** sends it. **Clear selection & reset** removes all chosen inputs, sets layout and PIP size back to their defaults, and also sets the device back to its original setup: it sends `xCommand Video Input SetMainVideoSource SourceId: 1` straight away (always with SourceId 1, whichever *Identify by* is chosen). The result appears in the status line and in the xAPI Monitor.

The last line shows the current main video source reported by the codec; it also updates when the source is changed elsewhere.

---

## 10. Monitor Roles

A picture of all screens (outputs) with their role and routed source.

- **Set a role:** click a role button directly on the monitor (First, Second, Third, PresentationOnly, Recorder, Auto …). Screens with the same role show the same picture. Which roles are offered depends on the device (for example Room Bar: Auto, Single, Dual, DualPresentationOnly; Codec Pro, Codec EQ and Room Kit EQ also Triple and TriplePresentationOnly).
- **Route a source:** drag a source from **Sources** onto the picture area of a monitor (on touch screens: tap the source, then tap the monitor).
- **Clear source:** removes the routed source from that output again.

---

## 11. InCall Video Out Stream

*Only visible while the codec is in a call.*

Defines the main video sent to the far end. Every change is sent straight away.

1. Choose a **Layout**: *Equal*, *PIP* or *Prominent*.
2. Drag sources onto the **slots** (up to four; PIP uses two). Slot 1 is the main picture.
   - Drag a filled slot onto another slot to swap them.
   - **✕** removes a source from a slot.
3. In PIP layout, set **PIP position** and **PIP size** (Auto/Large), or drag the small picture in the preview.
4. **Mute outgoing video** stops sending video to the far end.
5. **Apply** sends the composition again.

---

## 12. Camera Control

The section starts with the **SpeakerTrack behavior** box, followed by one card per camera and a **Presets** card.

### SpeakerTrack behavior

The box shows one button for each camera behavior the connected device supports. The page asks the codec which behaviors it accepts; if the codec does not tell, it uses the list for the product:

| Device | Behaviors |
|---|---|
| Desk Pro G2 | Dynamic, Portrait (sends `Behavior: Desktop`), Group (sends `Behavior: BestOverview`), Frames |
| Other Desk series | Best overview, Manual |
| Room Bar, Room Panorama, Board Pro | Best overview, Closeup, Frames, Dynamic, Manual |
| Room Bar Pro, Room Kit EQX, Codec EQ, Codec Pro, Room 70 G2, Board Pro G2 | the same, plus Group and speaker |

- **Click a behavior** to activate it on the device. The active behavior is highlighted, also when it is changed on the touch panel. Hover a button for a short description.
- **Reset to default (…)** activates the default behavior of the device (`Cameras SpeakerTrack DefaultBehavior`; *Auto* means Best overview). The button shows which behavior it will set.
- **Selfview** opens the Selfview popup (see section 13).
- The line below shows the active behavior and whether SpeakerTrack is available. Automatic framing only works when SpeakerTrack is available.

### Camera cards

- **▲ ▼ ◀ ▶** – hold the button to pan/tilt; release to stop.
- **⌂** – home position (Pan 0, Tilt 0, Zoom 0).
- **Zoom + / Zoom –** – hold to zoom.
- **Camera presets** (small buttons on the card): click a number to recall, double-click to reset, click **+** to store the current position in a free preset.

### Presets card (whole device, IDs 1–35)

- Colours: grey = empty, yellow = stored, green = selected.
- Click a number to recall, double-click to reset (you are asked to confirm).
- **Store current position:** choose camera and preset number, then click **Set Preset**. If the preset is already stored you are asked before it is overwritten.

---

## 13. Selfview (popup)

Open it with **Selfview** in the SpeakerTrack behavior box (or in *Make a call* during a call). Close it with **Close**, the Esc key, or a click outside the popup. The popup can be dragged by its title bar.

- **Selfview** switch: on/off.
- **Fullscreen** switch: on/off.
- **Monitor role:** on which screen selfview appears. Only roles the device supports are listed. Roles that no connected monitor uses are dimmed and marked *(no monitor)*; selfview would not be visible there, and the page warns you if you choose one.
- **PIP position:** where the small picture sits.
- **Drag and drop:** drag the selfview tile in the preview to any of the nine positions, onto the centre for fullscreen, or onto a role button.
- **Preset:** buttons 1 to 8 recall the camera presets of the device.
- **Apply** sends the current settings again.
- The status line at the bottom of the popup shows the result of each change.

---

## 14. Pop out: sections in their own window

Every section except *Start here* has a **Pop out** button in its header, next to **Fold / Unfold**. Use it to put a section on a second monitor, for example the xAPI Monitor next to Camera Control.

- **Moves the section:** the content moves into a new browser window and stays fully usable there (buttons, drag and drop, camera controls, the xAPI log). It uses the same login, so no second login is needed.
- **In the main window:** the header stays, with a note that the section is open in a separate window. The button now reads **Bring back** and turns blue. The **Fold** button is greyed out.
- **Bring back** (or closing the window) returns the content to the page and restores the fold state it had before.
- The window follows the **Light / Dark** setting.
- **IO Sources** is different: it opens a *live copy*; the section stays visible in the main window as well.
- The first time, the browser may block the new window. Allow pop-ups for the page.
- **Limits:** the Recent calls list, the Selfview popup and the Restart / Factory reset confirmations still open in the main window. Keep the main window at least partly visible, because the page's code runs there.

---

## 15. Appearance and the winter edition

- **Light / Dark:** use the **Light / Dark** switch on the right of the title. The page remembers your choice; the first time, it follows the light or dark mode of your operating system.
- **Design:** the page follows Apple's design guidelines: soft cards, a translucent title bar that stays at the top while you scroll, instant press feedback on buttons and iOS-style switches. It respects the Windows settings for fewer animations, less transparency and higher contrast.
- **Winter edition:** `season/RoomOS-control-Winter-V01.html` is the same page in an icy winter look (a snowflake before the title, a blue sky in light mode, a deep blue night in dark mode). The small **Snow** switch next to the *Start here* title lets snowflakes fall slowly down the page; switch it off again to stop them. The setting is remembered. The winter edition is based on V1.12.020 and is not updated with the normal page automatically.

---

## 16. Upload to GitHub: `**hochladen`

The project folder is connected to https://github.com/mthissen-cisco/roomos-control (branch `main`).

- **Trigger:** write **`**hochladen`** in the Cursor chat of this project. The assistant then runs `sync-github.ps1`: it checks that the folder is the right repository, scans changed files for passwords or keys, commits everything (including the `season` folder), pushes to GitHub and refreshes the separate clone in `C:\Users\mthissen\GitHub\roomos-control`.
- **Options:** `**hochladen <text>` uses your text as the commit message. `**hochladen dry` only shows what would be uploaded.
- **Approval:** the push goes straight to `main`, so Cursor may ask you to approve it.
- **The repository is public.** Never put passwords, tokens or keys into this folder.

---

## 17. Troubleshooting

| Problem | Likely cause / fix |
|---|---|
| Login fails, or browser shows `ERR_FAILED` / certificate error | Accept the codec certificate first (see section 3) in the same browser, or use the **Accept certificate** button. |
| "Login refused" | Wrong user/password, or the user has no Admin or Integrator role. After several wrong attempts the account is locked for a while. |
| The button says **Logout**, but I want to log in again | Click **Logout** first, then **Login**. |
| InCall Video Out Stream section missing | It is only shown during an active call. |
| Share content button missing | It is only shown during an active call. |
| Share content dropdown says "No active source" | No input is connected right now. Connect a laptop or other source. |
| Recent calls popup says to connect first | You are not logged in. Log in, then choose *Recent calls* again. |
| Selfview not visible on a screen | The chosen monitor role is not used by any connected monitor. Choose a role that is not dimmed. |
| Camera behavior button does nothing | SpeakerTrack is not available (check `xConfiguration Cameras SpeakerTrack Mode`), or the codec software does not support this behavior; the status line shows the codec's reason. |
| Open Terminal does nothing | MobaXterm is not installed or not registered for `ssh://` links, or SSH is disabled on the codec. |
| Device Web GUI shows a certificate warning | Accept the codec certificate (see section 3). |
| xAPI Monitor stays empty | Check the filters and Pause, and switch **Feedback** on to see codec changes. |
| Clear selection & reset in Video Input Source reports an error | The selection was cleared, but the device refused `SetMainVideoSource SourceId: 1`; the status line shows the reason. |
| Send command is greyed out in Video Input Source | No input chosen, or layout *PIP* with more or fewer than two inputs. |
| PIP size buttons missing in Video Input Source | They appear only when the layout *PIP* is chosen. |
| Selfview button in Video Input Source is greyed out | You are not logged in. |
| Pop out does nothing | The browser blocked the new window. Allow pop-ups for the page. |
| A popped-out section is gone | Press **Bring back** in its header, or close its window. |
| Section order messed up | *Start here* → **Reset section order**. |
| `**hochladen` stops with "possible credentials" | A changed file contains something that looks like a password or key. Remove it, then try again. |

---

## Latest update

**V1.12.024 – 21 December 2026**

- **Video Input Source:** the control panel on the left now has three sub-sections: **Identify by**, **Selfview** and **Layout** (with **PIP size** appearing under *Layout* when PIP is chosen).
  - The new **Selfview** button switches the selfview of the connected device on or off (`xCommand Video Selfview Set Mode`). It is blue while the selfview is on and stays in sync with the Selfview popup.
- **Word manual:** rebuilt as `RoomOS-Control-User-Manual-V1.12.024.docx` in `document store/User Manuals` (the oldest manual, V1.11.000, was removed to keep five).

**V1.12.023 – 21 December 2026**

- **Section buttons:** the colours now show the state at a glance.
  - **Fold / Unfold:** **Fold** (section open) is **blue**; **Unfold** (section folded) keeps the normal grey colour.
  - **Pop out / Bring back:** **Pop out** keeps the normal grey colour; **Bring back** (section is in its own window) is **blue**.
  - This applies to all sections with these buttons. The greyed-out Fold button of a popped-out section stays grey. IO Sources keeps **Pop out** grey, because its window is only a live copy.
- **Word manual:** rebuilt as `RoomOS-Control-User-Manual-V1.12.023.docx` in `document store/User Manuals`.

**V1.12.022 – 21 December 2026**

- **Video Input Source:**
  - **PIP size** is now a pair of buttons, **Auto** (default) and **Large**: the active one is blue, the other black. They only appear with the *PIP* layout.
  - The **PIP position** dropdown is gone; the position is set in the preview (click a corner or drag the small picture).
  - **Clear selection** is renamed **Clear selection & reset**: it also sets layout and PIP size back to their defaults.
- **Older versions:** `old HTML files` keeps only the 5 newest versions; `new-version.ps1` removes older ones automatically.
- **Word manual:** rebuilt as `RoomOS-Control-User-Manual-V1.12.022.docx` in `document store/User Manuals`.

**V1.12.021 – 21 December 2026**

- **Video Input Source:** the **Clear selection** button also resets the device: it sends `xCommand Video Input SetMainVideoSource SourceId: 1`, which sets the video system back to its original setup.

**Recent changes** (full list: `document store/change log.md`)

| Version | Date | Change |
|---|---|---|
| V1.12.024 | 21.12.2026 | Video Input Source: new Selfview button (selfview on / off) |
| V1.12.023 | 21.12.2026 | Fold and Bring back buttons are blue; Unfold and Pop out keep the normal colour |
| V1.12.022 | 21.12.2026 | Video Input Source: PIP size buttons Auto / Large, PIP position only in the preview, **Clear selection & reset** |
| V1.12.021 | 21.12.2026 | Video Input Source: Clear selection also sends `SetMainVideoSource SourceId: 1` |
| V1.12.020 | 18.12.2026 | Red in-call lamp |
| V1.12.019 | 17.12.2026 | Pop out and Fold / Unfold buttons for all sections except Start here; xAPI Monitor button renamed **Float** |
| V1.12.018 | 17.12.2026 | IO Sources: separate Fold / Unfold and Pop out buttons |
| V1.12.017 | 17.12.2026 | IO Sources opens in a live-copy window (test) |
| V1.12.016 | 16.12.2026 | Connect and Disconnect combined into one green Login / red Logout button |
| V1.12.014–015 | 16.12.2026 | Connect button green when connected; red Disconnect button placed in the Login row |
| V1.12.013 | 11.12.2026 | Redesign following the Apple design guidelines |
| V1.12.012 | 09.12.2026 | All sections start folded |
| V1.12.009–011 | 08.12.2026 | Recent calls popup in Make a call |
| V1.12.008 | 08.12.2026 | SpeakerTrack behavior moved into Camera Control |
| V1.12.006–007 | 08.12.2026 | Desk Pro G2: Portrait sends `Desktop`, Group sends `BestOverview` |
| V1.12.001–005 | 07.12.2026 | Light / Dark theme, password eye, new order and colours in Start here |
| V1.12.000 | 04.12.2026 | Versioning system and version bubble; Pin, Be careful !, Make a call rename |

---

| Owner | Page version | README updated |
|---|---|---|
| mthissen | V1.12.024 | 21 December 2026 |
