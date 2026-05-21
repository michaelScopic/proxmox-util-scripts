#!/usr/bin/env bash
#
# Script to forcefully remove a LXC container no matter what
#

function main() {
  local lxcID
  local choice 

  lxcID="$1"

  if [ ! "$(pct list | grep ^"$lxcID" 2>/dev/null) " ]; then
    echo "> $lxcID is not an existing container! Cannot continue.."
    unset lxcID
    exit 1 
  fi

  # Stop container
  pct stop "$lxcID" --force

  cat "/etc/pve/lxc/$lxcID.conf" | less || echo "> Cannot find '/etc/pve/lxc/$lxcID.conf'..." ; exit 1
  wait

  read -rp "Do you wish to continue with the destruction of $lxcID? [y/N] " $choice
  if [ "{$choice,,}" != "y" ]; then
    echo "> Aborting... "
    exit 0
  fi
  
  if [ "$(pct destroy $lxcID --purge )" ]; then
    echo "> Destroyed $lxcID."
  else
    echo "> Failed to destroy $lxcID with '$ pct destroy $lxcID --purge'. Forcing deletion.."
    ## Actual fix here, maybe im just being stupid but script do not work :(
    rm -iv "/etc/pve/lxc/$lxcID.conf"
    rm -irfv "/var/lib/pve/local-btrfs/images/$lxcID/"
    pct list
  fi
}


#main $1  
echo "[ NON-PROD ] WIP DO NOT USE YET" ; exit 1
