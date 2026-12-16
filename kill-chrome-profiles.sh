#!/bin/zsh
pkill -f "user-data-dir=/tmp/chrome-profile-"
sleep 1
rm -rf /tmp/chrome-profile-*
