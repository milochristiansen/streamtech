#!/bin/sh
set -eu

cd "$(dirname "$0")/Bot"

docker build . -t twitch-bot
