{ self, inputs, ...}: {

    perSystem = { pkgs, lib, self', ... }: {
        packages.neuKitty = inputs.wrapper-modules.wrappers.kitty.wrap {
            inherit pkgs;
            font.name = "BigBlueTerm Nerd Font Mono";
            font.size = 9;
        };
    };
}
