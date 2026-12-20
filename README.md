# Gather — Smart Event Management & QR Check-In

A Flutter event-management app with a local SQLite database. Attendees can
discover campus events, filter by category or date, RSVP, and present a
generated QR pass. Organizers can manage events, verify passes at check-in, and
view registration and check-in analytics.

Organizers can display an event-wide check-in QR code on screen or export it as
a PDF. Attendees can scan the event QR with the camera or choose its image from
their gallery; organizers can also scan individual attendee passes.

## Run

```sh
flutter pub get
flutter run
```

The app creates `smart_events.db` on first launch and seeds starter accounts and
three upcoming campus events. Sign in using either account (password `123456`):

- Attendee: `attendee@campus.edu`
- Organizer: `organizer@campus.edu`

Use the sign-out control to switch roles on the same device. New attendee and
organizer accounts can also be created from the sign-in screen. Event posters
are stored as a local path or URL.

Live QR scanning requires camera access; attendees can also scan from their
gallery. The Android and iOS camera permissions are already configured.
Database operations and accounts are local to the device; this prototype does
not synchronize data between devices.
