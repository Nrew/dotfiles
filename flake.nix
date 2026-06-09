{
  description = "Owl NixOS Configuration";

  #──────────────────────────────────────────────────────────────────
  # Inputs Configuration
  #──────────────────────────────────────────────────────────────────

  inputs = {
    # NixPKGS
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

    # Nix Darwin (for macOS)
    darwin = {
      url = "github:LnL7/nix-darwin/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Home-Manager
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Catppuccin
    catppuccin.url = "github:catppuccin/nix";

    # Spicetify (Spotify theming)
    spicetify-nix = {
      url = "github:Gerg-L/spicetify-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Homebrew
    nix-homebrew.url = "github:zhaofengli-wip/nix-homebrew";
  };

  #──────────────────────────────────────────────────────────────────
  # Outputs Configuration
  #──────────────────────────────────────────────────────────────────

  outputs =
    {
      self,
      darwin,
      home-manager,
      nix-homebrew,
      nixpkgs,
      nixpkgs-unstable,
      catppuccin,
      spicetify-nix,
      ...
    }@inputs:
    let
      user = "nrew";
      linuxSystems = [ "x86_64-linux" ];
      darwinSystems = [ "aarch64-darwin" ];

      forAllSystems = f: nixpkgs.lib.genAttrs (darwinSystems ++ linuxSystems) f;

      #──────────────────────────────────────────────────────────────────
      # Nixpkgs Configuration
      #──────────────────────────────────────────────────────────────────

      devShell =
        system:
        let
          pkgs = pkgsFor system;
        in
        {
          default =
            with pkgs;
            mkShell {
              nativeBuildInputs = with pkgs; [
                bashInteractive
                git
                nil
                nixpkgs-fmt
              ];

              shellHook = with pkgs; ''
                export EDITOR=vim
              '';
            };
        };

      mkApp = scriptName: system: {
        type = "app";
        program = "${
          ((pkgsFor system).writeScriptBin scriptName ''
            #!/usr/bin/env bash
            PATH=${(pkgsFor system).git}/bin:$PATH
            echo "Running ${scriptName} for ${system}"
            exec ${self}/apps/${system}/${scriptName}
          '')
        }/bin/${scriptName}";
      };
      mkLinuxApps = system: {
        "apply" = mkApp "apply" system;
        "build-switch" = mkApp "build-switch" system;
      };
      mkDarwinApps = system: {
        "apply" = mkApp "apply" system;
        "build" = mkApp "build" system;
        "build-switch" = mkApp "build-switch" system;
        "rollback" = mkApp "rollback" system;
      };

      pkgsFor =
        system:
        import nixpkgs {
          inherit system;
          config = {
            allowUnfree = true;
            allowBroken = false;
          };
          overlays = builtins.attrValues (import ./overlays { inherit inputs; });
        };

      mkSpecialArgs = system: {
        inherit
          inputs
          self
          user
          ;
        pkgs = pkgsFor system;
      };

      #──────────────────────────────────────────────────────────────────
      # macOS (nix-darwin) Configuration
      #──────────────────────────────────────────────────────────────────

      mkDarwinConfiguration =
        system: hostname:
        let
          specialArgs = mkSpecialArgs system;
        in
        darwin.lib.darwinSystem {
          inherit specialArgs;
          modules = [
            { nixpkgs.hostPlatform = system; }
            (./. + "/hosts/${hostname}")

            home-manager.darwinModules.home-manager
            {
              home-manager = {
                useGlobalPkgs = true;
                useUserPackages = true;
                extraSpecialArgs = specialArgs;
                users.${user} = {
                  imports = [
                    ./home
                    catppuccin.homeModules.catppuccin
                    spicetify-nix.homeManagerModules.default
                  ];
                };

                backupFileExtension = "backup";
              };
            }
            nix-homebrew.darwinModules.nix-homebrew
          ];
        };

      #──────────────────────────────────────────────────────────────────
      #  Configuration
      #──────────────────────────────────────────────────────────────────

      legacyPackages = forAllSystems pkgsFor;

    in
    {
      inherit legacyPackages;
      devShells = forAllSystems devShell;

      apps =
        nixpkgs.lib.genAttrs linuxSystems mkLinuxApps // nixpkgs.lib.genAttrs darwinSystems mkDarwinApps;

      #──────────────────────────────────────────────────────────────────
      # Outputs
      #──────────────────────────────────────────────────────────────────

      darwinConfigurations = {
        owl = mkDarwinConfiguration (builtins.head darwinSystems) "owl";
      };

      #──────────────────────────────────────────────────────────────────
      # Overlays Configuration
      #──────────────────────────────────────────────────────────────────

      overlays = import ./overlays { inherit inputs; };

      formatter = forAllSystems (system: (pkgsFor system).nixpkgs-fmt);
    };
}
