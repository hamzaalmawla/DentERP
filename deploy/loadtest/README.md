# Load test: 300 users at once

Measures NFR-01 (95% of API answers within 1 second, patient search under 2 seconds) with the 300
users of NFR-02. The results so far are in
[T-8GN4KZPCEGTA1](../../tasks/phase-03-integration/T-8GN4KZPCEGTA1.md).

**Never on production.** It makes 300 accounts and hundreds of fake patients.

| File | What it is |
| --- | --- |
| `make_users.py` | Makes the 300 accounts through the application services, each student with a case to work on and a diagnosis in draft. Refuses to run on production settings |
| `load.js` | The scenario, for [k6](https://grafana.com/docs/k6/). k6 runs from its own Docker image and is not a dependency of the backend |

The users: 240 students, 35 supervisors, 10 technicians, 5 at reception and 10 screens with the live
chair board. Each one opens another screen about every 20 seconds, with the requests the app or the
dashboard makes for it. They read, save drafts, upload photos, send and approve steps, mark attendance,
seat students, report faults and register patients. They are logged in before the measured part, because
the app keeps its user logged in for 30 days. The login limits stay as they are: these logins are made two
at a time, below the 300 a minute one address may make.

## Run it

On staging, in the `deploy` folder of the stack, with `dc` as in the [runbook](../README.md). Tell the
testers first: the system is slow for about 10 minutes.

1. Back up, to go back to this state afterwards: `dc exec backup backup`.
2. Make the users, after `seed_demo`. It takes some minutes; `PROCESSES` is the number of CPUs to use.

   ```bash
   export LOAD_PASSWORD=$(openssl rand -hex 12)
   dc run --rm -e LOAD_PASSWORD -e PROCESSES=4 -v "$PWD/loadtest:/loadtest:ro" web python /loadtest/make_users.py
   ```

3. Put one or more photos of about 1 MB in a folder, JPEG, at most 2 MB. Never a real patient's.

4. Run k6 **on another computer**, so that it does not take the server's CPU. It needs this folder, the
   photos and `LOAD_PASSWORD`:

   ```bash
   docker run --rm -v "$PWD/loadtest:/loadtest:ro" -v "<photos>:/photos:ro" grafana/k6:1.8.0 run --quiet \
     -e BASE=https://<DOMAIN> -e LOAD_PASSWORD -e PHOTOS=/photos/photo-1.jpg /loadtest/load.js
   ```

   | Setting | Meaning |
   | --- | --- |
   | `-e SCALE=0.05 -e RAMP=15 -e HOLD=30` | a short try with a few users, first |
   | `-e MODE=burst` | 100 students log in within 10 seconds, instead. The other requests must stay within 1 second and no login may fail |
   | `-e PAUSE=40` | slower users |
   | `-e SEATING=0` | nobody opens the list of students to seat (T-31N0SAX3NRB50) |
   | `-e INSECURE=1` | accept a self-signed certificate |

5. On the server, meanwhile: `docker stats`.
6. Remove the load data: restore the backup of step 1 ([Restore](../README.md#restore)).

The table at the end shows the times in milliseconds: `login` for the logins and the first half minute,
`steady` with all 300 at work. The lines `PASS` and `FAIL` compare them with NFR-01.
