{
  fetchFromGitea,
  lib,
  stdenv,
  pkg-config,
  wayland-protocols,
  wayland-scanner,
  wayland,
  fcft,
  pixman,
  patches ? [ ],
  conf ? null,
  unstableGitUpdater,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "dam";
  version = "0-unstable-2025-07-28";

  src = fetchFromGitea {
    domain = "codeberg.org";
    owner = "sewn";
    repo = "dam";
    rev = "74baabffad";
    hash = "sha256-wXJSfkbcEDotUkCu3yU855vVcinlN8Em1upduaSMDmI=";
    fetchSubmodules = true;
  };

  preBuild = lib.optionalString (conf != null) ''
    cp ${conf} config.def.h
  '';

  inherit patches;

  env.NIX_CFLAGS_COMPILE = "-std=gnu17";

  nativeBuildInputs = [
    pkg-config
    wayland-scanner
  ];

  buildInputs = [
    wayland
    wayland-protocols
    fcft
    pixman
  ];

  installFlags = [ "PREFIX=$(out)" ];

  passthru.updateScript = unstableGitUpdater { hardcodeZeroVersion = true; };

  meta = {
    homepage = "https://codeberg.org/sewn/dam";
    description = "Itsy-bitsy dwm-esque bar for river";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ aniruddhgutta ];
    platforms = lib.platforms.linux;
    mainProgram = "dam";
  };
})
