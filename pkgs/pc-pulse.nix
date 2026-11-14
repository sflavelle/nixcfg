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
    hash = "sha256-yZZIlN4AGiMbk1KcW4cHpOzlwyy3ZE4ZFYyjV+ofjwg=";
  };

  cargoHash = "sha256-ZCv6+LoMlhraY1iCzgEq5Gi7SLY8yV26hokm97IwQc4=";

  meta = {
    description = "Home Assistant agent for monitoring and controlling computers";
    homepage = "https://github.com/elyerinfox/pc-pulse";
    license = lib.licenses.mit;
    mainProgram = "pc-pulse";
    platforms = lib.platforms.linux;
  };
}