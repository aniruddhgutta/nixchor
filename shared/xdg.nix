{
  pkgs,
  ...
}:

{
  xdg = {
    icons.enable = true;
    mime.enable = true;
  };

  environment.systemPackages = [ pkgs.xdg-utils ];
}
