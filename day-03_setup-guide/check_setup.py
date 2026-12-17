"""Check your setup. Run it after the guide:  python check_setup.py   (python3 on Mac/Linux)

It tells you if Python is recent enough, whether you're inside a virtual environment,
and whether git is installed. It changes nothing.
"""
import shutil, sys

ok = sys.version_info >= (3, 9)
print(f"Python {sys.version.split()[0]}:", "OK" if ok else "too old, install Python 3.9 or newer")

in_venv = sys.prefix != getattr(sys, "base_prefix", sys.prefix)
print("Virtual environment:", "active, good" if in_venv else "not active (see step 4 of the guide)")

print("git:", "installed" if shutil.which("git") else "not found (needed for the last step)")
