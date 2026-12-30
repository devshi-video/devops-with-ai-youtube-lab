"""Knocks on a door: does a program answer at this address?   Example: python3 knock.py localhost 5432"""
import socket
import sys

name, port = sys.argv[1], int(sys.argv[2])
try:
    socket.create_connection((name, port), timeout=3).close()
    print(f"{name}:{port}  Somebody answers.")
except socket.gaierror: sys.exit(f"{name}:{port}  Nobody has this name.")
except OSError: sys.exit(f"{name}:{port}  Nobody answers.")
