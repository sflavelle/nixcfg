{
  lib,
  rustPlatform,
  fetchFromGitHub,
  pkg-config,
  pipewire,
  stdenv,
  alsa-lib,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "sendspin-rs-cli";
  version = "0.0.10";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "s3than";
    repo = "sendspin-rs-cli";
    tag = "v${finalAttrs.version}";
    hash = "sha256-0HReZL+rvxK3EZcAoqZpsFoy+kiNdGr2SdQ88kGF4aI=";
  };

  cargoHash = "sha256-wnCE36TzQUDY2k6da2o4sQ6P/MT/8Z5Q80rZmGESpT0=";

  nativeBuildInputs = [
    pkg-config
    rustPlatform.bindgenHook
  ];

  buildInputs = [
    pipewire
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    alsa-lib
  ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "A high-performance Rust CLI audio player that connects to Music Assistant and plays synchronized audio using the Sendspin protocol";
    homepage = "https://github.com/s3than/sendspin-rs-cli";
    changelog = "https://github.com/s3than/sendspin-rs-cli/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ ];
    mainProgram = "sendspin-rs-cli";
  };
})
