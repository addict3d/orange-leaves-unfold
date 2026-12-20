{ inputs, config, pkgs, ... }:

{
  programs.bash = {
    enable = true;
    initExtra = ''
      source "$HOME/.bash_completions/bigit.sh"
    '';
  };
}
