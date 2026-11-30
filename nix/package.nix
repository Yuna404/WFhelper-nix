{ lib
, stdenvNoCC
, appimageTools
, fetchurl
, glibc
, makeDesktopItem
, makeWrapper
, patchelf
}:

let
  pname = "wfhelper";
  version = "2.1.1";

  src = fetchurl {
    url = "https://github.com/WFHelper/WFHelper/releases/download/v${version}/WFHelper-${version}.AppImage";
    hash = "sha256-04lf525fLcWC9yI6Bw4PZn0MUZNUfKrypvVqfoCvRdM=";
  };

  extracted = appimageTools.extract { inherit pname version src; };

  # Keep the AppImage's library set without running its Bubblewrap launcher.
  runtime = appimageTools.wrapType2 {
    inherit pname version src;
    extraPkgs = pkgs: with pkgs; [
      libxkbcommon
      libGL
      vulkan-loader
      wayland
      libsecret
    ];
  };
  runtimeLibs = "${runtime.fhsenv}/usr/lib64";
  interpreter = "${lib.getLib glibc}/lib/ld-linux-x86-64.so.2";

  desktopItem = makeDesktopItem {
    name = pname;
    desktopName = "WFHelper";
    comment = "Warframe companion: inventory, foundry, relic and riven scanning, market orders";
    exec = "${pname} %U";
    icon = pname;
    terminal = false;
    categories = [ "Utility" "Game" ];
    startupWMClass = "wfhelper";
  };
in
stdenvNoCC.mkDerivation {
  inherit pname version;

  dontUnpack = true;
  dontPatchELF = true;
  dontStrip = true;
  nativeBuildInputs = [ makeWrapper patchelf ];

  installPhase = ''
    runHook preInstall

    app="$out/libexec/${pname}"
    mkdir -p "$out/bin" "$out/libexec"
    cp -R ${extracted} "$app"
    chmod u+w "$app/wfhelper" "$app/chrome_crashpad_handler"
    patchelf --set-interpreter ${interpreter} "$app/wfhelper"
    patchelf --set-interpreter ${interpreter} "$app/chrome_crashpad_handler"
    makeWrapper "$app/wfhelper" "$out/bin/${pname}" \
      --prefix LD_LIBRARY_PATH : "$app:$app/usr/lib:${runtimeLibs}"

    install -Dm444 ${desktopItem}/share/applications/*.desktop \
      -t $out/share/applications

    icon=$(find ${extracted}/usr/share/icons -name '*.png' 2>/dev/null | sort -V | tail -n1)
    if [ -z "$icon" ]; then
      icon=$(find ${extracted} -maxdepth 1 -name '*.png' | head -n1)
    fi
    if [ -n "$icon" ]; then
      install -Dm444 "$icon" $out/share/pixmaps/${pname}.png
    fi

    runHook postInstall
  '';

  doInstallCheck = true;
  installCheckPhase = ''
    runHook preInstallCheck
    app="$out/libexec/${pname}"
    ${interpreter} --library-path "$app:$app/usr/lib:${runtimeLibs}" --list "$app/wfhelper"
    runHook postInstallCheck
  '';

  meta = {
    description = "WFHelper, unofficial Warframe companion app";
    homepage = "https://github.com/WFHelper/WFHelper";
    license = lib.licenses.mit;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = [ "x86_64-linux" ];
    mainProgram = pname;
  };
}
