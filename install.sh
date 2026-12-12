#!/bin/sh
set -e

NUSHELL_URL="https://github.com/nushell/nushell/releases/download/0.117.0/nu-0.117.0-x86_64-unknown-linux-gnu.tar.gz"
PREFIX=/root/.nuthrower

mkdir -p $PREFIX/bin
echo "install thrower and service"
cp thrower.nu $PREFIX/bin/nuthrower
cp service.sh /etc/init.d/nuthrower
echo "download nushell"
cd /tmp
wget $NUSHELL_URL -O nu.tar.gz
mkdir nu
cd nu
echo "extract"
tar -xzf ../nu.tar.gz --strip-components=1
echo "install nushell"
mv nu* $PREFIX/bin/

echo 'export PATH="$PATH:/root/.nuthrower"' >>~/.bashrc
echo "do source ~/.bashrc"
