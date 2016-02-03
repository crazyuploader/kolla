if [[ ! -e "/var/log/nova" ]]; then
    mkdir -p /var/log/nova
fi
if [[ $(stat -c %a /var/log/nova) != "755" ]]; then
    chmod 755 /var/log/nova
fi
