{
  pkgs,
  ...
}:

{
  programs.plymouth = {
    enable = true;
    theme = pkgs.finix-plymouth;
    font = "${pkgs.inter}/share/fonts/truetype/InterVariable.ttf";
  };
}
