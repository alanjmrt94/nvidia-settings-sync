#!/usr/bin/env bash
# Tests de CLI: no descargan ni instalan nvidia-settings.
# shellcheck disable=SC2016
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
BIN="$ROOT/nvidia-settings-sync"
fail=0

assert_ok() {
  local msg="$1"
  shift
  if "$@"; then
    return 0
  fi
  echo "FAIL: $msg" >&2
  fail=1
}

assert_fail() {
  local msg="$1"
  shift
  if "$@"; then
    echo "FAIL: $msg" >&2
    fail=1
  fi
}

assert_grep() {
  local msg="$1" pattern="$2"
  shift 2
  local out
  out="$("$@" 2>&1 || true)"
  if [[ "$out" != *"$pattern"* ]]; then
    echo "FAIL: $msg" >&2
    echo "$out" >&2
    fail=1
  fi
}

# Cargar funciones sin ejecutar main.
# shellcheck disable=SC1090
source "$BIN"

assert_ok "versions_equal 620.73.04 / 620.73.4" versions_equal 620.73.04 620.73.4
assert_ok "versions_equal 550.120 / 550.120.0" versions_equal 550.120 550.120.0
assert_fail "versions_equal 620.73.04 / 620.85" versions_equal 620.73.04 620.85
assert_ok "looks_like_version" looks_like_version 620.73.04
assert_fail "looks_like_version NVML" looks_like_version "FailedtoinitializeNVML"
assert_ok "versions_compatible 620.85 / 620.85.02" versions_compatible 620.85 620.85.02
assert_fail "versions_compatible 620.85 / 620.73.04" versions_compatible 620.85 620.73.04

assert_ok "prefix /usr/local" bash -c 'source "$1"; safe_prefix /usr/local >/dev/null' _ "$BIN"
assert_fail "prefix /usr" bash -c 'source "$1"; safe_prefix /usr >/dev/null' _ "$BIN"
assert_fail "prefix relativo" bash -c 'source "$1"; safe_prefix usr/local >/dev/null' _ "$BIN"
assert_fail "prefix .." bash -c 'source "$1"; safe_prefix /tmp/../etc >/dev/null' _ "$BIN"
assert_ok "prefix /opt/nvidia" bash -c 'source "$1"; safe_prefix /opt/nvidia >/dev/null' _ "$BIN"

if tar_member_unsafe "nvidia-settings-620.73.04/src/Makefile"; then
  echo "FAIL: tar member normal marked unsafe" >&2
  fail=1
fi
if ! tar_member_unsafe "../etc/passwd"; then
  echo "FAIL: tar member .. not rejected" >&2
  fail=1
fi
if ! tar_member_unsafe "/etc/passwd"; then
  echo "FAIL: tar absolute member not rejected" >&2
  fail=1
fi
if tar_member_unsafe "foo..bar/file"; then
  echo "FAIL: tar member with .. in the name rejected" >&2
  fail=1
fi

assert_ok "--version" "$BIN" --version
assert_ok "bash -n script" bash -n "$BIN"
# En CI/PPA puede no haber nvidia-settings; la función tiene que devolver 0 o 1, sin abortar.
settings_bin_rc=0
bash -c 'source "$1"; settings_bin >/dev/null' _ "$BIN" || settings_bin_rc=$?
if [[ "$settings_bin_rc" -ne 0 && "$settings_bin_rc" -ne 1 ]]; then
  echo "FAIL: settings_bin exit $settings_bin_rc" >&2
  fail=1
fi
lib_tmp="$(mktemp -d)"
mkdir -p "$lib_tmp/lib"
touch "$lib_tmp/lib/libnvidia-gtk3.so.620.73.04" "$lib_tmp/lib/libnvidia-gtk3.so.620.85.02"
if ! NVIDIA_SETTINGS_SYNC_PREFIX="$lib_tmp" bash -c 'source "$1"; PREFIX_LOCAL="$2"; leftover_libs 620.85.02' _ "$BIN" "$lib_tmp"; then
  echo "FAIL: leftover_libs should detect a previous .so" >&2
  fail=1
