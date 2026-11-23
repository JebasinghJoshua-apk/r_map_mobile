# r_map_mobile

A new Flutter project.

## Car parking

Car parking is optional when creating or editing an independent house or
apartment. Leaving it unchanged saves a count of `0`, shown as **Not available**
in forms and property details. Positive counts keep their existing labels.
The API includes `carParkingCount` in map metadata; no database migration is needed.

## App update prompts

- Android retains its existing Google Play immediate/flexible update flow.
- On iOS, the home screen starts an optional App Store check after its first
  frame, without blocking map loading. Checks (including offline/failed attempts)
  are limited to once every 24 hours and have a five-second network timeout.
- The installed app's bundle ID and version are read from package metadata.
  Apple's lookup API is queried in the India storefront by default; override
  with `--dart-define=APP_STORE_COUNTRY=us` for a different storefront.
- A newer published version offers **Update** (opens the App Store) or **Later**.
  Later, tapping outside, or dismissing the dialog remembers that version across
  restarts so it will not be offered again; a newer release can prompt again.
- The prompt is skipped if the home route is covered or the app is backgrounded.
  A subsequent home-screen check after the daily limit may offer it again.
  This does not force an update and does not check TestFlight builds.

## Layout map interaction

- Layout markers use web-style 72-pixel spatial grid clustering through zoom 12.
  Mixed names display a total such as **5 Layouts**; a shared base name or alias
  displays **Orange (2)**. From zoom 12 to 15 only nearby same-name/alias layouts
  remain grouped; above zoom 15 layouts are individual. Counts represent layouts,
  not intermediate groups. Cluster positions use public marker positions, not
  Map Focus. Tapping a cluster fits its members without opening a property panel.
- Named cluster labels shorten at lower zoom while retaining their count
  (for example, **Thirumalai… (2)**). Generic labels such as **5 Layouts** stay intact.
  The name uses the same 48-logical-pixel limit as individual badges through
  zoom 15.8, including long first words; the count is drawn outside that limit.
  Counts follow the measured shortened text with a single space, avoiding
  inconsistent gaps after ellipsized names.
- Non-layout property carousels show the edges of neighboring cards when
  multiple properties are available, indicating that the panel can be swiped.
- Nearby Layouts allows only one popup operation at a time, including loading,
  so overlapping automatic opens and manual taps cannot stack duplicate sheets.
- Tapping a layout dot or badge opens its bottom preview panel on the map.
- Round layout dots are hidden while a property or plot bottom panel is open.
  Badges, clusters, and other marker types remain unchanged.
- Closing the layout panel restores dots without resetting the current camera.
- On Android and iOS, Back from a layout returns to the latest searched place's
  saved camera position and zoom in one tap, closing the layout panel if open.
  Back from a selected plot still returns to the layout first. The panel's close
  button and tapping the map continue to dismiss the panel without leaving the
  layout view.
- Layout selection uses the separately configured **Map Focus** position for
  the camera, without moving the public dot/badge or displaying a focus marker.
  Zoom preference remains mobile focus zoom, web focus zoom, then the existing
  default. A focus point prevents boundary fitting from overriding its position.
  Without a focus point, existing marker/centre and boundary-fit behavior remains.
- Map Focus is used for marker taps, nearby layouts, saved/my properties, and
  shared layout links. Deploy the API version exposing `mapFocusPoint`
  in viewport metadata and layout share summaries, with the layout map-focus
  database migrations applied. Older API responses retain existing behavior.
- **View details** opens the full layout screen. Returning to the map preserves
  the selected layout and its panel.
- Shared layout links (short links and direct property/share links) open the
  selected layout on the map with its bottom panel, on both cold and warm starts.
  Layouts without a usable map location open details with an explanatory message.
  Other property and plot share destinations are unchanged.

## Mobile BFF (local dev)

The Flutter app calls the Mobile BFF (default: `http://10.0.2.2:5150`).

1. Start the Mobile BFF on your PC:

- From `C:\RMap\r-map-api\R.MAP.MobileBff` run `dotnet run`.
- Verify it responds locally:
  - `http://localhost:5150/health`

2. Choose the correct base URL:

- **Android emulator**: use `http://10.0.2.2:5150`
- **Real phone on Wi-Fi**: use your PC LAN IP, e.g. `http://192.168.x.x:5150`

3. Run Flutter with the base URL override (recommended):

- `flutter run --dart-define=MOBILE_BFF_BASE_URL=http://10.0.2.2:5150`
- `flutter run --dart-define=MOBILE_BFF_BASE_URL=http://192.168.1.34:5150`

### Media (/uploads) on real devices

Layout/property images are served from the upstream API under `/uploads/*`.

- **Android emulator**: the default `API_BASE_URL`/`UPLOADS_BASE_URL` works (`http://10.0.2.2:5132`).
- **Real phone on Wi‑Fi**: pass your PC LAN IP for uploads (or API) so images resolve correctly.

Recommended (explicit) command:

- `flutter run --dart-define=MOBILE_BFF_BASE_URL=http://192.168.1.34:5150 --dart-define=UPLOADS_BASE_URL=http://192.168.1.34:5132`

Alternative:

- `flutter run --dart-define=MOBILE_BFF_BASE_URL=http://192.168.1.34:5150 --dart-define=API_BASE_URL=http://192.168.1.34:5132`

Notes:

- Android blocks cleartext HTTP by default on modern SDKs; this repo enables it for **debug** builds via `android/app/src/debug/AndroidManifest.xml`.
- If a real phone still can’t reach the PC, check:
  - Phone and PC are on the same Wi-Fi (no guest/AP isolation)
  - On Windows, ensure your Wi-Fi network profile is **Private** or your Firewall rule allows inbound TCP `5150` on the **Public** profile
  - Windows Firewall allows inbound TCP `5150`

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
