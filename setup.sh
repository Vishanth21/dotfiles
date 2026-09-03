#!/bin/bash

cd ~/dotfiles/ 
# sudo pacman -Syu skip during testing

skip_install=("assets" "mimeapps" ".git")
skip_stow=("assets" ".git")
to_install_extra=()
to_install=()
to_stow=()
dirs=( compgen -d )

for dir in "${dirs[@]}"; do 
  if ![["$dir" in "$skip_install"]]; then 
    if command -v "$dir" &> /dev/null; then 
      echo "$dir ok"
    elif pacman -Qn "$dir" &> /dev/null; then 
      to_install+=("$dir")
    else to_install_extra+=("$dir")
    fi 
  fi 



