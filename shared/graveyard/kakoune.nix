{
  pkgs,
  ...
}:

{
  environment.systemPackages = with pkgs; [
    kakoune
    kakoune-lsp
    kak-tree-sitter
    file
    fd
  ];
}
