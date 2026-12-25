#!/bin/bash

set -eu

browser="${1:-}"
manifest_state=""

restore_manifest() {
  if [ "$manifest_state" = "chrome" ] && [ -f manifest-firefox.json ]; then
    mv manifest-firefox.json public/manifest-firefox.json
  elif [ "$manifest_state" = "firefox" ] && [ -f manifest.json ]; then
    if [ -f public/manifest.json ]; then
      mv public/manifest.json public/manifest-firefox.json
    fi
    mv manifest.json public/manifest.json
  fi
}

trap restore_manifest EXIT

# Check if an argument is provided
if [ -z "$browser" ]; then
  echo "Usage: $0 {chrome|firefox}"
  exit 1
fi

# Remove the dist directory
rimraf dist dist.zip

# Adapt the manifest file for the target browser
if [ "$browser" = "chrome" ]; then
  # Move manifest-firefox.json out of the way
  manifest_state="chrome"
  mv public/manifest-firefox.json manifest-firefox.json
elif [ "$browser" = "firefox" ]; then
  # Move manifest.json out of the way and replace it with manifest-firefox.json
  manifest_state="firefox"
  mv public/manifest.json manifest.json
  mv public/manifest-firefox.json public/manifest.json
else
  echo "Invalid argument: $1"
  echo "Usage: $0 {chrome|firefox}"
  exit 1
fi

# Run the webpack build
webpack --config webpack/webpack.prod.js

# Zip the contents of the dist directory
node scripts/zipDist.mjs

if [ ! -s dist.zip ]; then
  echo "dist.zip was not created" >&2
  exit 1
fi

# Restore the manifest files before returning success.
restore_manifest
manifest_state=""
trap - EXIT
