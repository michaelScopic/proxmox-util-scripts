#!/usr/bin/env bash
#
# Convert a VM to an LXC image (does NOT create a template)
#
# Credits: DietPi Blogs - https://dietpi.com/blog/?p=2642 

#!/bin/bash
usage()
{
    cat <<EOF
$1
  -h|--help
  -n|--name [target lxc container name]
  -t|--target [source virtual machine ssh uri (IP or hostname)]
  -i|--id [target lxc container proxmox container id]
  -s|--root-size [target lxc container rootfs size in GB]
  -m|--memory [target lxc container memory in MB]
  -c|--cores [target lxc container cpu cores]
  -p|--password [root password for target lxc container (min. 5 chars)]

  Target VM must be on and have SSH running 
EOF
    return 0
}

options=$(getopt -o n:t:i:s:m:c:p:f -l help,name:,target:,id:,root-size:,memory:,cores:,password:,foo: -- "$@")
if [ $? -ne 0 ]; then
        usage $(basename $0)
    exit 1
fi
eval set -- "$options"

while true
do
    case "$1" in
        -h|--help)      usage $0 && exit 0;;
        -n|--name)      name=$2; shift 2;;
        -t|--target)    target=$2; shift 2;;
        -i|--id)        id=$2; shift 2;;
        -s|--root-size) rootsize=$2; shift 2;;
        -m|--memory)    memory=$2; shift 2;;
        -c|--cores)     cores=$2; shift 2;;
        -p|--password)  password=$2; shift 2;;
        --)             shift 2; break ;;
        *)              break ;;
    esac
done

collectFS() {
    tar -czvvf - -C / \
        --exclude="sys" \
        --exclude="dev" \
        --exclude="run" \
        --exclude="proc" \
        --exclude="*.log" \
        --exclude="*.log*" \
        --exclude="*.gz" \
        --exclude="*.sql" \
        --exclude="swap.img" \
        .
}

ssh "root@$target" "$(typeset -f collectFS); collectFS" \
    > "/tmp/$name.tar.gz"

pct create $id "/tmp/$name.tar.gz" \
  --description LXC \
  --hostname $name \
  --features nesting=1 \
  --memory $memory \
  --cores $cores \
  --net0 name=eth0,ip=dhcp,ip6=auto,bridge=vmbr0,firewall=1 \
  --rootfs $rootsize --storage local-btrfs --password $password

rm -rf "/tmp/$name.tar.gz" || echo "Cannot remove '/tmp/$name.tar.gz'.. You're on your own for that."
