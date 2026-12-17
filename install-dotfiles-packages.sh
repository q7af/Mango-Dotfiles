#!/usr/bin/env bash
set -euo pipefail

SUDO=""
[ "$(id -u)" -ne 0 ] && SUDO="sudo"

detect_pm() {
  if command -v xbps-install >/dev/null 2>&1; then echo xbps
  elif command -v pacman >/dev/null 2>&1; then echo pacman
  elif command -v apt-get >/dev/null 2>&1; then echo apt
  elif command -v dnf >/dev/null 2>&1; then echo dnf
  elif command -v zypper >/dev/null 2>&1; then echo zypper
  elif command -v apk >/dev/null 2>&1; then echo apk
  elif command -v emerge >/dev/null 2>&1; then echo emerge
  else echo unknown
  fi
}

PM=$(detect_pm)
if [ "$PM" = "unknown" ]; then
  echo "Gerenciador de pacotes não suportado." >&2
  exit 1
fi

echo "==> Distro/gerenciador detectado: $PM"

case "$PM" in
  xbps)
    PKGS=(wofi Waybar matugen fish-shell starship foot foot-terminfo fastfetch)
    OPTIONAL=(mango)
    ;;
  pacman)
    PKGS=(wofi waybar fish starship foot fastfetch)
    OPTIONAL=(matugen mango)
    ;;
  apt)
    PKGS=(wofi waybar fish foot fastfetch)
    OPTIONAL=(starship matugen mango)
    ;;
  dnf)
    PKGS=(wofi waybar fish starship foot fastfetch)
    OPTIONAL=(matugen mango)
    ;;
  zypper)
    PKGS=(wofi waybar fish starship foot fastfetch)
    OPTIONAL=(matugen mango)
    ;;
  apk)
    PKGS=(wofi waybar fish starship foot fastfetch)
    OPTIONAL=(matugen mango)
    ;;
  emerge)
    PKGS=(gui-apps/wofi gui-apps/waybar app-shells/fish app-shells/starship gui-apps/foot app-misc/fastfetch)
    OPTIONAL=(matugen mango)
    ;;
esac

install_all() {
  case "$PM" in
    xbps)   $SUDO xbps-install -Sy "$@" ;;
    pacman) $SUDO pacman -Sy --needed --noconfirm "$@" ;;
    apt)    $SUDO apt-get update && $SUDO apt-get install -y "$@" ;;
    dnf)    $SUDO dnf install -y "$@" ;;
    zypper) $SUDO zypper --non-interactive install -y "$@" ;;
    apk)    $SUDO apk add "$@" ;;
    emerge) $SUDO emerge --noreplace --verbose "$@" ;;
  esac
}

install_one() {
  case "$PM" in
    xbps)   $SUDO xbps-install -Sy "$1" ;;
    pacman) $SUDO pacman -Sy --needed --noconfirm "$1" ;;
    apt)    $SUDO apt-get install -y "$1" ;;
    dnf)    $SUDO dnf install -y "$1" ;;
    zypper) $SUDO zypper --non-interactive install -y "$1" ;;
    apk)    $SUDO apk add "$1" ;;
    emerge) $SUDO emerge --noreplace --verbose "$1" ;;
  esac
}

echo "==> Instalando pacotes: ${PKGS[*]}"
if ! install_all "${PKGS[@]}"; then
  echo "!! Falha ao instalar em lote, tentando pacote por pacote..."
  for pkg in "${PKGS[@]}"; do
    if install_one "$pkg"; then
      echo "ok: $pkg"
    else
      echo "!! Não foi possível instalar: $pkg"
    fi
  done
fi

for pkg in "${OPTIONAL[@]:-}"; do
  echo "==> Tentando instalar opcional: $pkg"
  if install_one "$pkg" >/dev/null 2>&1; then
    echo "ok: $pkg"
  else
    case "$pkg" in
      mango)   echo "!! mango (mangowm) não disponível no repo. Veja: https://mangowm.github.io/docs/wm/installation" ;;
      matugen) echo "!! matugen não disponível no repo. Veja: https://github.com/Matugen/matugen" ;;
      starship) echo "!! starship não disponível no repo. Veja: https://starship.rs" ;;
      *) echo "!! $pkg não disponível no repo." ;;
    esac
  fi
done

echo "Concluído."
