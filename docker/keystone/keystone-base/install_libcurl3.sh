#!/bin/bash
# Shibboleth only support libcurl3 but mellon and openid depend libcurl4. So, need to work around to install both libcurl3 and libcurl4.
# Source: https://depts.washington.edu/bitblog/2018/06/libcurl3-libcurl4-shibboleth-php-curl-ubuntu-18-04/

apt-get install -y libcurl3
cd /usr/lib/x86_64-linux-gnu/
cp libcurl.so.4.5.0 libcurl3.so
apt-get install -y libcurl4

mkdir -p /tmp/libcurl
cd /tmp/libcurl
apt-get download libxmltooling7
ar x libxmltooling7_1.6.4-1ubuntu2_amd64.deb
tar xf control.tar.xz

sed -i 's/libcurl3 (>= 7.16.2)/libcurl4/g' control

tar -cJvf control.tar.xz control md5sums shlibs triggers
ar rcs libxmltooling-local.deb debian-binary control.tar.xz data.tar.xz

apt install -y liblog4shib1v5
dpkg -i libxmltooling-local.deb

mkdir -p /etc/systemd/system/shibd.service.d/
cat > /etc/systemd/system/shibd.service.d/override.conf <<EOF
[Service]
Environment="LD_PRELOAD=libcurl3.so"
EOF
