{ lib
, appimageTools
, fetchurl
, makeDesktopItem
}:

let
  pname = "wfhelper";
  version = "2.1.1";

  src = fetchurl {
    url = "https://github.com/WFHelper/WFHelper/releases/download/v${version}/WFHelper-${version}.AppImage";
    hash = "sha256-04lf525fLcWC9yI6Bw4PZn0MUZNUfKrypvVqfoCvRdM=";
  };

  extracted = appimageTools.extract { inherit pname version src; };

  desktopItem = makeDesktopItem {
    name = pname;
    desktopName = "WFHelper";
    comment = "Warframe companion: inventory, foundry, relic and riven scanning, market orders";
    exec = "${pname} --no-sandbox %U";
    icon = pname;
    terminal = false;
    categories = [ "Utility" "Game" ];
    startupWMClass = "wfhelper";
  };
in
appimageTools.wrapType2 {
  inherit pname version src;

  # WFHelper lit la mémoire du jeu : pas d'isolation des PIDs
  unsharePid = false;
  unshareUser = false;
  unshareIpc = false;
  unshareUts = false;
  unshareCgroup = false;

  extraPkgs = pkgs: with pkgs; [
    libxkbcommon
    libGL
    vulkan-loader
    wayland
    libsecret
  ];

  extraInstallCommands = ''
    install -Dm444 ${desktopItem}/share/applications/*.desktop \
      -t $out/share/applications

    icon=$(find ${extracted}/usr/share/icons -name '*.png' 2>/dev/null | sort -V | tail -n1)
    if [ -z "$icon" ]; then
      icon=$(find ${extracted} -maxdepth 1 -name '*.png' | head -n1)
    fi
    if [ -n "$icon" ]; then
      install -Dm444 "$icon" $out/share/pixmaps/${pname}.png
    fi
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
