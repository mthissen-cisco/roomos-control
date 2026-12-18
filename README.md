# RoomOS Control – User Manual (Version 1.3)

RoomOS Control is a web page for operating a Cisco RoomOS codec (Room Bar, Room Kit, Codec Pro, Codec EQ …) directly from your browser. It talks to the codec through the xAPI over a secure WebSocket connection.

The page is a single file, `RoomOS-control-V1.MM.NNN.html` (for example `RoomOS-control-V1.12.001.html`). The version is shown as a bubble next to the title. Older versions are kept in the `old version` folder.

The page has a light theme (white and blue) and a dark theme. Use the **Light / Dark** switch on the right of the title to change it. The page remembers your choice; the first time, it follows the light or dark mode of your operating system.

---

## 1. Before you start

1. **Network:** your computer must reach the codec's IP address (HTTPS, port 443).
2. **Account:** you need a user on the codec with admin rights.
3. **Certificate:** most codecs use a self-signed certificate. The browser refuses the connection until you accept it once:
   - Open `https://<codec-ip>/` in the **same browser** (Edge or Chrome) you will use for the page.
   - Click *Advanced* → *Continue to …*.
   - The page also shows an **Accept certificate** button when the connection fails, which opens this tab for you.
4. **Open the page:** double-click the HTML file, or drag it into the browser.

> Tip: Cursor's built-in browser cannot accept self-signed certificates. Use Edge or Chrome.

---

## 2. General handling

- **Sections:** the page is split into sections. The default order is Start here, Connection, xAPI Monitor, IO Sources, Video Input Source, Monitor Roles, InCall Video Out Stream and Camera Control. Selfview opens as a popup from Camera Control (see section 12).
- **Fold / unfold:** the switch next to a section title hides or shows its content. The page remembers which sections are open. *InCall Video Out Stream* always starts folded.
- **Reorder:** drag a section by the **☰** handle in front of its title and drop it where you want it. With the keyboard, focus the handle and use the arrow keys ↑ / ↓. Your order is remembered in the browser.
- **Instant apply:** almost every change (dropdowns, switches, drag & drop) is sent to the codec immediately. There is no separate "Save".
- **Touch screens:** wherever drag & drop is used, you can also tap the item first and then tap the target.

---

## 3. Start here

The **Pin** switch next to the title keeps *Start here* at the top of the window while you scroll (the label then reads **Pinned**). The other sections scroll underneath it. Switch it off and *Start here* scrolls with the page again. The setting is remembered.

### Login

The Login box sits at the top of *Start here*.

| Field | Meaning |
|---|---|
| Device address | IP address or host name of the codec |
| User / Password | Codec account. The password is never stored or logged. |
| Protocol | `wss (encrypted)` – recommended. `ws (unencrypted)` only if the codec allows it. |
| Demo mode | Try the page without a codec. Nothing is sent. |

Click **Connect**. The two lamps next to "Login" show the session state: while a session is active they light up light green in turn, like a signal panel. Without a session both lamps are grey. **Log out** ends the session.

The line at the bottom of the Login box is the status line of the whole page: it shows the connection state ("Connected …" / "Not connected.") and the result of every action.

### Tools

Below the Login box are three boxes side by side:

| Box | Button | What it does |
|---|---|---|
| Refresh | Refresh | Reloads all data from the codec without logging in again |
| Graphical Interface | Open Terminal | Starts an SSH session to the codec in MobaXterm (via an `ssh://` link). Type the password in the terminal. SSH must be enabled on the codec. |
| Graphical Interface | Device Web GUI | Opens the web interface of the codec in a new browser window. Log in there with your codec account. Before you connect, it uses the address in the *Device address* field. |
| Section Control | Reset section order | Puts all sections back in their default order |
| Section Control | Collapse all / Expand all | Folds or unfolds every section at once |

Messages from these buttons appear in the small status box underneath.

---

## 4. Connection

The fold switch next to the title hides *Calling*. The login is in *Start here* (see section 3).

### Calling

The two lamps next to "Calling" show the call state: while a call is active they light up blue in turn ("In call"); without a call both are grey ("No call"). The buttons (Dial, Disconnect, microphone, share source and Share content) sit in their own box, and the call status ("Connected: **_name_**") in a box below it.

