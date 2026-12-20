{ ... }:

{
  # Nushell for exploring. It is NOT the login shell: bash stays the login
  # shell (macOS Nix PATH setup and `nix develop` both rely on a POSIX shell).
  # Start it by typing `nu` from bash, or `nix develop -c nu` in a project.
  programs.nushell.enable = true;

  # Load direnv (`use flake`) environments in nu when cd-ing into a project.
  # direnv itself is enabled in nick.nix.
  programs.direnv.enableNushellIntegration = true;
}
