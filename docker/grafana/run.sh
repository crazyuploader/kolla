#!/bin/bash

cd /usr/share/grafana
sudo /usr/sbin/grafana-server \
  --pidfile=/var/run/grafana-server.pid \
  --config=/etc/grafana/grafana.ini \
  cfg:default.paths.data=/var/lib/grafana \
  cfg:default.paths.logs=/var/log/grafana \
  cfg:default.paths.plugins=/var/lib/grafana/plugins