1. Type a SIP address or number into **Address or name** and click **Dial**.
2. **Directory search:** type at least two letters of a name. A list with matching entries from the codec's directory appears.
   - Choose the **organisation directory** or **Local** in the *Directory* dropdown. After login, the first entry shows the name of the Webex organisation the device is registered to (taken from its SIP address, e.g. `room@acme.rooms.webex.com` → *acme*). Without Webex registration it shows *Corporate*.
   - Pick an entry with the mouse, or with ↑ / ↓ and Enter. Escape closes the list.
   - The field shows the **name**; the number is dialled in the background (hover to see it).
3. **Bandwidth:** call rate, *Default (device)* uses the codec setting.
4. During a call the **Disconnect** button appears, and the line below shows the call status.
5. **Microphone button** (dark button with a microphone icon) mutes and unmutes the microphones of the device:
   - **green microphone** – microphones on; click to mute,
   - **red crossed-out microphone** – muted; click to unmute,
   - **light grey microphone** – no active call; the button is not available.
   A mute on the touch panel or remote control is shown here too.
6. **Share content** (only during a call): choose a source in the dropdown and click **Share content**. The dropdown lists only sources that are connected right now. Click the button again to stop sharing. Sharing started on the touch panel is shown here too.

---

## 5. xAPI Monitor

Shows, in CLI syntax, every xAPI call the page sends and every change the codec reports. Useful for learning the xAPI or for building macros.

- **→** sent by this page, **←** reported by the codec, **✓** answered, **✗** error (with response time).
- **Filters:** Commands, Configuration, Status reads.
- **Feedback: Off / On** – when **On** (green), the codec reports *every* change: touch panel, buttons, cables, calls, volume … When **Off** (dark), the codec is told to stop sending it.
- **Pause** stops the list from scrolling, **Clear** empties it, **Copy** copies it to the clipboard.
- **Pop out** turns the monitor into a floating window that stays visible while you scroll:
  - **Move:** drag its title bar. The window always stays inside the browser window.
  - **Resize:** drag its lower right corner. The log grows with the window.
  - **Reset:** double-click the title to put it back in the lower right corner.
  - Position and size are remembered for the next Pop out. **Dock** puts the monitor back into the page.

---

## 6. IO Sources

Overview of the codec's inputs and outputs.

- **Inputs:** connector, type and connection status.
- **Outputs:** connector, type/resolution and **Monitor role**. Choosing a role in the dropdown sets it on the codec immediately.
- **Active only** switch: off = only connected inputs/outputs, on = all.

---

## 7. Video Input Source

Sets the main video source with `xCommand Video Input SetMainVideoSource`, at any time (also outside a call). The section follows the parameters of the command:

1. **ConnectorId / SourceId:** choose how the input is identified – by the physical connector, or by the logical source. With *SourceId*, **AirPlay** and **Miracast** are offered as well.
2. **Inputs:** click the inputs in the order you want them. The number on a button shows its position; **1** is the main picture. Click again to remove it. Up to four inputs can be combined. The dot shows whether the input is connected.
3. **Layout:** *Equal* (same-sized images, at most four), *PIP* (picture in picture, exactly two inputs) or *Prominent* (the first input large, the others smaller below). *– not sent –* leaves the parameter out.
4. **PIPPosition** (LowerLeft, LowerRight, UpperLeft, UpperRight) and **PIPSize** (Auto, Large) for a composed picture, or *– not sent –*.
5. The line below shows the command in CLI syntax. **Send command** sends it; **Clear selection** removes all chosen inputs.

The last line shows the current main video source reported by the codec (`xStatus Video Input MainVideoSource`); it also updates when the source is changed elsewhere.

---

## 8. Monitor Roles

A picture of all screens (outputs) with their role and routed source.

- **Set a role:** click a role button directly on the monitor (First, Second, Third, PresentationOnly, Recorder, Auto …). Screens with the same role show the same picture.
- **Route a source:** drag a source from **Sources** onto the picture area of a monitor.
- **Clear source:** removes the routed source from that output again.

---

## 9. InCall Video Out Stream

*Only visible while the codec is in a call.*

Defines the main video sent to the far end.

1. Choose a **Layout**: *Equal*, *PIP* or *Prominent*.
2. Drag sources onto the **slots** (up to four; PIP uses two). Slot 1 is the main picture.
   - Drag a filled slot onto another slot to swap them.
   - **✕** removes a source from a slot.
