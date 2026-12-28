# The local web app for AX. Not in nixpkgs. Keep its version the same as
# packages/ax: Studio, ax, and the cluster need to match.
# https://github.com/agentexecutor/studio
{
  lib,
  stdenvNoCC,
  fetchurl,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "ax-studio";
  version = "0.4.0";

  # To update, change the version and take the hash from the release's
  # checksums.txt.
  src = fetchurl {
    url = "https://github.com/agentexecutor/studio/releases/download/v${finalAttrs.version}/ax-studio_darwin_arm64.tar.gz";
    sha256 = "681e72fc55e63cd6654da0b98b208884580725a2e6f60929a4469955d1fb4be2";
  };

  sourceRoot = ".";

  installPhase = ''
    runHook preInstall
    install -Dm755 ax-studio $out/bin/ax-studio
    runHook postInstall
  '';

  meta = {
    description = "Local web app for AX";
    homepage = "https://github.com/agentexecutor/studio";
    license = lib.licenses.asl20;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = [ "aarch64-darwin" ];
    mainProgram = "ax-studio";
  };
})
