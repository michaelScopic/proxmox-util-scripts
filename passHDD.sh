#!/usr/bin/bash
# Quickly passthru declared hard drives to a VM

echo -e "PLEASE EDIT THIS SCRIPT TO MATCH YOUR VMID AND HARD DRIVES YOU WISH TO PASSTHRU \n PLEASE EDIT THIS SCRIPT AND DELETE LINE 4 IN THIS SCRIPT ONCE YOU ARE DONE." ; exit 1

set vmid=100
qm set $vmid -sata1 /dev/disk/by-id/ata-XXXX
qm set $vmid -sata2 /dev/disk/by-id/ata-XXXX
qm set $vmid -sata3 /dev/disk/by-id/ata-XXXX
qm set $vmid -sata4 /dev/disk/by-id/ata-XXXX
