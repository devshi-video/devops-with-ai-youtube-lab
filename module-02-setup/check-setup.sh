#!/usr/bin/env bash
# Checks your course setup. It only reads information and changes nothing.

passed=0
total=0

check() {
  local name="$1" hint="$2"
  shift 2
  total=$((total + 1))
  if "$@" >/dev/null 2>&1; then
    echo "PASS  $name"
    passed=$((passed + 1))
  else
    echo "FAIL  $name"
    echo "      -> $hint"
  fi
}

git_identity() { [ -n "$(git config user.name)" ] && [ -n "$(git config user.email)" ]; }
python_version() { python3 -c 'import sys; sys.exit(sys.version_info < (3, 10))'; }
has_model() { [ "$(ollama list | wc -l)" -gt 1 ]; }

check "Git is installed" "See your path in the guide, sections 2.3 to 2.6 (Codespaces: already installed)." git --version
check "Git knows your name and email" "Run the git config commands in section 2.7." git_identity
check "Python 3.10 or newer" "Install a newer Python 3." python_version
check "Docker is installed" "See your path in the guide, sections 2.3 to 2.6 (Codespaces: already installed)." docker --version
check "Docker is running" "Open Docker Desktop. On Linux: sudo systemctl start docker" docker info
check "Docker Compose is installed" "Install or update Docker again from the official page." docker compose version
check "Ollama is installed" "See section 2.9." command -v ollama
check "An AI model is downloaded" "Run: ollama pull llama3.2:1b (if it cannot connect, run: ollama serve)" has_model

echo
if [ "$passed" -eq "$total" ]; then
  echo "Result: $passed of $total passed. You are ready for Module 3."
else
  echo "Result: $passed of $total passed. Fix the FAIL lines and run this again."
  exit 1
fi
