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
    fd . ~/$dir --type directory --exec chmod 733 {}
    fd . ~/$dir --type file --exec chmod 644 {}
done
