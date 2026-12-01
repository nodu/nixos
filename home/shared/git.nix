# Shared git configuration: multi-identity, SSH URL rewriting, aliases
{ config, lib, pkgs, ... }:

{
  programs.delta = {
    enable = true;
    enableGitIntegration = true;
    options = {
      line-numbers = true;
      syntax-theme = "OneHalfDark";
      dark = true;
      minus-style = "normal \"#3b1219\"";
      minus-emph-style = "normal \"#6e2532\"";
      plus-style = "normal \"#132d1d\"";
      plus-emph-style = "normal \"#1f5e37\"";
      # Pin the pager instead of relying on $PAGER: tmux panes inherit env
      # from the tmux server, which goes stale when it outlives rebuilds.
      # --mouse makes less claim wheel events so tmux passes scroll through
      # instead of entering copy-mode; no -X so less uses the alternate
      # screen (the tmux wheel binds in tmux.nix also key off that).
      pager = "less -RFi --mouse --wheel-lines=3";
    };
  };

  programs.git = {
    # located here: ~/.config/git/config
    enable = true;
    lfs.enable = true;
    signing = {
      key = "";
      signByDefault = false;
    };
    includes = [
      {
        contents = {
          user = {
            email = "matt@10four.ai";
            name = "Matt Nodurfth";
          };
        };
        condition = "gitdir:~/repos/raiz/";
      }
    ];
    settings = {
      user = {
        name = "Matt Nodurfth";
        email = "mnodurft@gmail.com";
      };
      alias = {
        prettylog = "log --graph --pretty=format:'%Cred%h%Creset -%C(yellow)%d%Creset %s %Cgreen(r) %C(bold blue)<%an>%Creset' --abbrev-commit --date=relative";
        root = "rev-parse --show-toplevel";
        # Opt-in structural diffs via difftastic; default git diff stays on delta
        difft = "difftool --no-prompt --extcmd=difft";
      };
      core = {
        editor = "nvim";
        askPass = ""; # needs to be empty to use terminal for ask pass
      };
      credential.helper = "store"; # want to make this more secure
      branch.autosetuprebase = "always";
      # Only track a remote branch with the same name. A branch cut from
      # origin/main gets no upstream, so push.default = "tracking" can't push it to main.
      branch.autoSetupMerge = "simple";
      color.ui = true;
      github.user = "nodu";
      push.default = "tracking";
      push.autoSetupRemote = true;
      init.defaultBranch = "main";
      # url = {
      #   "git@bitbucket.com:" = {
      #     insteadOf = "https://bitbucket.com/";
      #   };
      #   "git@github.com:" = {
      #     insteadOf = "https://github.com/";
      #   };
      # };
    };
  };
}
