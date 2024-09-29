#!/usr/bin/python3

import os
import sys

home_dir = os.getenv('HOME')
username = os.getenv('USER')

if not home_dir:
    print("Unable to determine the home directory.")
    sys.exit(1)

# Path to the crontab directory in the user's home directory
crontab = os.path.join(home_dir, 'crontab')

# Check if the crontab directory exists and is a directory
if os.path.isfile(crontab):
    # Execute supercronic with the crontab directory
    os.execv('/usr/local/bin/supercronic', ['supercronic', crontab])
else:
    print(f"Crontab file {crontab} doesnt exist.")
    sys.exit(1)
