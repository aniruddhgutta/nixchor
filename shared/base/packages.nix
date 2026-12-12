{
  pkgs,
  ...
}:

{
  environment.systemPackages = with pkgs; [
    # core
    mkpasswd
    doas-sudo-shim
    dash
    git
    git-lfs
    killall
    ps_mem
    curl
    openssh

    # shell
    yash
    eza
    fzf
    jq
    comma-with-db

    # yazi
    yazi
    p7zip
    chafa
    poppler

    # cli
    rsync
    aria2
    nix-tree

    # tui
    htop
    btop
    powertop
    impala

    # text editor
    nixd
    nixfmt
    shfmt

    # trim helix grammars
    (pkgs.helix.override {
      includeGrammarIf = g: builtins.elem g.name [
        # your languages
        "bash" "c" "cpp" "python" "rust" "go" "nix" "scheme" "lua"

        # build and config files
        "cmake" "make" "meson" "just" "dockerfile" "toml" "yaml" "json"
        "json5" "ini" "ld" "devicetree" "kconfig"

        # markdown and docs
        "markdown" "markdown_inline" "html" "css" "javascript"

        # go and rust extras, git
        "gomod" "gowork" "gotmpl" "go-format-string" "rust-format-args"
        "gitcommit" "git-config" "git-rebase" "gitignore" "gitattributes"
        "diff"

        # injected into other languages
        "comment" "regex" "jsdoc" "query"
      ];
    })
  ];
}
