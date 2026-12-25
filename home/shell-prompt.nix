{ ... }:

# Prompt, history and completions shared by bash and nushell.

{
  programs.starship = {
    enable = true;
    enableBashIntegration = true;
    enableNushellIntegration = true;
    settings = {
      # Explicit module list: leaves out the per-language version modules.
      format = builtins.concatStringsSep "" [
        "$username"
        "$hostname"
        "$directory"
        "$git_branch"
        "$git_state"
        "$git_status"
        "$nix_shell"
        "$direnv"
        "$cmd_duration"
        "$line_break"
        "$jobs"
        "$status"
        "$character"
      ];
      # Only overrides live here; starship merges them with its defaults.
      direnv = {
        disabled = false; # off by default in starship
        # Cabinet only when loaded and allowed; text only when something is off.
        format = "[$symbol$loaded$allowed]($style) ";
        symbol = "🗄️";
        allowed_msg = "";
        loaded_msg = "";
        unloaded_msg = "not loaded/";
      };
      git_branch.format = "[$symbol$branch(:$remote_branch)]($style) "; # no "on"
      nix_shell = {
        # Snowflake only: no "via", state or shell name.
        format = "[$symbol]($style)";
        symbol = "❄️ ";
      };
      status.disabled = false; # show non-zero exit codes
    };
  };

  programs.atuin = {
    enable = true;
    enableBashIntegration = true;
    enableNushellIntegration = true;
    # Keep the up arrow as plain shell history; atuin search is on Ctrl-R.
    flags = [ "--disable-up-arrow" ];
    settings = {
      # Local only until we can self-host.
      auto_sync = false;
      # Don't contact the atuin servers to check for new versions.
      update_check = false;
    };
  };

  programs.carapace = {
    enable = true;
    # If carapace's bash completions clash with existing ones,
    # set this to false and keep it for nushell only.
    enableBashIntegration = true;
    enableNushellIntegration = true;
  };
}
