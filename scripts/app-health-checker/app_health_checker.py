
#!/usr/bin/env python3

"""
Python Application Health Checker

Checks whether a web application is reachable
and reports its HTTP health status.
"""

import sys
import urllib.request
import urllib.error


def check_application(url):
    """Check the availability of an application URL."""

    try:
        request = urllib.request.Request(
            url,
            method="GET"
        )

        with urllib.request.urlopen(request, timeout=5) as response:
            status_code = response.status

            if 200 <= status_code < 400:
                print(f"UP: {url} returned HTTP {status_code}")
            else:
                print(f"DOWN: {url} returned HTTP {status_code}")

    except urllib.error.HTTPError as error:
        print(f"DOWN: {url} returned HTTP {error.code}")

    except urllib.error.URLError as error:
        print(f"DOWN: Unable to reach {url} - {error.reason}")

    except TimeoutError:
        print(f"DOWN: Request to {url} timed out")

    except Exception as error:
        print(f"ERROR: {error}")


def main():
    """Entry point of the health checker."""

    if len(sys.argv) != 2:
        print("Usage: ./app_health_checker.py <URL>")
        sys.exit(1)

    url = sys.argv[1]

    check_application(url)


if __name__ == "__main__":
    main()
