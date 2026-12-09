{ self, inputs, ... }: {

  flake.nixosConfigurations.homestar = inputs.nixpkgs.lib.nixosSystem {
    modules = [
      # Installs the whole mobile-nixos module set (stage-0/1, depthcharge system
      # type, image builder). `device = null` because the device module below
      # imports the sc7180 family directly.
      (import "${inputs.mobile-nixos}/lib/configuration.nix" { device = null; })

      self.nixosModules.homestarDevice
      self.nixosModules.homestarQuirks
      self.nixosModules.homestarConfig

      # Shared desktop/shell configuration, minus the x86-only packages
      # (commonSetup gates those itself), plus Lily's home-manager profile.
      self.nixosModules.commonSetup
      self.nixosModules.userLily

      # wlroots compositor + noctalia shell; Phosh comes from the host config.
      self.nixosModules.umbriel
    ];
  };

}