fi
rm -f "$lib_tmp/lib/libnvidia-gtk3.so.620.73.04"
if NVIDIA_SETTINGS_SYNC_PREFIX="$lib_tmp" bash -c 'source "$1"; PREFIX_LOCAL="$2"; leftover_libs 620.85.02' _ "$BIN" "$lib_tmp"; then
  echo "FAIL: leftover_libs should be clean when only the target .so remains" >&2
  fail=1
fi
rm -rf "$lib_tmp"
auto_valid_tmp="$(mktemp -d)"
if NVIDIA_SETTINGS_SYNC_AUTOSTART_DIR="$auto_valid_tmp" bash -c 'source "$1"; autostart_valid' _ "$BIN"; then
  echo "FAIL: autostart_valid should fail without desktop/helper" >&2
  fail=1
fi
rm -rf "$auto_valid_tmp"
assert_grep "help lists version" "--version" env UI_LANG=en "$BIN" --help
assert_grep "help ES" "Uso:" env UI_LANG=es "$BIN" help
assert_grep "help lists sudo-enable" "sudo-enable" env UI_LANG=en "$BIN" --help
assert_grep "help lists cleanup" "cleanup" env UI_LANG=en "$BIN" --help
# No invocar el CLI sudo-enable: si hay timestamp de sudo, eleva y activa el modo sin clave.
assert_fail "enable_nopasswd_root without root" bash -c 'source "$1"; enable_nopasswd_root >/dev/null' _ "$BIN"
assert_fail "sudo-check without root" "$BIN" sudo-check
assert_fail "unknown option" "$BIN" --foo
assert_fail "prefix /usr via env" env NVIDIA_SETTINGS_SYNC_PREFIX=/usr "$BIN" sync --dry-run
assert_ok "status" "$BIN" status
hint_en="$(UI_LANG=en bash -c 'source "$1"; t hint_install' _ "$BIN")"
hint_es="$(UI_LANG=es bash -c 'source "$1"; t hint_install' _ "$BIN")"
more_en="$(UI_LANG=en bash -c 'source "$1"; t more_hint' _ "$BIN")"
more_es="$(UI_LANG=es bash -c 'source "$1"; t more_hint' _ "$BIN")"
[[ "$hint_en" == "[Y/n/m]" ]] || {
  echo "FAIL: EN install hint should default to Y" >&2
  fail=1
}
[[ "$hint_es" == "[S/n/m]" ]] || {
  echo "FAIL: ES install hint should default to S" >&2
  fail=1
}
[[ "$more_en" == "m = show more" ]] || {
  echo "FAIL: EN more hint" >&2
  fail=1
}
[[ "$more_es" == "m = ver más" ]] || {
  echo "FAIL: ES more hint" >&2
  fail=1
}
auto_hint_en="$(UI_LANG=en bash -c 'source "$1"; t hint_autostart' _ "$BIN")"
auto_hint_es="$(UI_LANG=es bash -c 'source "$1"; t hint_autostart' _ "$BIN")"
[[ "$auto_hint_en" == "[Y/n]" ]] || {
  echo "FAIL: EN autostart hint should default to Y" >&2
  fail=1
}
[[ "$auto_hint_es" == "[S/n]" ]] || {
  echo "FAIL: ES autostart hint should default to S" >&2
  fail=1
}

gtk_tmp="$(mktemp -d)"
mkdir -p "$gtk_tmp/gtk3"
touch "$gtk_tmp/libnvidia-gtk3.so"
found="$(bash -c 'source "$1"; find_built_artifact "$2" libnvidia-gtk3.so gtk3' _ "$BIN" "$gtk_tmp")"
[[ "$found" == "$gtk_tmp/libnvidia-gtk3.so" ]] || {
  echo "FAIL: find GTK lib in build dir root" >&2
  fail=1
}
rm -f "$gtk_tmp/libnvidia-gtk3.so"
touch "$gtk_tmp/gtk3/libnvidia-gtk3.so"
found="$(bash -c 'source "$1"; find_built_artifact "$2" libnvidia-gtk3.so gtk3' _ "$BIN" "$gtk_tmp")"
[[ "$found" == "$gtk_tmp/gtk3/libnvidia-gtk3.so" ]] || {
  echo "FAIL: find GTK lib in gtk3 subdir" >&2
  fail=1
}
rm -rf "$gtk_tmp"

