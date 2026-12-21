#!/usr/bin/env nix-shell
#! nix-shell -i bash -p fzf git ripgrep

# Based off of 0atman's rebuild script, the script will let you configure NixOS, then rebuild and `git commit` for you
# If you update something that's pinned with a flake, you need to add logic to update just that flake input (GOTO Line 43)

set -o pipefail
set -e

pushd "$HOME"/dotfiles/nixos/

    pushd "$HOME"/dotfiles/

        $EDITOR

        # Opens up a menu with each system that can be built and switches to that system
        system="$(find "$HOME"/dotfiles/nixos/hosts -maxdepth 1 -mindepth 1 -type d -printf '%f\n' | fzf \
            --color='border:blue' \
            --color='label:white:bold' \
            --color='list-bg:-1' \
            --color='gutter:-1' \
            --color='hl:blue:bold' \
            --color='hl+:green:bold' \
            --color='fg+:white' \
            --color='info:white' \
            --color='pointer:green' \
            --tac \
            --border \
            --margin=10% \
            --padding 5,5 \
            --border-label ' Choose System Which To Rebuild ' \
            --input-label ' Input ' \
            )"

        git -P diff -U0 .
        git add --all

    popd

    echo "NixOS Rebuilding..."

    # Checks if the nvim directory was changed, then updates the flake so that the changes are reflected
    if git diff -P --cached --name-only ./../.config/nvim/. | rg -q "."; then
        sudo nix flake update nvim --no-warn-dirty
    fi

    # # Trying to generalize the above snippet
    # for input in $(rg "^\s+url\s+\=\s+\"path:([A-Za-z0-9./-]+)\";" flake.nix -r '$1' -N | tr -d '[:blank:]')
    # do
    #     if git diff -P --cached --name-only "$input"/. | rg -q "."; then
    #         sudo nix flake update nvim --no-warn-dirty
    #     fi
    # done

    (sudo nixos-rebuild switch --verbose --show-trace --flake .\#"$system" 2>&1 | tee nixos-switch.log) || (cat nixos-switch.log | rg --color=always error && false)

    # Grabs nixos generation info
    gen=$(nixos-rebuild list-generations | rg True | tr -s ' ' | cut -d ' ' -f 1-5) 

    # Commit the changes, with a pre-built message with the system name and the generation info
    echo "$system" "$gen" | git commit -aveF -

popd
