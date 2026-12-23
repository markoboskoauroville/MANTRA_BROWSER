#!/bin/sh
# Runs ONLY in GitHub Actions, first thing in build.sh (nothing compiles on the Mac).
set -e
cd "$(dirname "$0")/.."
mkdir -p build
swiftc -swift-version 5 -o build/contract_test app/Contract.swift app/Screens.swift tests/main.swift -framework AppKit
./build/contract_test
