#!/usr/bin/env bash

# Helper pour tests Bats
# Fournit PROJECT_ROOT et mocks utiles

export PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

# Mock vagrant pour tests unitaires (évite d'appeler le vrai vagrant)
# Utilise un répertoire hors /tmp car bash ignore /tmp dans PATH pour command -v
export MOCK_BIN_DIR="${BATS_TMPDIR:-/tmp}/mock_bin"

mock_vagrant() {
  mkdir -p "$MOCK_BIN_DIR"
  cat <<'EOF' > "$MOCK_BIN_DIR/vagrant"
#!/usr/bin/env bash
case "$1" in
  validate)
    exit 0
    ;;
  status)
    echo "default,state,running"
    ;;
  up)
    exit 0
    ;;
  halt)
    exit 0
    ;;
  destroy)
    exit 0
    ;;
  provision)
    exit 0
    ;;
  ssh)
    exit 0
    ;;
  *)
    exit 1
    ;;
esac
EOF
  chmod +x "$MOCK_BIN_DIR/vagrant"
  export PATH="$MOCK_BIN_DIR:$PATH"
}