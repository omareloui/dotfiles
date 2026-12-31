{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
  clang,
  makeWrapper,
  ...
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "blood";
  version = "0.0.28";

  src = fetchurl {
    url = "https://github.com/anomalyco/blood/releases/download/v${finalAttrs.version}/blood-${finalAttrs.version}-linux-x86_64.tar.gz";
    hash = "sha256-ZyL0jsBAcBdZXAU5aCB3EyOFYHcQ8WV+N2aISmSDNls=";
  };

  sourceRoot = ".";

  nativeBuildInputs = [autoPatchelfHook makeWrapper];
  buildInputs = [stdenv.cc.cc.lib];

  dontConfigure = true;
  dontBuild = true;
  dontStrip = true;

  # The compiler locates `std-store/` next to its own executable, so keep the
  # toolchain together under lib/ and expose wrappers in bin/.
  installPhase = ''
    runHook preInstall

    mkdir -p $out/lib/blood $out/bin
    cp -r blood blood-dev std-store $out/lib/blood/

    for exe in blood blood-dev; do
      # Use this toolchain instead of auto-dispatching to ~/.blood, and link with
      # the Nix-wrapped clang (an unwrapped one can't find crt*.o / libc).
      makeWrapper $out/lib/blood/$exe $out/bin/$exe \
        --set-default BLOOD_TOOLCHAIN local \
        --set-default BLOOD_TOOLCHAIN_AUTO 0 \
        --set-default BLOOD_CC ${clang}/bin/clang
    done

    runHook postInstall
  '';

  meta = {
    description = "Blood systems programming language toolchain";
    homepage = "https://github.com/anomalyco/blood";
    sourceProvenance = [lib.sourceTypes.binaryNativeCode];
    platforms = ["x86_64-linux"];
    mainProgram = "blood";
  };
})
