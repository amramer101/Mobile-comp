# Demonstration checklist

- [ ] `flutter analyze` completes without errors.
- [ ] `flutter test` passes.
- [ ] Run the module with internet access and see real weather, not mock data.
- [ ] Refresh using the toolbar and pull-to-refresh.
- [ ] On a mobile device, enable airplane mode and disable Wi-Fi; tap refresh. Verify a clear error appears (within the request timeout if needed).
- [ ] Reconnect and tap Retry; confirm weather is displayed again.
- [ ] Increase device font size; confirm text remains readable and screen scrolls.
- [ ] Capture actual success/loading/error screenshots for the report.
- [ ] Integrate the three module source files into the team project and repeat the checks.

## Short discussion script
“This Campus Info screen fetches live weather from Open-Meteo using an HTTP GET request. The service decodes JSON into a typed Weather model. The screen displays loading, success, and error states. If I disable the network and refresh, the error state appears with Retry. Once I reconnect, Retry fetches the weather again. The module is independent from Firebase and uses no API key.”
