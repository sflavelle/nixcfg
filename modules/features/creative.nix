{ self, inputs, ... }: {

  flake.nixosModules.creativePrograms = { config, pkgs, ... }: {

    imports = [
      inputs.artcraft.nixosModules.default
    ];


    programs.artcraft.enable = true;

    environment.systemPackages = with pkgs; [
      bitwig-studio inputs.demucs.packages.x86_64-linux.demucs
      davinci-resolve-studio
      godot
    ];

  };
}
