#!/bin/sh
top -bn1 | awk '/Cpu/{printf "%d%%", 100-$8}'
