{ self, inputs, ...}: {

    perSystem = { pkgs, lib, self', ... }: {
        packages.neuAlacritty = inputs.wrapper-modules.wrappers.alacritty.wrap {
            inherit pkgs;
            settings = {
              font.normal = {
                family = "0xProto Nerd Font Mono";
              };
              font.size = 9;

              colors.transparent_background_colors = false;

              window = {
                opacity = 0.8;
                blur = true;
              };
            };
        };
    };
}
