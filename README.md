# Gather — Event Management Prototype

A Flutter event-discovery prototype with a home dashboard, event listings,
saved tickets, a navigation drawer, and QR-based attendance check-in.

## Features

- Browse sample events and add or remove them from **My tickets**.
- Open the scanner from the home check-in card, a ticket, or the central scan
  action.
- Scan an event QR code with the device camera and see an attendance
  confirmation.
- Navigate between Home, Explore, Tickets, and Profile from the bottom bar or
  drawer.

## Run

Fetch dependencies and launch the app with Flutter:

```sh
flutter pub get
flutter run
```

The scanner requires camera access. Android and iOS permission descriptions are
included in their platform manifests.

This is a client-side prototype: event data and ticket selections are sample
data held in memory, and a successful scan is not validated by a backend.
