#!/bin/bash

gid=$(stat -c "%g" /var/run/docker.sock)
groupadd --force --gid $gid docker
usermod -aG docker zun
