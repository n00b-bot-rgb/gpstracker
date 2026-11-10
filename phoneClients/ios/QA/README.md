# Synthetic route QA

[SyntheticWalk.gpx](SyntheticWalk.gpx) uses the same coordinates and timestamps
as the Gods Eye View GPX preview fixture. It uses ordered waypoints for
[Xcode location simulation](https://developer.apple.com/documentation/xcode/simulating-location-in-tests).

1. Open `phoneClients/ios/GpsTracker.xcodeproj` and select the GPSTracker app and
   an iPhone Simulator. In **Product → Scheme → Edit Scheme → Run → Arguments**,
   enable the `--qa-gpx` launch argument and use the Debug configuration.
2. Run the app and confirm the **SIMULATED ROUTE · MOCK UPLOADS** banner. This
   mode uses the existing in-memory settings and mock upload repository.
3. Grant location access in Simulator. Start tracking, then choose the
   **SyntheticWalk** route in Xcode’s location simulation menu. If the route
   is absent from the menu, select **Add GPX File to Project** and choose
   `phoneClients/ios/QA/SyntheticWalk.gpx`.
4. Check that the map marker moves along the route and the location count and
   distance increase. Upload status and counts represent mock responses.
5. Stop tracking, clear the Xcode location simulation, and disable `--qa-gpx`
   before a normal run.
