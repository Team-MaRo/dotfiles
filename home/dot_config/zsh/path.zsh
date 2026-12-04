typeset -U path fpath

# Homebrew's default prefixes: Apple Silicon, Intel, Linux.
for _brew in /opt/homebrew/bin/brew /usr/local/bin/brew /home/linuxbrew/.linuxbrew/bin/brew; do
  if [[ -x $_brew ]]; then
    eval "$($_brew shellenv zsh)"
    break
  fi
done
unset _brew
if [[ -n $HOMEBREW_PREFIX ]]; then
  # Generated from home/.chezmoidata/packages.yaml; plain `brew bundle check` and
  # `brew bundle cleanup` use it.
  export HOMEBREW_BUNDLE_FILE=$HOME/.config/homebrew/Brewfile

  # GNU tools ahead of the BSD ones macOS ships.
  for _dir in \
    $HOMEBREW_PREFIX/opt/coreutils/libexec/gnubin \
    $HOMEBREW_PREFIX/opt/make/libexec/gnubin \
    $HOMEBREW_PREFIX/opt/curl/bin \
    $HOMEBREW_PREFIX/opt/openssl@3/bin \
    $HOMEBREW_PREFIX/opt/python/libexec/bin
  do
    [[ -d $_dir ]] && path=($_dir $path)
  done
  unset _dir
fi

# pnpm's default home per OS, set before it exists so pnpm can create it; global commands live
# in its bin folder.
if [[ $OSTYPE == darwin* ]]; then
  export PNPM_HOME=${PNPM_HOME:-$HOME/Library/pnpm}
else
  export PNPM_HOME=${PNPM_HOME:-$HOME/.local/share/pnpm}
fi

if [[ -d $HOME/Library/Android/sdk ]]; then
  export ANDROID_HOME=$HOME/Library/Android/sdk
elif [[ -d $HOME/Android/Sdk ]]; then
  export ANDROID_HOME=$HOME/Android/Sdk
fi

path=(
  $HOME/bin(N/)
  $HOME/.local/bin(N/)
  $HOME/go/bin(N/)
  $HOME/.composer/vendor/bin(N/)
  $HOME/.config/composer/vendor/bin(N/)
  $PNPM_HOME/bin
  $path
  $HOME/.lmstudio/bin(N/)
  "$HOME/Library/Application Support/JetBrains/Toolbox/scripts"(N/)
)

# The lines rustup's and OrbStack's installers add: cargo's bin folder, OrbStack's command-line
# tools and their completions.
[[ -r ~/.cargo/env ]] && . ~/.cargo/env
source ~/.orbstack/shell/init.zsh 2>/dev/null || :

if [[ -n $ANDROID_HOME ]]; then
  # build-tools holds apksigner, the only tool that reads an APK's v2 signature. Newest installed
  # version, numerically sorted (n), so an SDK update can't leave a removed version on the PATH.
  _build_tools=($ANDROID_HOME/build-tools/*(/Nn))
  path+=(
    $ANDROID_HOME/platform-tools(N/)
    $ANDROID_HOME/cmdline-tools/latest/bin(N/)
    ${_build_tools[-1]}
  )
  unset _build_tools
fi

_godot=($HOME/Applications/godot-*/Godot.app/Contents/MacOS(/Nn))
(( $#_godot )) && path+=(${_godot[-1]})
unset _godot

if [[ -n $SSH_CONNECTION ]]; then
  export EDITOR=vim
else
  export EDITOR=nvim
fi
export VISUAL=$EDITOR
