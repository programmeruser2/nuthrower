#!/bin/sh
set -e

NUSHELL_URL="https://github.com/nushell/nushell/releases/download/0.117.0/nu-0.117.0-x86_64-unknown-linux-gnu.tar.gz"
NUTHROWER_URL="https://github.com/programmeruser2/nuthrower"
PREFIX=/nus

mkdir -p $PREFIX/bin
echo "download nushell"
cd /tmp
wget $NUSHELL_URL -O nu.tar.gz
mkdir -p nu
cd nu
echo "extract"
tar -xzf ../nu.tar.gz --strip-components=1
echo "install nushell"
mv nu* $PREFIX/

mkdir -p /nu
cd /nu
git clone $NUTHROWER_URL .
echo "ok"
