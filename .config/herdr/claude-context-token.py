#!/usr/bin/env python3
import os
import sys

target = os.path.join(os.path.dirname(os.path.abspath(__file__)), "agent-context-token.py")
os.execv(sys.executable, [sys.executable, target, *sys.argv[1:]])
