# External REST API — Campus Information

## Introduction
The Campus Info module extends Smart Campus with current weather information for Alexandria, Egypt. Students can check the temperature, apparent temperature, humidity, wind speed, and general weather conditions from one screen.

## Implementation Details
The module follows a simple separation of concerns. `WeatherService` constructs an HTTPS GET request using Dart's `http` package. The Open-Meteo endpoint returns JSON containing a `current` object. After validating the response status and decoding the JSON, the service passes the result to `Weather.fromJson`. The typed Dart model validates required numeric and time fields and maps weather codes to readable descriptions. The screen requests information on initialization and supports manual and pull-to-refresh actions. It displays a progress indicator during loading, a weather summary on success, or a descriptive error with a Retry button when the request fails. A timeout prevents the screen from waiting indefinitely. State updates check whether the widget is still mounted.

## Technology Justification
Open-Meteo was selected because it offers a public weather REST interface appropriate for a non-commercial university project and does not require an API key for that use. HTTPS protects traffic in transit. The `http` package provides a lightweight, standard HTTP client and supports mocked requests for testing. A typed model separates JSON parsing from presentation, while Flutter Material widgets provide a responsive, scrollable interface and theme support. No Firebase service is needed for this particular component.

## Validation Plan
Automated tests cover model parsing, invalid data, HTTP errors, offline failures, timeouts, successful requests, loading, large text, and retry. Manual testing should demonstrate actual weather retrieval, airplane-mode failure, recovery after reconnecting, and enlarged device text.

## Screenshots to capture after running
1. Campus Info screen showing actual weather.
2. Loading indicator (use slow networking if necessary).
3. Offline error with Retry button.
4. Successful recovery following reconnection.

Actual screenshots and test results must be added after running the module. They have not been fabricated.
