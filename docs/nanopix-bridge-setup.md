# Connect a clinic's PC to DentERP (Nanopix Bridge)

The X-ray sensor is connected to a PC in the clinic. **Nanopix Bridge** runs on that PC and sends each
exported image to DentERP. The image is then in the app for the students who sit in the clinic and for the
clinic's supervisors. The phones and the PC need no common Wi-Fi, but the PC needs internet.

Do this once for each clinic that has a sensor. You need the PC, a super admin of the dashboard and about ten
minutes. Not tried on a real clinic PC yet: that is T-FEVP4P6X7K9MA.

## 1. Make the upload key (dashboard)

Nanopix Bridge **1.3.1 or later** must be installed on the PC already (its own guide: `CLINIC_PC_SETUP.md` in
the bridge's project). The version is in the bridge's window, on the **Status** page. Versions up to 1.3.0 can
lose images when the server is down or the upload URL is wrong. From **1.4.0** the bridge also marks an image as
taken by itself when it is attached in the app (section 5). To upgrade, run the new installer over the old version
when no X-ray is being taken; the settings and the waiting list are kept.

1. Open **Facilities → Clinics** and the clinic.
2. Under **X-ray sensor**, fill in **Sensor bridge number** (Nanopix Bridge → Settings → Clinic) and **Sensor
   bridge pairing code** (Settings → Phones). DentERP makes no key without them.
3. Turn on **Make a new upload key** and save.
4. Copy the key that is shown. It is shown only once. The server keeps no readable copy of it.

The key says which clinic an image belongs to. So each clinic has its own key, and a key never goes on a
second clinic's PC. Do not send it by chat or e-mail; type or paste it on the PC itself.

## 2. Nanopix (the imaging program)

- Export folder: `C:\Nanopix_Exports`.
- Export format: **JPEG or PNG**. The server refuses DICOM, PDF and every other type.
- The file name is what the student sees in the list, so export with the patient's name, for example
  `Ahmad Khaled.jpg`.
- An image may have 20 MB at most.

## 3. Nanopix Bridge on the PC

> **Before the first time you turn the upload on:** the bridge then also sends the files it noticed earlier,
> not only new ones. On a PC that was already in use, make sure that is wanted.

1. Open **Nanopix Bridge → Settings**.
2. Watched folder: `C:\Nanopix_Exports`. Untick **All file types** and pick only `jpg`, `jpeg` and `png`.
3. **Cloud upload**:

   | Setting | Value | Name in `config.json` |
   | --- | --- | --- |
   | Provider | `rest` | `cloud.provider` |
   | Upload URL | `https://<domain>/api/v1/sensor-bridges/images/` (with the `/` at the end) | `cloud.rest_upload_url` |
   | Notify URL | empty | `cloud.rest_notify_url` |
   | API key | the key from section 1 | `cloud.rest_api_key` |

   `<domain>` is the address of the DentERP server (to be confirmed by the university).

   > **Check the upload URL letter by letter.** With `http://` in place of `https://`, or without the last `/`,
   > the server answers with a redirect and does not take the image. The bridge marks the image as failed and its
   > log shows the address the server redirects to. Correct the URL, save, and click **Retry failed uploads**
   > (section 6, step 3).
4. Click **Save**.

### When the server or the internet is down

Nothing to do: the images wait on the PC, and the bridge sends them by itself when the server is back. It asks
again about once a minute, for as long as it takes. Leave the image files in `C:\Nanopix_Exports` until then.

If the server answers but with an error of its own (`HTTP 500`), the bridge tries 8 times, a little more than an
hour, and then marks the image as failed. Once the server works again, click **Retry failed uploads** (section 6,
step 3).

### Only if the clinic's network blocks `1.1.1.1`

The bridge asks `1.1.1.1` (port 443) whether there is internet. If the network blocks that address, the log says
`Internet unavailable` although the internet works, and nothing is sent. Then let it ask the DentERP server
instead. This value is not on the screen:

1. Right-click the tooth icon next to the clock and choose **Quit**.
2. Paste `%APPDATA%\NanopixBridge\` into the Explorer address bar and open `config.json` in Notepad.
3. In the part `"cloud"`, change this line and keep the comma:

   ```json
   "connectivity_host": "<domain>",
   ```

   `<domain>` is here only the name, without `https://`.
4. Save, close Notepad and start Nanopix Bridge again.

`config.json` holds the key: do not copy the file to another PC and do not send it to anybody. **Export…** and
**Import…** in the bridge's settings do not carry this value over. Change it on each PC that needs it.

## 4. Try it

1. Seat a student in the clinic (app → **Chairs now**, or dashboard → **Scheduling → Chairs now**).
2. Export an image in Nanopix, or copy a small `.jpg` into `C:\Nanopix_Exports`.
3. In the app the student opens a step or the X-ray step of a diagnosis and taps **From the X-ray sensor**.
   A supervisor of the clinic opens **Clinic today → sensor images**.
4. The image is there within a few seconds.
5. Attach it to a test patient. Within 15 seconds its file on the PC moves to `Taken (backup)` and the patient
   leaves the bridge's **Waiting list** (tick **Show finished** to see them, marked done).
6. An image that was not attached: remove it as the supervisor.

An image waits on the server for 24 hours (to be confirmed by the clinic) and is then deleted. An image that a
student or supervisor attached stays with the patient.

## 5. Images taken in the app (1.4.0 or later)

Nobody has to press **Done** on the PC for an image that a student or supervisor attached in the app. While sent
images are waiting, the bridge asks the server every 5 seconds which ones were attached. There is nothing to set:
it uses the upload URL and the key of section 3.

- The file moves to `C:\Nanopix_Exports\Taken (backup)`. It is never erased.
- The patient is marked **Done** when all of their images were taken. With one image left they stay on the list.
- An image nobody attached stays **Waiting**.
- After an outage, or when the PC was off, the bridge catches up by itself.
- A file that is open in another program is moved once it is closed.

An image attached before the server had this function (29 December 2026) is not reported: press **Done** for it.

## 6. A new key

Make one when the PC is replaced or lost, or when somebody may have seen the key.

1. Make the key as in section 1. **The old key stops at once.**
2. Put the new key in the bridge's settings and save.
3. Images exported between the two were refused, and the bridge does not try those again by itself. On the PC open
   `http://127.0.0.1:8080/test` and click **Retry failed uploads**. This is the bridge's own test page; it opens only
   on that PC.

## 7. When an image does not arrive

Open **Nanopix Bridge → Logs** (or `%APPDATA%\NanopixBridge\logs\bridge.log`) and look for `Cloud sync of` and
`cloud server`.

| In the log | Meaning | What to do |
| --- | --- | --- |
| `Internet unavailable` | The internet cannot be reached, or the network blocks `1.1.1.1` | Check the internet; the images wait. If the internet works, see section 3 |
| `The cloud server is not available` | The DentERP server is down or cannot be reached | Nothing; the images wait. `The cloud server answers again` means it is back. If it never comes back, compare the upload URL with section 3 |
| `HTTP 301` or `HTTP 308` and `the server redirects to` | The upload URL is not exact | Correct it (section 3), then section 6, step 3 |
| `HTTP 403` and `sensor_key_invalid` | The key is wrong or was replaced | Section 6, steps 2 and 3 |
| `HTTP 400` and `unsupported_file_type` | Not a JPEG or PNG | Change the export format in Nanopix and export again |
| `HTTP 413`, or `HTTP 400` and `file_too_large` | More than 20 MB | Export smaller |
| `HTTP 404` | The upload URL is wrong | Compare it with section 3 |
| `HTTP 500` and `giving up` | The server had an error for more than an hour | Section 6, step 3, when the server works again |
| `Could not ask which images were taken in the app` | The image arrived, but the PC cannot learn that it was attached. The reason is at the end of the line; `HTTP 404` means the server is older than this function | Usually nothing: it asks again by itself. For `HTTP 403`: section 6, step 2 |
| `was taken in the app but could not be moved` | The file is open in another program | Close it there; the bridge tries again every few seconds |
| `Synced ...` but nothing in the app | Usually it arrived | The student must sit on a chair of **this** clinic now; an image older than 24 hours is gone. If nobody sees any image and the bridge is 1.3.0 or older, see below |

After fixing a cause with `HTTP 3..` or `HTTP 4..`, use **Retry failed uploads** (section 6, step 3).

**Images lost by 1.3.0 or older.** With a wrong upload URL those versions wrote `Synced` although the image never
arrived. 1.3.1 does not send these again by itself. Correct the URL, then copy the image into
`C:\Nanopix_Exports` under a slightly different name.
