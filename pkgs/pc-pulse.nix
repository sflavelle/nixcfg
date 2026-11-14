# Please note: This was initially drafted by Copilot as a quick-start for personal use.
# Future commits are made by a human.
{
  lib,
  rustPlatform,
  fetchFromGitHub,
}:

let
  version = "0.3.2";
in
rustPlatform.buildRustPackage {
  pname = "pc-pulse";
  inherit version;

  src = fetchFromGitHub {
    owner = "elyerinfox";
    repo = "pc-pulse";
    rev = "v${version}";
    hash = lib.fakeHash;
  };

  cargoHash = lib.fakeHash;

  meta = {
    description = "Home Assistant agent for monitoring and controlling computers";
    homepage = "https://github.com/elyerinfox/pc-pulse";
    license = lib.licenses.mit;
    mainProgram = "pc-pulse";
    platforms = lib.platforms.linux;
  };
}