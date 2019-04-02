#!/bin/bash

date=$(date)
defang(){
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
