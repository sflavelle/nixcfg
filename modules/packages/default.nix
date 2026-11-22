{ self, inputs, ...}: {

    perSystem = { pkgs, lib, self', ... }: {
        packages.neo = pkgs.callPackage ../../pkgs/neo.nix { };
        packages.sendspin-rs-cli = pkgs.callPackage ../../pkgs/sendspin-rs-cli.nix { };
        packages.vacuumtube = pkgs.callPackage ../../pkgs/vacuumtube.nix { };
    };
}
