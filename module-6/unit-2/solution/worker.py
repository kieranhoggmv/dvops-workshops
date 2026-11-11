import json
import os
import time
import sys

CONFIG_FILE = "/app/config/settings.json"

# Allow learner time to view stats and logs
for i in range(0, 3):
    print(f"Starting in {15 - (i*5)}s...", flush=True)
    time.sleep(5)
print("Starting worker...\n", flush=True)


# Load the configuration file
# Failure point #1
print("Loading configuration...", flush=True)
try:
    with open(CONFIG_FILE, "r") as f:
        settings = json.load(f)
        print(f"Success: {settings}\n", flush=True)
except FileNotFoundError:
    print(f"Unable to load: FileNotFoundError ({CONFIG_FILE})", flush=True)
    sys.exit(1)

# Simulate memory reservation
# Failure point #2
print("Allocating memory for dataset (requires ~100MB)...", flush=True)
dataset = []

# Allocate memory in 5MB chunks.
# Use os.urandom forces Linux to physically commit the memory pages,
# ensuring the hard memory limit triggers an OOM failure
for i in range(1, 21):
    print(f"Allocating memory chunk {i} (~{i*5}MB)...", flush=True)
    chunk = bytearray(os.urandom(5 * 1024 * 1024))
    dataset.append(chunk)
    
    # Pause briefly to allow docker to capture the log output
    time.sleep(0.5) 
    
print("Memory allocation complete\n", flush=True)

# Log the mocked standard operation
print("Entering normal operation...", flush=True)
while True:
    print("Active and awaiting commands...", flush=True)
    time.sleep(10)
