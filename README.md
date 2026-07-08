# Calendar Plane

Calendar Plane is a macOS menu bar app that connects to Google Calendar and shows a flying plane reminder 2 minutes before each event.

## Features (current implementation)

- Google OAuth connect/disconnect flow
- Read upcoming events from Google Calendar (primary calendar)
- Scheduler triggers reminders at T-2 minutes
- Plane overlay animation with `Event Title · Time`
- Full-screen capable overlay window
- Native macOS notification fallback
- Pause/resume reminders from the menu bar

## Project setup

This repository currently includes source code and an XcodeGen spec:

- `project.yml` for generating `CalendarPlane.xcodeproj`
- App source under `CalendarPlane/`
- Tests under `CalendarPlaneTests/`

### 1) Generate the Xcode project

Install [XcodeGen](https://github.com/yonaskolb/XcodeGen) if needed, then run:

```bash
cd CalendarPlane
xcodegen generate
```

### 2) Configure Google OAuth

1. Create a Google Cloud project
2. Enable **Google Calendar API**
3. Create OAuth client (Desktop app)
4. Set redirect URI to `com.calendarplane.app:/oauth2redirect`
5. Put your client ID in `CalendarPlane/Config.swift`

### 3) Build and run

Open generated `CalendarPlane.xcodeproj` in Xcode and run the `CalendarPlane` scheme.

## Manual reminder test

1. Launch app from Xcode
2. Connect Google account from menu bar
3. Create a calendar event 3 minutes from now
4. Verify plane reminder appears at T-2 minutes

## Known limitations

- v1 reads only the primary calendar
- No per-event custom lead time yet
