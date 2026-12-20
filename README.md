# dotfiles

Managed with [chezmoi](https://www.chezmoi.io/).

## Usage

```sh
chezmoi init Vishanth21/dotfiles   # clone
chezmoi apply                      # write files to home

chezmoi update                     # pull + apply
chezmoi edit --apply               # edit a file, apply on exit
chezmoi add <file>                 # start tracking a file
chezmoi diff                       # preview changes
```

## Encrypted files

Place age identity at `~/.config/chezmoi/key-pq.txt` before `chezmoi init`.
