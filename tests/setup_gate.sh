#!/bin/bash

set -e

yum install -y libffi-devel openssl-devel docker
systemctl start docker
sleep 1
