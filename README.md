# My Declarative Mac

This is fun.

## Design

Goals:
- Separate system and user levels

## Applying the configuration

From this directory:

1. `nix develop`
2. `apply-nix-configuration`

The script runs `sudo darwin-rebuild switch --flake .` (system layer), then
`home-manager switch --flake .` (user layer). Either command can also be run
on its own. Open a new terminal afterwards to pick up shell changes.

Without entering the dev shell first:

```bash
nix develop -c apply-nix-configuration
```

With direnv allowed for this directory, the dev shell is already loaded, so
`apply-nix-configuration` works directly.

## Home Manager news

`home-manager news --flake .` shows all news relevant to this config through
`$PAGER`, then marks everything as read. Read state is a list of IDs in
`~/.local/share/home-manager/news-read-ids`.

News only changes when the Home Manager input is updated, so read it as part
of updating:

1. `nix flake update`
2. `home-manager build --flake .` — reports how many items are unread.
3. `home-manager news --flake .` if there are any.
4. `home-manager switch --flake .`

To clear a large backlog, save it to a file outside this repo and search it
for modules in use (`git`, `bash`, `direnv`, `darwin`):

```bash
PAGER=cat home-manager news --flake . > ~/hm-news-$(date +%F).txt
```

To silence the unread notice, set `news.display = "silent";` in
`home/nick.nix` (default is `"notify"`).

# originally started with

`nix flake init --template "https://flakehub.com/f/DeterminateSystems/flake-templates/0#nix-darwin"`

and

`nix flake init -t nix-darwin/master`

### References

- https://github.com/nix-darwin/nix-darwin
- https://docs.determinate.systems/guides/nix-darwin/


#### People's Configs

- https://github.com/reckenrode/nixos-configs/
- https://gist.github.com/jmatsushita/5c50ef14b4b96cb24ae5268dab613050

#### Misc Credits

- https://www.asciiart.eu/art-and-design/dividers
- https://emojicombos.com/cat-whiskers
