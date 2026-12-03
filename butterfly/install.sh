pkg_install() {
  py_bin=""
  for candidate in python3 python; do
    if command -v "$candidate" >/dev/null 2>&1 &&
      "$candidate" -c 'import sys; sys.exit(sys.version_info < (3, 11))' >/dev/null 2>&1; then
      py_bin="$candidate"
      break
    fi
  done
  if [ -z "$py_bin" ]; then
    printf 'Error: Python 3.11+ with venv and pip is required.\n' >&2
    return 1
  fi

  webi_extract || return 1
  src_root="$WEBI_EXTRACT_DIR"
  if [ ! -f "$src_root/pyproject.toml" ]; then
    src_root=""
    for candidate in "$WEBI_EXTRACT_DIR"/*; do
      if [ -d "$candidate" ] && [ -f "$candidate/pyproject.toml" ]; then
        if [ -n "$src_root" ]; then
          printf 'Error: ambiguous Butterfly source archive.\n' >&2
          return 1
        fi
        src_root="$candidate"
      fi
    done
  fi
  if [ -z "$src_root" ] || [ ! -f "$src_root/butterfly/cli.py" ]; then
    printf 'Error: Butterfly source archive is missing package files.\n' >&2
    return 1
  fi

  mkdir -p "$WEBI_OPT_DIR" "$WEBI_BIN_DIR" || return 1
  "$py_bin" -m venv "$WEBI_OPT_DIR/.venv" || return 1
  "$WEBI_OPT_DIR/.venv/bin/python" -m pip install --no-cache-dir --no-deps --upgrade "$src_root" || return 1
  "$WEBI_OPT_DIR/.venv/bin/butterfly" --version || return 1
  ln -sf "$WEBI_OPT_DIR/.venv/bin/butterfly" "$WEBI_BIN_DIR/butterfly" || return 1
}

pkg_post_install() {
  webi_path_add || return 1
  printf 'Installed %s %s to %s/butterfly\n' "$WEBI_PKG" "$WEBI_TAG" "$WEBI_BIN_DIR"
  printf 'Run "butterfly --version" in a new terminal to verify.\n'
}
