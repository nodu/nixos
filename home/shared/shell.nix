# Shared shell configuration: zsh, bash, direnv, session variables, shell scripts
{ config, lib, pkgs, ... }:

{
  home.sessionVariables = {
    LANG = "en_US.UTF-8";
    LC_CTYPE = "en_US.UTF-8";
    LC_ALL = "en_US.UTF-8";
    EDITOR = "nvim";
    # --mouse: less claims mouse reporting so tmux passes wheel events through
    # to it instead of entering copy-mode (which can't scroll a -X pager).
    PAGER = "less -FirSwX --mouse --wheel-lines=3";
    MANPAGER = "sh -c 'col -bx | ${pkgs.bat}/bin/bat -l man -p'";
    MANROFFOPT = "-c";
  };

  home.sessionPath = [
    "$HOME/.npm/global/bin"
    "$HOME/.local/bin"
    "$HOME/go/bin"
  ];

  xdg.configFile = {
    "nixos-functions.sh".text = builtins.readFile ../nixos-functions.sh;
    "apps.sh".text = builtins.readFile ../apps.sh;
    "aliases".text = builtins.readFile ../aliases;
    "m-os.sh".text = builtins.readFile ../m-os.sh;
    "fzf-m-os-preview-function.sh".source = config.lib.file.mkOutOfStoreSymlink ../fzf-m-os-preview-function.sh;
  };

  programs.bash = {
    enable = true;
    shellOptions = [ ];
    historyControl = [ "ignoredups" "ignorespace" ];
    initExtra = builtins.readFile ../bashrc;

    shellAliases = {
      ga = "git add";
      gc = "git commit";
      gco = "git checkout";
      gcp = "git cherry-pick";
      gdiff = "git diff";
      gl = "git prettylog";
      gp = "git push";
      gs = "git status";
      gt = "git tag";
    };
  };

  programs.direnv = {
    enable = true;
    enableZshIntegration = true;
    nix-direnv.enable = true;
    # TODO: remove override once nixpkgs is updated past direnv fish test failure
    package = pkgs.direnv.overrideAttrs { doCheck = false; };
  };

  programs.zsh = {
    enable = true;
    # Keep .zshrc in $HOME rather than the future XDG default
    dotDir = config.home.homeDirectory;
    enableCompletion = true;
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;
    autocd = true;

    shellAliases = { };

    history = {
      size = 1000000;
      save = 1000000;
      expireDuplicatesFirst = true;
      extended = true;
      share = true;
    };

    oh-my-zsh = {
      enable = true;
      plugins = [ "git" "z" "fzf" "kubectl" "kube-ps1" "web-search" ];
      theme = "robbyrussell";
    };

    #https://mynixos.com/home-manager/option/programs.zsh.initContent
    initContent = lib.mkMerge [
      (lib.mkOrder 500
        ''
          # Bind Alt+Arrow and Alt+Backspace escape sequences for word navigation/deletion.
          # Alacritty with option_as_alt sends xterm CSI sequences with modifier 3
          # (e.g. \e[1;3D for Alt+Left) which zsh does not bind by default.
          bindkey '\e[1;3D' backward-word        # Alt+Left Arrow
          bindkey '\e[1;3C' forward-word         # Alt+Right Arrow
          bindkey '\e\x7f'  backward-kill-word   # Alt+Backspace
        '')
      (lib.mkOrder 1000
        ''
          # Highlight zsh-autosuggestions ghost text (magenta, bold, underlined)
          ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE="fg=#ff00ff,bold,underline"

          # Add hostname to prompt when connected via SSH (helps distinguish remote sessions)
          if [[ -n "$SSH_CONNECTION" ]]; then
            PROMPT="%{$fg[magenta]%}%m%{$reset_color%} $PROMPT"
          fi

          # Kubernetes context on the right-hand side of the prompt.
          # kube_ps1 is provided by the oh-my-zsh "kube-ps1" plugin (already enabled above).
          RPROMPT='$(kube_ps1)'
          KUBE_PS1_SYMBOL_ENABLE=true      # keep the ⎈ helm-wheel symbol
          KUBE_PS1_NS_ENABLE=true          # show namespace after context
          KUBE_PS1_CTX_COLOR=cyan          # readable on dark terminal
          KUBE_PS1_NS_COLOR=yellow

          # Reset terminal input modes at every prompt. A remote TUI killed mid-session
          # (ssh "Broken pipe") never sends its teardown, leaving mouse reporting on, so
          # moving the mouse over the tmux pane types "35;x;yM" garbage into the shell.
          # zsh itself never wants these modes: 1000/1002/1003 mouse tracking, 1006 SGR
          # mouse encoding, 1004 focus events, 2031 color-scheme reports ("997;1n").
          _reset_term_modes() { print -n '\e[?1000l\e[?1002l\e[?1003l\e[?1006l\e[?1004l\e[?2031l' }
          autoload -Uz add-zsh-hook
          add-zsh-hook precmd _reset_term_modes

          source $HOME/.config/nixos-functions.sh
          source $HOME/.config/apps.sh
          source $HOME/.config/aliases
          source $HOME/.config/m-os.sh
        '')
      (lib.mkOrder 1500
        ''
          # Run git status checks asynchronously -- results print below prompt when ready.
          # Only on a real terminal: apps that capture the shell env (T3 Code) otherwise
          # get this output spliced into env var values.
          if [[ -t 1 ]]; then
            {
              check_git_status ~/repos
              check_git_status ~/.config #nvim
            } &
            disown
          fi
        '')
    ];
  };
}
