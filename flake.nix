{
  description = "nick's macOS cfg";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

    # system-level
    nix-darwin.url = "github:nix-darwin/nix-darwin/master";
    nix-darwin.inputs.nixpkgs.follows = "nixpkgs";

    # Determinate 3.* module
    determinate.url = "https://flakehub.com/f/DeterminateSystems/determinate/3";

    # user-level
    home-manager-unstable.url = "github:nix-community/home-manager";
    home-manager-unstable.inputs.nixpkgs.follows = "nixpkgs";

    nvim.url = "github:addict3d/cautious-barnacle";
  };

  outputs =
    { self, ... }@inputs:
    let
      # in a new install...
      # The values for `username` and `system` supplied here are used to construct the hostname
      # for your system, of the form `${username}-${system}`. Set these values to what you'd like
      # the output of `scutil --get LocalHostName` to be.

      # Your system username
      username = "nick";

      # Your system type (Apple Silicon)
      system = "aarch64-darwin";

      # here instead, we use the real existing hostname
      # (for migrating from other existing nix-darwin cfg)
      hostname = "Acer-rubrum";
    in
    {

      #      ....           ....           ....           ....
      #     ||             ||             ||             ||
      # /"""l|\        /"""l|\        /"""l|\        /"""l|\
      #/_______\      /_______\      /_______\      /_______\
      #|  .-.  |------|  .-.  |------|  .-.  |------|  .-.  |------
      # __|L|__| .--. |__|L|__| .--. |__|L|__| .--. |__|L|__| .--.
      #_\  \\p__`o-o'__\  \\p__`o-o'__\  \\p__`o-o'__\  \\p__`o-o'_
      #------------------------------------------------------------
      #------------------------------------------------------------
      #
      # User configuration
      #
      homeConfigurations."${username}@${hostname}" =
        let
          pkgs = import inputs.nixpkgs { inherit system; };
        in
        inputs.home-manager-unstable.lib.homeManagerConfiguration {
          inherit pkgs;
          extraSpecialArgs = {
            inherit inputs;
          };
          modules = [
            ./home/nick.nix
          ];
        };

      #
      # ₍^. .^₎⟆
      #
      # System configuration
      #
      darwinConfigurations."${hostname}" = inputs.nix-darwin.lib.darwinSystem {
        inherit system;
        modules = [
          # Add the determinate nix-darwin module
          inputs.determinate.darwinModules.default
          # Apply the modules output by this flake
          self.darwinModules.base
          self.darwinModules.nixConfig

          ./darwin/red-Maple.nix
        ];
      };

      # nix-darwin module outputs
      darwinModules = {
        # Some base configuration
        base =
          {
            config,
            pkgs,
            lib,
            ...
          }:
          {
            # Required for nix-darwin to work
            system.stateVersion = 1;

            users.users.${username} = {
              name = username;

              home = "/Users/${username}";
              # see https://github.com/nix-community/home-manager/issues/4026

              description = "Nick Bathum";

              # user already exists, so run this too:
              # `chsh -s /run/current-system/sw/bin/bash`
              shell = pkgs.bashInteractive;

              # See the reference docs for more on user config:
              # https://nix-darwin.github.io/nix-darwin/manual/#opt-users.users
            };

            # Other configuration parameters
            # See here: https://nix-darwin.github.io/nix-darwin/manual

            # Allow `chsh` to be happy with bash
            environment.shells = with pkgs; [
              bashInteractive
              nushell
            ];
          };

        # Nix configuration
        nixConfig =
          {
            config,
            pkgs,
            lib,
            ...
          }:
          {
            # Let Determinate Nix handle your Nix configuration
            nix.enable = false;

            # Custom Determinate Nix settings written to /etc/nix/nix.custom.conf
            determinateNix.customSettings = {
              # Enables parallel evaluation (remove this setting or set the value to 1 to disable)
              eval-cores = 0;
              extra-experimental-features = [
                "build-time-fetch-tree" # Enables build-time flake inputs
                "parallel-eval" # Enables parallel evaluation
              ];
              # Other settings
              trusted-users = [ "nick" ];
            };
          };

        # Add other module outputs here
      };

      # Development environment
      devShells.${system}.default =
        let
          pkgs = import inputs.nixpkgs { inherit system; };
        in
        pkgs.mkShellNoCC {
          packages = with pkgs; [
            # Shell script for applying both layers of this flake: the nix-darwin
            # system configuration, then the standalone Home Manager configuration.
            # The layers stay independent; this only runs their two commands in order.
            (writeShellApplication {
              name = "apply-nix-configuration";
              runtimeInputs = [
                # Make the darwin-rebuild and home-manager packages available in the script
                inputs.nix-darwin.packages.${system}.darwin-rebuild
                inputs.home-manager-unstable.packages.${system}.home-manager
              ];
              text = ''
                # Each layer is switched only when its evaluated store path differs
                # from the active one. Equal paths mean identical inputs, so there
                # is nothing to build or activate. To re-run activation anyway
                # (e.g. to undo drift made outside Nix), run the switch by hand.
                echo "> Applying nix-darwin configuration... ✨"

                want=$(nix eval --raw ".#darwinConfigurations.${hostname}.system.outPath")
                have=$(readlink /run/current-system || true)
                if [ "$want" = "$have" ]; then
                  echo "> nix-darwin system is unchanged, skipping switch ⏭️"
                else
                  echo "> Running darwin-rebuild switch as root..."
                  sudo darwin-rebuild switch --flake .
                  echo "> darwin-rebuild switch was successful ✅"
                fi

                want=$(nix eval --raw '.#homeConfigurations."${username}@${hostname}".activationPackage.outPath')
                have=$(readlink -f "$HOME/.local/state/home-manager/gcroots/current-home" || true)
                if [ "$want" = "$have" ]; then
                  echo "> home-manager generation is unchanged, skipping switch ⏭️"
                else
                  echo "> Running home-manager switch as $USER..."
                  home-manager switch --flake .
                  echo "> home-manager switch was successful ✅"
                fi

                echo "> macOS config is up to date 🚀"
              '';
            })

            self.formatter.${system}
          ];
        };

      # Nix formatter
      # This applies the formatter that follows RFC 166, which defines a standard format:
      # https://github.com/NixOS/rfcs/pull/166

      # To format all Nix files:
      # git ls-files -z '*.nix' | xargs -0 -r nix fmt
      # To check formatting:
      # git ls-files -z '*.nix' | xargs -0 -r nix develop --command nixfmt --check
      formatter.${system} = inputs.nixpkgs.legacyPackages.${system}.nixfmt;
    };
}
