#!/bin/bash

if [ -e /etc/sudoers.bak -o "$(pidof visudo)" ]; then 
  echo "/etc/sudoers has already been modified"
  exit 1
fi

cp /etc/sudoers /etc/sudoers.bak

chmod 0640 /etc/sudoers
sed -i '/Defaults    requiretty/s/^/#/' /etc/sudoers
chmod 0440 /etc/sudoers
