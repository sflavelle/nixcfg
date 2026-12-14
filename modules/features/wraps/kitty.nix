{ self, inputs, ...}: {

    perSystem = { pkgs, lib, self', ... }: {
        packages.neuKitty = inputs.wrapper-modules.wrappers.kitty.wrap {
            inherit pkgs;
            font.name = "0xProto Nerd Font Mono";
            font.size = 9;

            settings = {
              background_opacity = 0.8;
              background_blur = 1;
            };
        };
    };
}
