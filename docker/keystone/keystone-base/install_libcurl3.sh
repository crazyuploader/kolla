#!/bin/bash
# Shibboleth only support libcurl3 but mellon and openid depend libcurl4. So, need to work around to install both libcurl3 and libcurl4.
# Source: https://depts.washington.edu/bitblog/2018/06/libcurl3-libcurl4-shibboleth-php-curl-ubuntu-18-04/
echo "Start step 0"
apt-get update
echo "Step 1"
apt-get install -y libcurl3
echo "Step 2"
cd /usr/lib/x86_64-linux-gnu/
echo "Step 3"
cp libcurl.so.4.5.0 libcurl3.so
echo "Step 4"
apt-get install -y libcurl4
echo "Step 5"
mkdir -p /tmp/libcurl
echo "Step 6"
cd /tmp/libcurl
echo "Step 7"
apt-get download libxmltooling7
echo "Step 8"
ar x libxmltooling7_1.6.4-1ubuntu2_amd64.deb
echo "Step 9"
tar xf control.tar.xz
echo "Step 10"
sed -i 's/libcurl3 (>= 7.16.2)/libcurl4/g' control
echo "Step 11"
tar -cJvf control.tar.xz control md5sums shlibs triggers
echo "Step 12"
ar rcs libxmltooling-local.deb debian-binary control.tar.xz data.tar.xz
echo "Step 13"
apt install -y liblog4shib1v5
echo "Step 14"
dpkg -i libxmltooling-local.deb
echo "Step 15"
mkdir -p /etc/systemd/system/shibd.service.d/
echo "Step 16"
cat > /etc/systemd/system/shibd.service.d/override.conf <<EOF
[Service]
Environment="LD_PRELOAD=libcurl3.so"
EOF
