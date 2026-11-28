#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Copyright (C) 2026 Leonardo dos Santos Barcella
# Este arquivo faz parte do Moa Media Player. Veja o arquivo LICENSE na raiz do projeto.
# Abre o Moa direto da pasta do projeto, sem instalar nada no sistema (Linux Mint/Ubuntu/Debian).
#
#   bash executar.sh              usa a pasta de música do sistema (~/Música)
#   bash executar.sh --exemplo    cria 12 discos de exemplo em ~/MoaExemplo e abre com eles
#   bash executar.sh /caminho     usa a pasta de música que você indicar
#
# Se faltar algum pacote, o script mostra qual e pergunta se pode instalar (pede a sua senha).
set -u

raiz="$(cd "$(dirname "$0")" && pwd)"
cd "$raiz" || exit 1

PACOTES="python3-gi python3-gi-cairo gir1.2-gtk-3.0 gir1.2-gstreamer-1.0 gstreamer1.0-plugins-base gstreamer1.0-plugins-good python3-mutagen"

dependencias_ok() {
    python3 - <<'PY' 2>/dev/null
import sys
assert sys.version_info >= (3, 10)
import gi, mutagen
gi.require_version("Gtk", "3.0")
gi.require_version("Gst", "1.0")
from gi.repository import Gtk, Gst
gi.require_foreign("cairo")
Gst.init(None)
assert Gst.ElementFactory.find("playbin")
PY
}

if ! command -v python3 >/dev/null 2>&1; then
    echo "O Python 3 não está instalado. Instale com: sudo apt install python3"
    exit 1
fi

if ! dependencias_ok; then
    echo "Faltam pacotes para abrir o Moa. Para instalar:"
    echo "    sudo apt install $PACOTES"
    if command -v apt >/dev/null 2>&1; then
        read -r -p "Posso instalar agora? (vai pedir a sua senha) [S/n] " resposta
        case "${resposta:-S}" in
            [sS]*) sudo apt install -y $PACOTES || exit 1 ;;
            *) exit 1 ;;
        esac
        dependencias_ok || { echo "Ainda falta algo. Rode: bash tools/check_deps.sh"; exit 1; }
    else
        exit 1
    fi
fi

if [ "${1:-}" = "--exemplo" ]; then
    exemplo="$HOME/MoaExemplo"
    if [ ! -d "$exemplo" ]; then
        echo "Criando discos de exemplo em $exemplo (uns segundos)..."
        python3 tools/make_synthetic_collection.py "$exemplo" --discos 12 --faixas 6 >/dev/null || exit 1
    fi
    export MOA_PASTA_DE_MUSICA="$exemplo"
elif [ -n "${1:-}" ]; then
    if [ ! -d "$1" ]; then
        echo "Pasta não encontrada: $1"
        exit 1
    fi
    export MOA_PASTA_DE_MUSICA="$(cd "$1" && pwd)"
fi

# Sem rede: o atualizador de teste troca arquivos desta pasta, e quem só quer experimentar não precisa dele.
export MOA_SEM_REDE="${MOA_SEM_REDE:-1}"

exec python3 -m moa
