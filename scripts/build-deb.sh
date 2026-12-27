#!/bin/sh

set -eu

cd "$(dirname "$0")/.."

dpkg-buildpackage -b -uc -us
