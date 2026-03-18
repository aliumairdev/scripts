#!/usr/bin/env bash
set -e

echo "🚀 Starting macOS dev setup..."

ZSHRC="$HOME/.zshrc"

add_if_missing() {
  grep -qxF "$1" "$ZSHRC" 2>/dev/null || echo "$1" >> "$ZSHRC"
}

# -------------------------------
# 1. Oh My Zsh
# -------------------------------
echo "🔧 Installing Oh My Zsh..."
RUNZSH=no CHSH=no sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" || true

# -------------------------------
# 2. Homebrew
# -------------------------------
echo "🍺 Installing Homebrew..."
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)" || true

# Detect Homebrew path
if [[ -d "/opt/homebrew/bin" ]]; then
  BREW_PREFIX="/opt/homebrew"
else
  BREW_PREFIX="/usr/local"
fi

eval "$($BREW_PREFIX/bin/brew shellenv)"
add_if_missing "eval \"\$($BREW_PREFIX/bin/brew shellenv)\""

# -------------------------------
# 3. Install dependencies
# -------------------------------
echo "📦 Installing dependencies..."
brew update

brew install \
  git curl wget \
  openssl@3 readline libyaml libffi \
  autoconf automake libtool bison pkg-config \
  coreutils gmp zlib \
  libpq sqlite \
  cmake ninja \
  gpg gawk \
  llvm \
  unzip xz

# -------------------------------
# 4. Install asdf
# -------------------------------
echo "📦 Installing asdf..."
brew install asdf

ASDF_SCRIPT="$(brew --prefix asdf)/libexec/asdf.sh"
add_if_missing ". $ASDF_SCRIPT"
source "$ASDF_SCRIPT"

# -------------------------------
# 5. Environment setup
# -------------------------------
echo "⚙️ Setting environment variables..."

add_if_missing 'export PATH="$HOME/.asdf/shims:$PATH"'
add_if_missing 'export PATH="$HOME/.asdf/bin:$PATH"'

add_if_missing 'export LDFLAGS="-L$(brew --prefix openssl@3)/lib"'
add_if_missing 'export CPPFLAGS="-I$(brew --prefix openssl@3)/include"'
add_if_missing 'export PKG_CONFIG_PATH="$(brew --prefix openssl@3)/lib/pkgconfig"'

add_if_missing 'export RUBY_CONFIGURE_OPTS="--with-openssl-dir=$(brew --prefix openssl@3)"'

add_if_missing 'export MAKEFLAGS="-j$(sysctl -n hw.ncpu)"'

# -------------------------------
# 6. Add asdf plugins
# -------------------------------
echo "🔌 Adding asdf plugins..."

asdf plugin add nodejs https://github.com/asdf-vm/asdf-nodejs.git || true
asdf plugin add ruby https://github.com/asdf-vm/asdf-ruby.git || true
asdf plugin add yarn || true
asdf plugin add rust || true
asdf plugin add flutter || true
asdf plugin add fluttergen || true
asdf plugin add firebase || true
asdf plugin add tmux || true
asdf plugin add supabase-cli || true
asdf plugin add github-cli || true
asdf plugin add chromedriver || true

# Node.js keyring
bash ~/.asdf/plugins/nodejs/bin/import-release-team-keyring

# Reload shell config
source "$ZSHRC"

# -------------------------------
# 7. Install tools
# -------------------------------
echo "⬇️ Installing runtimes..."

asdf install tmux latest && asdf global tmux latest
asdf install yarn latest && asdf global yarn latest
asdf install ruby latest && asdf global ruby latest
asdf install nodejs latest && asdf global nodejs latest
asdf install supabase-cli latest && asdf global supabase-cli latest
asdf install rust latest && asdf global rust latest
asdf install chromedriver latest && asdf global chromedriver latest
asdf install github-cli latest && asdf global github-cli latest
asdf install flutter latest && asdf global flutter latest
asdf install fluttergen latest && asdf global fluttergen latest
asdf install firebase latest && asdf global firebase latest

echo "✅ Setup complete!"
echo "👉 Restart terminal or run: source ~/.zshrc"
