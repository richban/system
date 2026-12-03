{
  config,
  pkgs,
  ...
}: {
  home = {
    file.functions = {
      source = ../../../dotfiles/functions;
      target = ".functions";
      recursive = true;
    };
    sessionVariables = {
      TERM = "xterm-256color";
      LANG = "en_US.UTF-8";
      GPG_TTY =
        if pkgs.stdenv.isDarwin
        then "/dev/ttys000"
        else "/dev/tty";
      OBSIDIAN_PATH = "${config.home.homeDirectory}/Developer/second-brain";
    };
  };

  programs.zsh = {
    enable = true;
    dotDir = "${config.xdg.configHome}/zsh";
    enableCompletion = true;
    completionInit = ''
      autoload -U compinit
      local zcdump="''${ZDOTDIR:-$HOME}/.zcompdump"
      if [[ -f "$zcdump" && "$(head -n 1 "$zcdump" 2>/dev/null)" == *"version: $ZSH_VERSION"* ]]; then
        compinit -C -d "$zcdump"
      else
        compinit -d "$zcdump"
      fi
    '';
    syntaxHighlighting.enable = true;
    autosuggestion.enable = true;
    shellAliases = import ./aliases.nix {inherit pkgs;};

    plugins = [
      {
        name = "zsh-autopair";
        src = pkgs.fetchFromGitHub {
          owner = "hlissner";
          repo = "zsh-autopair";
          rev = "449a7c3d095bc8f3d78cf37b9549f8bb4c383f3d";
          sha256 = "3zvOgIi+q7+sTXrT+r/4v98qjeiEL4Wh64rxBYnwJvQ=";
        };
      }
      {
        name = "fzf-tab";
        src = pkgs.fetchFromGitHub {
          owner = "Aloxaf";
          repo = "fzf-tab";
          rev = "master";
          sha256 = "sha256-gvZp8P3quOtcy1Xtt1LAW1cfZ/zCtnAmnWqcwrKel6w=";
        };
      }
      {
        name = "enhancd";
        src = pkgs.fetchFromGitHub {
          owner = "b4b4r07";
          repo = "enhancd";
          rev = "5afb4eb6ba36c15821de6e39c0a7bb9d6b0ba415";
          sha256 = "sha256-pKQbwiqE0KdmRDbHQcW18WfxyJSsKfymWt/TboY2iic=";
        };
        file = "init.sh";
      }
    ];

    initContent = ''
      # History
      setopt histreduceblanks histignorespace histignorealldups share_history

      # Directory navigation
      setopt autocd globdots mark_dirs

      # Completion
      setopt auto_list auto_menu auto_param_keys auto_param_slash list_packed

      # fzf-tab configuration
      # disable sort when completing `git checkout`
      zstyle ':completion:*:git-checkout:*' sort false

      # set descriptions format to enable group support
      zstyle ':completion:*:descriptions' format '[%d]'

      # preview directory's content with exa when completing cd
      zstyle ':fzf-tab:complete:cd:*' fzf-preview 'exa -1 --color=always $realpath'

      # switch group using `,` and `.`
      zstyle ':fzf-tab:*' switch-group ',' '.'

      # show file preview for files and directories
      zstyle ':fzf-tab:complete:*:*' fzf-preview 'bat --color=always --style=numbers --line-range=:500 {}'

      # Misc
      setopt vi no_beep no_flow_control magic_equal_subst correct

      # Key bindings
      bindkey "^F" forward-word
      bindkey "^B" backward-word
      bindkey "^A" beginning-of-line
      bindkey "^E" end-of-line

      # fzf key bindings (Option key overlaps with AeroSpace; use Ctrl+O for cd)
      bindkey "^O" fzf-cd-widget       # CTRL+O for directory search
      bindkey "^R" fzf-history-widget   # CTRL+R for history
      bindkey "^P" fzf-file-widget


      autopair-init
      eval "$(zoxide init zsh)"

      # Source custom functions
      . ~/.functions

      # Keep Rex CLI on PATH after nix-darwin/home-manager PATH setup
      if [ -n "$REX_BIN_DIR" ]; then
        export PATH="$REX_BIN_DIR:$PATH"
      elif [ -x "/Applications/Rex Beta.app/Contents/Helpers/Rex Server.rex/Contents/MacOS/rex" ]; then
        export PATH="$PATH:/Applications/Rex Beta.app/Contents/Helpers/Rex Server.rex/Contents/MacOS"
      fi

    '';

    history = {
      size = 10000;
      path = "${config.xdg.dataHome}/zsh/history";
    };
  };
}
