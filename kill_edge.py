"""
kill_edge.py
Runs silently in the background and kills Microsoft Edge whenever it's detected.
Designed to be launched at Windows startup via Task Scheduler.
"""

import subprocess
import time
import sys
import os

# How often (in seconds) to check for Edge processes
CHECK_INTERVAL = 5

# Edge process names to target
EDGE_PROCESSES = [
    "msedge.exe",
    "msedgewebview2.exe",
]

def kill_edge():
    """Kill all running Edge processes. Returns number of processes killed."""
    killed = 0
    for proc_name in EDGE_PROCESSES:
        result = subprocess.run(
            ["taskkill", "/F", "/IM", proc_name, "/T"],
            capture_output=True,
            text=True
        )
        # taskkill returns 0 if it killed something, 128 if process not found
        if result.returncode == 0:
            killed += 1
    return killed

def is_edge_running():
    """Check if any Edge process is currently running."""
    result = subprocess.run(
        ["tasklist", "/FI", "IMAGENAME eq msedge.exe"],
        capture_output=True,
        text=True
    )
    return "msedge.exe" in result.stdout

def main():
    # Optional: write a log file next to the script
    log_path = os.path.join(os.path.dirname(os.path.abspath(__file__)), "kill_edge.log")

    def log(msg):
        timestamp = time.strftime("%Y-%m-%d %H:%M:%S")
        line = f"[{timestamp}] {msg}\n"
        try:
            with open(log_path, "a") as f:
                f.write(line)
        except Exception:
            pass  # Silently fail if we can't write the log

    log("kill_edge started.")

    while True:
        try:
            if is_edge_running():
                count = kill_edge()
                if count > 0:
                    log(f"Edge detected and terminated ({count} process group(s) killed).")
        except Exception as e:
            log(f"Error: {e}")

        time.sleep(CHECK_INTERVAL)

if __name__ == "__main__":
    main()
