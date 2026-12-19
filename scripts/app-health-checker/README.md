# Python Application Health Checker

A lightweight Python utility that monitors the availability of web applications by sending HTTP requests and evaluating their response status codes.

## Features

- **HTTP availability checks:** Sends GET requests to a specified application URL.
- **Status code evaluation:** Reports `UP` when the application returns a successful or redirect HTTP status (200–399).
- **Failure detection:** Reports `DOWN` when the application returns an HTTP error or cannot be reached.
- **Timeout handling:** Uses a five-second timeout to prevent requests from waiting indefinitely.
- **Error handling:** Handles HTTP errors, connection failures, and URL-related errors.
- **Command-line interface:** Accepts the target URL as a command-line argument.
- **Dependency-free:** Uses Python's built-in `urllib` module.

## Prerequisites

The utility requires:

- Python 3
- A Linux environment
- Network connectivity to the target application

No external Python packages are required.

## Usage

Make the script executable:

```bash
chmod +x app_health_checker.py
```

Run the health checker by providing a target URL:

```bash
./app_health_checker.py http://localhost:4499
```

Alternatively, execute it directly through Python:

```bash
python3 app_health_checker.py http://localhost:4499
```

## Example Output

### Healthy Application

```text
UP: http://localhost:4499 returned HTTP 200
```

### Unreachable Application

```text
DOWN: Unable to reach http://localhost:9999 - [Errno 111] Connection refused
```

### Missing URL Argument

```text
Usage: ./app_health_checker.py <URL>
```

## Validation

The script was validated using Python's compilation check:

```bash
python3 -m py_compile app_health_checker.py
```

The following scenarios were tested:

| Scenario | Expected Behavior | Result |
|---|---|---|
| Wisecow running on port 4499 | Reports `UP` with HTTP 200 | Passed |
| Port 9999 unavailable | Reports `DOWN` with connection error | Passed |
| URL argument missing | Displays usage instructions | Passed |

## Limitations

- The utility currently checks one URL per execution.
- The timeout is fixed at five seconds.
- It uses HTTP GET requests and does not support authentication configuration.
- It reports status to standard output; it does not send email or external notifications.
- HTTP status codes from 200 to 399 are treated as healthy.
- It does not validate application-specific response content.

## Purpose

This utility demonstrates Python scripting, HTTP communication, exception handling, application availability monitoring, and basic operational troubleshooting.
