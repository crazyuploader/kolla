if [[ ! -e "/var/log/glance" ]]; then
    mkdir -p /var/log/glance
fi
if [[ $(stat -c %a /var/log/glance) != "755" ]]; then
    chmod 755 /var/log/glance
fi