3. In PIP layout, set **PIP position** and **PIP size** (Auto/Large), or drag the small picture in the preview.
4. **Mute outgoing video** stops sending video to the far end.
5. **Apply** sends the composition again.

---

## 10. Camera Control

The section starts with the **SpeakerTrack behavior** box (see section 11), followed by one card per camera:

- **▲ ▼ ◀ ▶** – hold the button to pan/tilt; release to stop.
- **⌂** – home position (Pan 0, Tilt 0, Zoom 0).
- **Zoom + / Zoom –** – hold to zoom.
- **Camera presets** (small buttons on the card): click a number to recall, double-click to reset, click **+** to store the current position in a free preset.

**Presets** card (whole device, IDs 1–35):

- Colours: grey = empty, yellow = stored, green = selected.
- Click a number to recall, double-click to reset (you are asked to confirm).
- **Store current position:** choose camera and preset number, then click **Set Preset**.

---

## 11. SpeakerTrack behavior (in Camera Control)

The **SpeakerTrack behavior** box at the top of Camera Control shows one button for each camera behavior the connected device supports. The page asks the codec which behaviors it accepts; if the codec does not tell, it uses the list for the product:

| Device | Behaviors |
|---|---|
| Desk Pro G2 | Dynamic, Portrait (sends `Behavior: Desktop`), Group (sends `Behavior: BestOverview`), Frames |
| Other Desk series | Best overview, Manual |
| Room Bar, Room Panorama, Board Pro | Best overview, Closeup, Frames, Dynamic, Manual |
| Room Bar Pro, Room Kit EQX, Codec EQ, Codec Pro, Room 70 G2, Board Pro G2 | the same, plus Group and speaker |

- **Click a behavior** to activate it on the device. The active behavior is highlighted, also when it is changed on the touch panel. Hover a button for a short description.
- **Reset to default (…)** activates the default behavior of the device (`Cameras SpeakerTrack DefaultBehavior`; *Auto* means Best overview). The button shows which behavior it will set.
- **Selfview** opens the Selfview popup (see section 12).
- The line below shows the active behavior and whether SpeakerTrack is available. Automatic framing only works when SpeakerTrack is available.

---

## 12. Selfview (popup)

Open it with **Selfview** in the SpeakerTrack behavior box of Camera Control. Close it with **Close**, the Esc key, or a click outside the popup.

- **Selfview** switch: on/off.
- **Fullscreen** switch: on/off.
- **Monitor role:** on which screen selfview appears. Only roles the device supports are listed. Roles that no connected monitor uses are dimmed and marked *(no monitor)*; selfview would not be visible there, and the page warns you if you choose one.
- **PIP position:** where the small picture sits.
- **Drag & drop:** drag the selfview tile in the preview to any of the nine positions, onto the centre for fullscreen, or onto a role button.
- **Apply** sends the current settings again.
- The status line at the bottom of the popup shows the result of each change.

---

## 13. Troubleshooting

| Problem | Likely cause / fix |
|---|---|
| Connect fails, or browser shows `ERR_FAILED` / certificate error | Accept the codec certificate first (see section 1) in the same browser. |
| "Login failed" | Wrong user/password, or user has no admin rights. |
| InCall Video Out Stream section missing | It is only shown during an active call. |
| Share content button missing | It is only shown during an active call. |
| Share content dropdown says "No active source" | No input is connected right now. Connect a laptop or other source. |
| Selfview not visible on a screen | The chosen monitor role is not used by any connected monitor. Choose a role that is not dimmed. |
| Camera behavior button does nothing | SpeakerTrack is not available (check `xConfiguration Cameras SpeakerTrack Mode`), or the codec software does not support this behavior; the status line shows the codec's reason. |
| Open Terminal does nothing | MobaXterm is not installed or not registered for `ssh://` links, or SSH is disabled on the codec. |
| Device Web GUI shows a certificate warning | Accept the codec certificate (see section 1). |
| xAPI Monitor stays empty | Check the filters, Pause, and switch **Feedback** on to see codec changes. |
| Send command is greyed out in Video Input Source | No input chosen, or layout *PIP* with more or fewer than two inputs. |
| Section order messed up | Start here → **Reset section order**. |

---

| Owner | Version | Last update |
|---|---|---|
| mthissen | 1.3 | 26 November 2026 |
