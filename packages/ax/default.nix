# Google's AX: runs agents as sandboxed tasks on Kubernetes. Not in nixpkgs.
# https://github.com/google/ax
{
  lib,
  stdenvNoCC,
  fetchurl,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "ax";
  version = "0.4.0";

  # The release binary, because its CLI pins the matching server images.
  # To update, change the version and take the hash from the release's
  # checksums.txt.
  src = fetchurl {
    url = "https://github.com/google/ax/releases/download/v${finalAttrs.version}/ax_darwin_arm64.tar.gz";
    sha256 = "8e0424c80cfb1735069be0a3c922688ca4ea0375b45b5634bdfc02a14c96908e";
  };

  sourceRoot = ".";

  installPhase = ''
    runHook preInstall
    install -Dm755 ax $out/bin/ax
    runHook postInstall
  '';

  meta = {
    description = "Declarative orchestrator for sandboxed AI agent tasks";
    homepage = "https://github.com/google/ax";
    license = lib.licenses.asl20;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = [ "aarch64-darwin" ];
    mainProgram = "ax";
  };
})
