<p align="center"><img src="https://raw.githubusercontent.com/clvector/marca/main/clvector-logo.svg" alt="clvector" width="420"></p>

# clvector cloud

O conhecimento da empresa num banco só, na máquina dela, que várias IAs consultam e também alimentam.

- Várias IAs, uma base: cada uma usa a própria chave, com o papel que precisa (só perguntar, ler ou gravar).
- Hubs separados, cada um com as próprias chaves.
- Ligação por API HTTP ou por MCP sobre HTTP.
- Privado por registro: a chave `ask` não vê o que foi marcado como privado.

Software comercial de licença fechada (ver `LICENSE`). A instalação só conclui com uma licença válida.

## Instalação

Baixe o pacote do seu sistema em **Releases**, confira o `SHA256SUMS` e descompacte numa pasta.

| Sistema | Comando, dentro da pasta |
|---|---|
| Linux (systemd) | `sudo sh install.sh` |
| macOS | `sudo sh install-mac.sh` |
| Windows (PowerShell como administrador) | `.\instalar-cloud-windows.ps1 -Origem . -Aplicar` |

Na primeira execução o instalador mostra a chave da instalação e pede a licença ou o código de ativação.

No Linux, coloque o certificado em `/etc/clvector/tls/` (`cert.pem` e `key.pem`) e reinicie o serviço. No macOS e no Windows o servidor atende só na própria máquina.

## Limites

- Uma máquina só, sem cópia de leitura nem alta disponibilidade.
- Aplicativos na nuvem que exigem login OAuth ainda não conectam.
- Testados em máquinas limpas: Linux x86-64, Windows x86-64 e macOS Apple Silicon. Linux ARM64 e macOS Intel ainda não foram executados.
- Os programas não são assinados: o Windows e o macOS podem avisar na primeira execução.
