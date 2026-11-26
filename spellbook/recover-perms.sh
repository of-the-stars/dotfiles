#!/usr/bin/env nix-shell
#! nix-shell -i bash -p fd

declare -a directories=(
    "Audio" 
    "Documents" 
    "dotfiles" 
    "Downloads" 
    "Log4Stell" 
    "Music" 
    "Pictures" 
    "Programs" 
    "Videos"
)

for dir in "${directories[@]}"
do 
    fd . $dir --type directory --exec "chmod u+rwx"
    fd . $dir --type file --exec "chmod u+rw"
done
