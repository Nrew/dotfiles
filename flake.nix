{
  description = "Nix configuration for Owl (macOS) and Crow (Linux)";

  #──────────────────────────────────────────────────────────────────
  # Inputs
  #──────────────────────────────────────────────────────────────────

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

    # Nix Darwin (for macOS)
    # nix-darwin moved out of LnL7 to its own org in 2025; the old path is only
    # a redirect. master is the branch that pairs with nixpkgs-unstable.
    darwin = {
      url = "github:nix-darwin/nix-darwin/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Home-Manager
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Catppuccin
    # Deliberately NOT following nixpkgs: catppuccin.cachix.org is populated by
    # CI against catppuccin's own pin, so overriding it turns every cache hit
    # into a local build of whiskers (rust) and the palette derivations.
    catppuccin.url = "github:catppuccin/nix";

    # Spicetify (Spotify theming)
    spicetify-nix = {
      url = "github:Gerg-L/spicetify-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Homebrew
    nix-homebrew.url = "github:zhaofengli-wip/nix-homebrew";

    # Prebuilt nix-index database, refreshed weekly upstream. Without it the
    # index has to be generated locally, which takes tens of minutes and then
    # goes stale; this is what makes command-not-found and comma actually work.
    nix-index-database = {
      url = "github:nix-community/nix-index-database";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  #──────────────────────────────────────────────────────────────────
  # Outputs
  #──────────────────────────────────────────────────────────────────

  outputs =
    {
      self,
      darwin,
      home-manager,
      nix-homebrew,
      nixpkgs,
      ...
    }@inputs:
    let
      user = "nrew";
      linuxSystems = [ "x86_64-linux" ];
      darwinSystems = [ "aarch64-darwin" ];

      forAllSystems = f: nixpkgs.lib.genAttrs (darwinSystems ++ linuxSystems) f;

      specialArgs = {
        inherit inputs self user;
      };

      # Home-manager wiring shared by the Owl and Crow hosts.
      # Platform-specific home modules are passed per host because imports
      # cannot depend on pkgs without infinite recursion.
      mkHome = hostModules: {
        home-manager = {
          useGlobalPkgs = true;
          useUserPackages = true;
          extraSpecialArgs = specialArgs;
          backupFileExtension = "backup";
          users.${user}.imports = [ ./home ] ++ hostModules;
        };
      };

      #──────────────────────────────────────────────────────────────────
      # Apps (wrappers around the scripts in apps/<system>/)
      #──────────────────────────────────────────────────────────────────

      mkApp = scriptName: system: {
        type = "app";
        program = "${
          (nixpkgs.legacyPackages.${system}.writeScriptBin scriptName ''
            #!/usr/bin/env bash
            PATH=${nixpkgs.legacyPackages.${system}.git}/bin:$PATH
            echo "Running ${scriptName} for ${system}"
            exec ${self}/apps/${system}/${scriptName}
          '')
        }/bin/${scriptName}";
      };
      mkLinuxApps = system: {
        "build-switch" = mkApp "build-switch" system;
        "check" = mkApp "check" system;
        "update" = mkApp "update" system;
      };
      mkDarwinApps = system: {
        "build" = mkApp "build" system;
        "build-switch" = mkApp "build-switch" system;
        "rollback" = mkApp "rollback" system;
        "check" = mkApp "check" system;
        "update" = mkApp "update" system;
      };
    in
    {
      #──────────────────────────────────────────────────────────────────
      # Hosts
      #──────────────────────────────────────────────────────────────────

      darwinConfigurations.owl = darwin.lib.darwinSystem {
        inherit specialArgs;
        modules = [
          { nixpkgs.hostPlatform = "aarch64-darwin"; }
          ./hosts/owl
          home-manager.darwinModules.home-manager
          (mkHome [ ./modules/owl ])
          nix-homebrew.darwinModules.nix-homebrew
        ];
      };

      nixosConfigurations.crow = nixpkgs.lib.nixosSystem {
        inherit specialArgs;
        modules = [
          { nixpkgs.hostPlatform = "x86_64-linux"; }
          ./hosts/crow
          home-manager.nixosModules.home-manager
          (mkHome [ ./modules/crow ])
        ];
      };

      #──────────────────────────────────────────────────────────────────
      # Tooling
      #──────────────────────────────────────────────────────────────────

      apps =
        nixpkgs.lib.genAttrs linuxSystems mkLinuxApps // nixpkgs.lib.genAttrs darwinSystems mkDarwinApps;

      devShells = forAllSystems (
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
        in
        {
          default = pkgs.mkShell {
            packages = with pkgs; [
              git
              nixd
              nixfmt
            ];
          };
        }
      );

      formatter = forAllSystems (system: nixpkgs.legacyPackages.${system}.nixfmt-tree);
    };
}
