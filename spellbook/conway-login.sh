#!/usr/bin/env bash

if [ "$(ps -p $PPID -o comm=)" = "login" ]; then
    doomsday --loop-limit 1 --upper-year-limit 2400
fi
