import time
import os
import sys

print("Starting data processor service...")

print(f"Running as user ID: {os.getuid()}")

print("Beginning batch processing...", flush=True)
dataset = []

# Allocate memory in 20MB chunks every 2 seconds.
counter = 1
while True:
    chunk = bytearray(os.urandom(20 * 1024 * 1024))
    dataset.append(chunk)

    print(f"Processed batch #{counter} (approx. memory used: ~{counter*20}MB)", flush=True)
    time.sleep(2)
    counter += 1
