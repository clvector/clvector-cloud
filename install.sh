#!/bin/sh
# clvector cloud - instalação direta no Linux e no macOS:
#   sudo sh -c "$(curl -fsSL <endereço>/install.sh)"
# (assim o teclado continua ligado e o instalador consegue perguntar a licença)
set -eu
BASE="${CLV_BASE:-https://github.com/clvector/clvector-cloud/releases/latest/download}"

[ "$(id -u)" -eq 0 ] || { echo "rode com sudo" >&2; exit 1; }
case "$(uname -s)" in
  Linux) SO=linux; INSTALADOR=install.sh ;;
  Darwin) SO=darwin; INSTALADOR=install-mac.sh ;;
  *) echo "sistema não suportado: $(uname -s)" >&2; exit 1 ;;
esac
case "$(uname -m)" in
  x86_64|amd64) CPU=amd64 ;;
  aarch64|arm64) CPU=arm64 ;;
  *) echo "processador não suportado: $(uname -m)" >&2; exit 1 ;;
esac

PASTA="$(mktemp -d "${TMPDIR:-/tmp}/clvector.XXXXXX")"
cd "$PASTA"
echo "Baixando o clvector..."
curl -fsSL "$BASE/SHA256SUMS" -o SHA256SUMS
LINHA="$(grep -E "clvector-cloud-[0-9.]+-$SO-$CPU\.tar\.gz" SHA256SUMS | head -n 1 || true)"
[ -n "$LINHA" ] || { echo "não achei o pacote $SO-$CPU na lista de versões" >&2; exit 1; }
ARQUIVO="${LINHA##*[ *]}"
curl -fsSL "$BASE/$ARQUIVO" -o "$ARQUIVO"
if command -v sha256sum >/dev/null 2>&1; then SOMA="$(sha256sum "$ARQUIVO")"; else SOMA="$(shasum -a 256 "$ARQUIVO")"; fi
[ "${SOMA%% *}" = "${LINHA%% *}" ] || { echo "o arquivo baixado não confere com o SHA256SUMS; nada foi instalado" >&2; rm -f "$ARQUIVO"; exit 1; }
echo "Conferido: $ARQUIVO"
tar -xzf "$ARQUIVO"
DIR="$PASTA/${ARQUIVO%.tar.gz}"
sh "$DIR/$INSTALADOR" "$DIR"

if [ -t 0 ] && command -v clvector-cloud >/dev/null 2>&1; then
  echo
  echo "Agora crie o usuário e a frase-senha do painel:"
  clvector-cloud cloud-access-set
fi
