final: prev: {
  iosevka-slim = final.stdenvNoCC.mkDerivation (self: {
    pname = "iosevka-slim";
    version = "34.9.2";

    srcs = prev.lib.mapAttrsToList (family: hash: final.fetchurl {
      url = "https://github.com/be5invis/Iosevka/releases/download/v${self.version}/PkgTTF-Unhinted-${family}-${self.version}.zip";
      inherit hash;
    }) {
      Iosevka = "sha256-mNdafTWHxvmBuZntkikQC6vhAst5FwGJY7yortVnu+s=";
      IosevkaTermSlab = "sha256-V4GSN01egT0gnXBRwPyeojjCeFhqOQDg7SxKyo8ITgs=";
    };

    dontUnpack = true; # extract only what's needed below

    nativeBuildInputs = with final; [
      unzip
      python3Packages.fonttools # pyftsubset
    ];

    installPhase = ''
      dir=$out/share/fonts/truetype
      mkdir -p $dir
      for z in $srcs; do
        unzip -j $z "*-"{Regular,Bold,Italic,BoldItalic}.ttf -d $dir
      done

      # keep calt (ligatures); drop cvXX/ssXX variants and unlisted ranges
      # Latin, Greek, punctuation..braille, Powerline, replacement char
      for ttf in $dir/*.ttf; do
        pyftsubset $ttf --output-file=$ttf.sub --name-IDs='*' \
          --layout-features=calt,ccmp,locl,mark,mkmk \
          --unicodes=U+0000-024F,U+0370-03FF,U+2000-28FF,U+E0A0-E0D7,U+FFFD
        mv $ttf.sub $ttf
      done
    '';
  });
}