auto_tmp="$(mktemp -d)"
NVIDIA_SETTINGS_SYNC_AUTOSTART_DIR="$auto_tmp" bash -c 'source "$1"; write_autostart_desktop /usr/local/libexec/nvidia-settings-sync' _ "$BIN"
assert_grep "autostart desktop exec" "Exec=/usr/local/libexec/nvidia-settings-sync autostart" cat "$auto_tmp/nvidia-settings-sync.desktop"
if ! NVIDIA_SETTINGS_SYNC_AUTOSTART_DIR="$auto_tmp" bash -c 'source "$1"; autostart_enabled' _ "$BIN"; then
  echo "FAIL: autostart should be enabled after writing desktop" >&2
  fail=1
fi
rm -rf "$auto_tmp"
if [[ "$(id -u)" -ne 0 ]] && ! sudo -n true >/dev/null 2>&1; then
  assert_fail "autostart-enable without root" "$BIN" autostart-enable
fi
missing_fn="$(bash -c 'source "$1"; missing_build_summary' _ "$BIN")"
# En este host de desarrollo pueden faltar pkgs; la función tiene que devolver texto o vacío, sin abortar.
[[ "$missing_fn" == *[[:cntrl:]]* ]] && {
  echo "FAIL: missing_build_summary control chars" >&2
  fail=1
}

drv="$("$BIN" status | awk '/^driver cargado:|^loaded driver:/{print $NF}')"
if [[ "$drv" =~ ^[0-9]+\.[0-9] ]]; then
  assert_grep "status shows installed driver" "instalado:" env UI_LANG=es "$BIN" status
  assert_grep "status shows loaded driver" "driver cargado:" env UI_LANG=es "$BIN" status
  compact="$(env UI_LANG=es "$BIN" status)"
  if [[ "$compact" == *"NVML:"* || "$compact" == *"módulo en disco:"* ]]; then
    echo "FAIL: compact status should hide extra driver details" >&2
    fail=1
  fi
  if [[ "$compact" != *"autostart:"* ]]; then
    echo "FAIL: compact status should show autostart" >&2
    fail=1
  fi
  loaded="$("$BIN" status | awk '/^driver cargado:|^loaded driver:/{print $NF}')"
  installed="$("$BIN" status | awk '/^driver instalado:|^installed driver:/{print $NF}')"
  if [[ -n "$loaded" && -n "$installed" && "$loaded" != "$installed" ]]; then
    if [[ "$compact" != *"Hace falta reiniciar"* && "$compact" != *"Reboot required"* ]]; then
      echo "FAIL: compact status should warn that a reboot is pending" >&2
      fail=1
    fi
  fi
  assert_ok "sync dry-run with driver" "$BIN" sync --dry-run
  assert_ok "--dry-run flag" "$BIN" --dry-run
else
  assert_fail "sync dry-run without driver" "$BIN" sync --dry-run
fi

if [[ "$(id -u)" -ne 0 && "$drv" =~ ^[0-9]+\.[0-9] ]]; then
  set +e
  out="$("$BIN" --apply --yes 2>&1)"
  rc=$?
  set -e
  setver="$("$BIN" status | awk '/^nvidia-settings:/{print $NF}')"
  target="$("$BIN" status | awk '/^driver instalado:|^installed driver:/{print $NF}')"
  if [[ -n "$setver" && -n "$target" && "$setver" == "$target" ]]; then
    [[ "$rc" -eq 0 ]] || {
      echo "FAIL: --apply when settings match target should exit 0" >&2
      fail=1
    }
  else
    [[ "$rc" -ne 0 ]] || {
      echo "FAIL: --apply without root should fail" >&2
      echo "$out" >&2
      fail=1
    }
  fi
fi

if [[ "$fail" -ne 0 ]]; then
  echo "tests failed" >&2
  exit 1
fi
echo "tests OK"
