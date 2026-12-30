<p align="center"><img src="https://raw.githubusercontent.com/clvector/marca/main/clvector-logo.svg" alt="clvector" width="420"></p>

# clvector cloud

O clvector cloud é um banco de memória para IA, instalado em **uma máquina só**.
Funciona como um Postgres: você instala uma vez e cria quantos **hubs** (bancos independentes, cada um com suas chaves) quiser dentro dessa instalação.

Pode ser instalado em:
- localhost (desenvolvimento);
- uma hospedagem que permita rodar um servidor próprio (a hospedagem compartilhada comum não permite);
- um VPS;
- um servidor dedicado.

Não há limite de hubs: o que limita é o espaço para dados, definido pela licença, e a memória e o disco da máquina.

O contexto pode chegar antes da resposta: o programa ligado à IA manda a mensagem ao clvector e recebe os títulos relacionados.

## Para que serve

O conhecimento da empresa num banco só, na máquina dela, que várias IAs consultam e também alimentam, em tarefas automáticas e na ajuda aos colaboradores.

- **Várias IAs, uma base.** Cada IA usa a própria chave, com o papel que precisa: só perguntar, ler ou gravar.
- **As IAs gravam o que aprendem**, e as outras passam a encontrar. Versões antigas ficam guardadas; o que está fixado só muda com aprovação do dono.
- **Hubs separados e isolados.** Cada hub tem as próprias chaves, e a chave de um não abre o outro.
- **Contexto antes da resposta:** o programa que se liga à IA pode entregar os títulos relacionados antes de ela responder.
- **Privado por registro:** a chave `ask` não vê o que foi marcado como privado.

Como usar com segurança: fixe as regras importantes (preço, políticas, prazos) e deixe um hub separado para o que as IAs aprendem, com revisão de uma pessoa antes de passar ao hub oficial (a passagem é manual). Registro novo, que não altera nada fixado, entra sem revisão.

Limites de hoje:

- A ligação é pela API HTTP ou por MCP sobre HTTP, com uma chave do hub ou, se ligado, com login (manual, tema `mcp`).
- Na rede local ou numa rede privada (como o Tailscale), as IAs das outras máquinas ligam por MCP. No Windows e no macOS o servidor atende só na própria máquina e precisa de um encaminhamento (por exemplo, `tailscale serve`).
- Aplicativos na nuvem do fornecedor (como o claude.ai) precisam alcançar o servidor por um endereço HTTPS público (ver "Conectar com login").
- O isolamento entre hubs é de acesso, não de máquina: eles dividem processador, memória e espaço, e quem controla o servidor consegue ler os dados. Para separação total, use uma instalação para cada.
- Uma máquina só, sem cópia de leitura nem alta disponibilidade.
- Testados em máquinas limpas: Linux x86-64, Windows x86-64 e macOS Apple Silicon. Linux ARM64 e macOS Intel ainda não foram executados.
- O `clvmem` no Mac foi só compilado, não testado.
- Os programas não são assinados: o Windows e o macOS podem avisar na primeira execução.
- Segurança pós-quântica: troca de chaves híbrida e licença com assinatura dupla; o certificado TLS comum não é pós-quântico (manual, tema `seguranca`).

Software comercial de licença fechada (ver `LICENSE`). A instalação só funciona depois de ativada, e é a licença que diz quanto espaço há para dados.

## Carregar dados de um arquivo

O arquivo é NDJSON (um registro por linha).

- Pelo painel: no cartão do hub, **Restaurar um arquivo**.
- Pela linha de comando, com o `clvmem` do pacote: crie o hub no painel, guarde a chave de escrita e importe.

```
clvmem save-key -name <hub>
clvmem import arquivo.ndjson -name <hub> -url <endereço> -check
clvmem import arquivo.ndjson -name <hub> -url <endereço> -yes
```

`-check` só confere o arquivo. A chave é digitada sem aparecer, nunca vai na linha de comando. Quem opera a máquina e tem a chave do banco pode criar o hub e carregar de uma vez com `clvmem create-hub` (manual, tema `criar-grafo`).

## Conectar com login (OAuth)

Desligado por padrão. Com `CLV_MCP_PUBLIC_URL=https://<servidor>` (atrás de um proxy que faz o TLS), o conector é adicionado só com o endereço `https://<servidor>/mcp`: abre a tela do banco (usuário, frase-senha e código do autenticador do painel), e ali se escolhem o hub e a permissão.

Antes de ligar, saiba que essa tela de login fica exposta à internet, mesmo com o painel só local, e que atrás de um proxy é preciso definir `CLV_TRUSTED_PROXIES`. Detalhes no manual, tema `mcp`.

## Instalação

Baixe o pacote do seu sistema em **Releases**, confira o `SHA256SUMS` e descompacte numa pasta.

| Sistema | Comando, dentro da pasta |
|---|---|
| Linux (systemd) | `sudo sh install.sh` |
| macOS | `sudo sh install-mac.sh` |
| Windows (PowerShell como administrador) | `.\instalar-cloud-windows.ps1 -Origem . -Aplicar` |

No Windows, este instalador ainda não copia o `clvmem.exe`: use o que está na pasta descompactada.

Na primeira execução o instalador mostra a chave da instalação e pede a licença ou o código de ativação.

No Linux, coloque o certificado em `/etc/clvector/tls/` (`cert.pem` e `key.pem`) e reinicie o serviço. No macOS e no Windows o servidor atende só na própria máquina.
