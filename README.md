# Gather — Smart Event Management & QR Check-In

Gather is a Flutter app for managing campus events and handling event entry.
Attendees can find events, register, and use QR codes for check-in. Organizers
can create and manage events, review attendance, scan attendee passes, and
export event or participant information as PDF.

The app stores accounts, events, and registrations in a local SQLite database
on the device. It is a prototype: data is not synchronized between devices or
through a server.

## What the app does

### Attendee

- Browse upcoming events and search by event, venue, or organizer.
- Filter by category or date.
- Register for an event and get a personal QR entry pass.
- View tickets and attendance history.
- Scan an event QR code to check in, using the camera or an image from the
  gallery.

### Organizer

- Create, edit, and delete events, including setting venue, date, and capacity.
- Review registration and check-in analytics.
- Show an event QR code on screen or share it as a PDF.
- Scan attendees' personal QR passes to check them in.
- Open **Participants** on an event to see joined attendees, registration and
  check-in times, sort the list, and share a multipage participants PDF.

## Screenshots

### Sign in

![Gather sign-in screen](docs/screenshots/sign-in.png)

### Attendee — explore events

![Attendee explore events screen](docs/screenshots/attendee-explore.png)

### Attendee — ticket and QR pass

![Attendee ticket screen with QR pass](docs/screenshots/attendee-ticket.png)

### Organizer dashboard

![Organizer dashboard and event list](docs/screenshots/organizer-dashboard.png)

### Event participants and PDF export

![Organizer event participants screen](docs/screenshots/event-participants.png)

## Requirements

- Git
- Flutter SDK (with Dart) compatible with the version in `pubspec.yaml`
- Android Studio / Android SDK for Android builds, or another supported Flutter
  target
- A physical device or emulator to run the mobile app

Check the Flutter installation before continuing:

```sh
flutter doctor
```

## Get the repository

### Clone it for the first time

On your local development computer:

1. Open a terminal in the folder where you want the project.
2. Clone the repository:
   ```sh
   git clone https://github.com/hazimharon230/Smart-Event-Management-QR-Check-In-System.git
   ```
3. Change into the cloned project folder:
   ```sh
   cd Smart-Event-Management-QR-Check-In-System
   ```

### Update an existing clone

On your local development computer:

1. Open a terminal in the existing project folder.
2. Check for local changes and save or commit them before pulling:
   ```sh
   git status
   ```
3. Pull the latest commits from `main`:
   ```sh
   git pull origin main
   ```

If Git reports conflicts, resolve them before continuing.

## Install and run

From the repository root, fetch the Dart and Flutter packages:

```sh
flutter pub get
```

Connect an Android phone with USB debugging enabled or start an Android
emulator, then confirm Flutter can see it:

```sh
flutter devices
```

Run the app on the selected device:

```sh
flutter run
```

To build a release APK:

```sh
flutter build apk --release
```

The APK is written to `build/app/outputs/flutter-apk/app-release.apk`.

## Step-by-step app guide

### 1. Sign in or create an account

On the welcome screen, enter an email and password and tap **Sign in**. For a
first-run demo database, use one of the seeded accounts:

| Role | Email | Password |
| --- | --- | --- |
| Attendee | `attendee@campus.edu` | `123456` |
| Organizer | `organizer@campus.edu` | `123456` |

Tap **Create an account** to register a new account. Choose **Attendee** or
**Organizer** as the account type. The account is saved only in the local
database on that device.

### 2. Use the app as an attendee

1. Sign in with an attendee account.
2. Browse the dashboard or open **Explore** from the bottom navigation.
3. Search by event name, place, or organizer. Optionally filter by category or
   date.
4. Find an event card and tap **Get a ticket**. A confirmation message appears
   when registration succeeds.
5. Open **Tickets** to see registered events and the personal QR entry pass.
6. At the event, tap the scan button and scan the event QR code to check in.
   If scanning from the camera is unavailable, choose an event QR image from
   the gallery instead.
7. Check **Tickets** again to see attendance history. Use **Profile** to sign
   out or switch accounts.

### 3. Use the app as an organizer

1. Sign in with an organizer account.
2. Use **Create event** to add an event. Fill in the event details and save.
   Existing event cards provide actions to edit, delete, or display/export the
   event QR.
3. Choose an event in **Live event analytics** to review its capacity,
   registrations, check-ins, remaining seats, and peak check-in hour.
4. Tap **Participants** (the people icon) on an event card to see participant
   names, email addresses, status, and timestamps.
5. Choose a sort order in the participants screen. Tap **Export PDF** to share
   a multipage report reflecting the currently selected order.
6. To check someone in, tap **Scan attendee QR** and scan their personal pass.
   The attendee can find the pass in **Tickets**.
7. Sign out from the organizer dashboard when finished.

## Data and permissions

- The SQLite database is named `smart_events.db` and is created on first
  launch. A new database is seeded with demo accounts and sample events.
- Database data stays on the device. Removing app data or uninstalling the app
  may remove that device's local database; there is no cloud backup or sync.
- QR scanning uses the camera. The app also supports selecting a QR image from
  the gallery. The required Android and iOS camera configuration is included
  in the project.
- PDF reports are shared through the platform's share interface; the app does
  not require a separate storage permission for this.
