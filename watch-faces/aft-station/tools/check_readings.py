"""Check that no watch offers a reading that it does not have.

Usage, from the watch face folder: python3 tools/check_readings.py [devices folder]
Run it after adding a watch or a reading.

Compares monkey.jungle, which says which readings to leave out of the phone settings
of a watch, with the device files of the Connect IQ SDK. The SDK Manager downloads
those, and they list everything that a watch supports.
"""

import os
import re
import sys
import xml.etree.ElementTree as ET
from pathlib import Path

from make_settings import FACE, MISSING, string_id

FOLDERS = (
    Path.home() / "Library/Application Support/Garmin/ConnectIQ/Devices",  # macOS
    Path(os.environ.get("APPDATA", "")) / "Garmin/ConnectIQ/Devices",  # Windows
    Path.home() / ".Garmin/ConnectIQ/Devices",  # Linux
)


def find_devices_folder():
    folders = [Path(sys.argv[1])] if len(sys.argv) > 1 else FOLDERS
    for folder in folders:
        if folder.is_dir():
            return folder
    sys.exit("Devices folder not found. Give its path as an argument.")


def supported(watch, devices_folder):
    """Return the names that the watch knows, or nothing without its files."""
    files = (devices_folder / watch).glob("*.debug.xml")
    entries = [e for file in files for e in ET.parse(file).findall(".//entry[@symbol]")]
    return {entry.get("symbol") for entry in entries}


def left_out(watch, jungle):
    """Return the readings that monkey.jungle leaves out for the watch."""
    line = re.search(rf"^{watch}\.resourcePath = .*;(\S+)$", jungle, re.MULTILINE)
    return set(MISSING[line[1]]) if line else set()


def check(watch, names, optional, needed, jungle):
    """Return what is wrong for one watch."""
    if not names:
        return ["no device files, download them in the SDK Manager"]
    problems = []
    missing = {reading for reading, name in optional.items() if name not in names}
    listed = left_out(watch, jungle)
    for reading in sorted(missing - listed):
        problems.append(f"lacks {reading}, but monkey.jungle does not say so")
    for reading in sorted(listed - missing):
        problems.append(f"has {reading}, but monkey.jungle leaves it out")
    for name in sorted(needed - names):
        problems.append(f"lacks {name}, but Readings.isAvailable does not check it")
    return problems


def main():
    devices_folder = find_devices_folder()
    manifest = ET.parse(FACE / "manifest.xml")
    jungle = (FACE / "monkey.jungle").read_text()
    code = (FACE / "source" / "Readings.mc").read_text()

    watches = [product.get("id") for product in manifest.findall(".//{*}product")]
    if not watches:
        sys.exit("No watches found in manifest.xml")
    # Readings.isAvailable names what each optional reading needs.
    found = re.findall(r"case (FIELD_\w+): return .* has :(\w+);", code)
    optional = {string_id(field): name for field, name in found}
    # Everything else that Readings.mc uses has to be on every watch. A goal goes
    # with its reading, such as floorsClimbedGoal with floorsClimbed. Names after "as"
    # are types, which only the compiler uses.
    modules = "info|ActivityMonitor|Complications|SensorHistory|Weather"
    used = set(re.findall(rf"(?<!as )\b(?:{modules})\.(\w+)", code))
    needed = {name for name in used if not name.startswith(tuple(optional.values()))}

    wrong = 0
    for watch in watches:
        names = supported(watch, devices_folder)
        for problem in check(watch, names, optional, needed, jungle):
            print(f"{watch}: {problem}")
            wrong += 1
    if wrong:
        sys.exit(1)
    print(f"{len(watches)} watches checked, all correct")


if __name__ == "__main__":
    main()
