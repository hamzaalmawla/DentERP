# Connect a clinic's PC to DentERP (Nanopix Bridge)

The X-ray sensor is connected to a PC in the clinic. **Nanopix Bridge** runs on that PC and sends each
exported image to DentERP. The image is then in the app for the students who sit in the clinic and for the
clinic's supervisors. The phones and the PC need no common Wi-Fi, but the PC needs internet.

Do this once for each clinic that has a sensor. You need the PC, a super admin of the dashboard and about ten
minutes. Not tried on a real clinic PC yet: that is T-FEVP4P6X7K9MA.

## 1. Make the upload key (dashboard)

Nanopix Bridge must be installed on the PC already (its own guide: `CLINIC_PC_SETUP.md` in the bridge's
project).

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
   > the server answers with a redirect. The bridge takes that for a success: its log says `Synced`, but the image
   > never arrives and is not sent again.
4. Click **Save**.

### Two values that are not on the screen

By default the bridge asks `1.1.1.1` whether there is internet, and it gives an image up after 8 failed
attempts, a little more than an hour. If the DentERP server is down for longer, images stay on the PC. Two
values change that:

1. Right-click the tooth icon next to the clock and choose **Quit**.
2. Paste `%APPDATA%\NanopixBridge\` into the Explorer address bar and open `config.json` in Notepad.
3. In the part `"cloud"`, change these two lines and keep the commas:

   ```json
   "connectivity_host": "<domain>",
   "max_attempts": 100,
   ```

   `<domain>` is here only the name, without `https://`.
4. Save, close Notepad and start Nanopix Bridge again.

Now the bridge waits while the server cannot be reached, without using up attempts. If the server answers but
with an error, it tries for about four days. `config.json` holds the key: do not copy the file to another PC
and do not send it to anybody.

**Export…** and **Import…** in the bridge's settings do not carry these two values over. Change them on each PC.

## 4. Try it

1. Seat a student in the clinic (app → **Chairs now**, or dashboard → **Scheduling → Chairs now**).
2. Export an image in Nanopix, or copy a small `.jpg` into `C:\Nanopix_Exports`.
3. In the app the student opens a step or the X-ray step of a diagnosis and taps **From the X-ray sensor**.
   A supervisor of the clinic opens **Clinic today → sensor images**.
4. The image is there within a few seconds. Remove the test image as the supervisor.

An image waits on the server for 24 hours (to be confirmed by the clinic) and is then deleted. An image that a
student or supervisor attached stays with the patient.

## 5. A new key

Make one when the PC is replaced or lost, or when somebody may have seen the key.

1. Make the key as in section 1. **The old key stops at once.**
2. Put the new key in the bridge's settings and save.
3. Images exported between the two were refused, and the bridge does not try those again by itself. On the PC open
   `http://127.0.0.1:8080/test` and click **Retry failed uploads**.

## 6. When an image does not arrive

Open **Nanopix Bridge → Logs** (or `%APPDATA%\NanopixBridge\logs\bridge.log`) and look for `Cloud sync of`.

| In the log | Meaning | What to do |
| --- | --- | --- |
| `Internet unavailable` | The server or the internet cannot be reached | Check the internet; the images wait |
| `HTTP 403` and `sensor_key_invalid` | The key is wrong or was replaced | Section 5, steps 2 and 3 |
| `HTTP 400` and `unsupported_file_type` | Not a JPEG or PNG | Change the export format in Nanopix and export again |
| `HTTP 400` and `file_too_large` | More than 20 MB | Export smaller |
| `HTTP 404` | The upload URL is wrong | Compare it with section 3 |
| `Synced ...` but nothing in the app | Usually it arrived | The student must sit on a chair of **this** clinic now; an image older than 24 hours is gone. If nobody sees any image, check the upload URL (section 3) |

After fixing a cause with `HTTP 4..`, use **Retry failed uploads** (section 5, step 3).
