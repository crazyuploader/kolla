#!/bin/bash
#rm -rf /var/lib/kolla/venv
apt-get -y install rsync
rsync -vrh --checksum --delete /opt/stack/venv /var/lib/kolla
echo "rsync completed"


grep -rl '/opt/stack/venvs/' /var/lib/kolla/venv/ | xargs sed -i 's/\/opt\/stack\/venvs\/kolla/\/var\/lib\/kolla\/venv/g'
find /var/lib/kolla -name \*.pyc -delete
echo "sleeping"
sleep infinity
