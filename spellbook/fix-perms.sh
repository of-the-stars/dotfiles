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
    chmod 755 ~/$dir
    fd . ~/$dir --type directory --exec chmod 755 {}
    fd . ~/$dir --type file --exec chmod 644 {}
done
