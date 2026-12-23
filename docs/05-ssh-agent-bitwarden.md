# 05 — SSH via agente do Bitwarden (corrige `Permission denied (publickey)`)

## Sintoma

Ao tentar acessar o VPS pelo terminal:

```console
$ ssh root@192.241.188.35
root@192.241.188.35: Permission denied (publickey).
```

O acesso funciona quando o `SSH_AUTH_SOCK` aponta para o agente do Bitwarden (`~/.bitwarden-ssh-agent.sock`), mas não no terminal normal.

## Diagnóstico

```bash
echo "${SSH_AUTH_SOCK:-vazio}"
ssh-add -l 2>&1

# O agente do Bitwarden tem a chave do VPS?
SSH_AUTH_SOCK="$HOME/.bitwarden-ssh-agent.sock" ssh-add -l
# Esperado: ... VPS (ED25519)

# Estado dos agentes/sockets
systemctl --user status gcr-ssh-agent.socket
systemctl --user show-environment | grep SSH
```

Se o terminal não tiver `SSH_AUTH_SOCK` (ou tiver o do `gcr/ssh`, sem identidades) enquanto o socket do Bitwarden lista a chave `VPS`, o problema é só o apontamento do agente.

### Causa neste equipamento

- O `omarchy setup security ssh-agent` (ou configuração inicial) deixou o `gcr-ssh-agent` habilitado e criou `~/.config/environment.d/90-gcr-ssh-agent.conf` apontando para `$XDG_RUNTIME_DIR/gcr/ssh`.
- As chaves SSH estão no cofre do Bitwarden; o `gcr-ssh-agent` não tem identidades.
- O `SSH_AUTH_SOCK` do `environment.d` não chegou à sessão do Hyprland/terminal, então o `ssh` caiu nas chaves padrão de `~/.ssh/` (inexistentes) e retornou `Permission denied (publickey)`.

## Correção

### 1. Desabilitar o `gcr-ssh-agent`

```bash
omarchy remove service ssh agent
```

Isso remove `~/.config/environment.d/90-gcr-ssh-agent.conf`, desabilita o socket/serviço e limpa o `SSH_AUTH_SOCK` do gerenciador systemd do usuário.

### 2. Apontar o agente no ambiente do desktop (UWSM)

Crie `~/.config/uwsm/env.d/20-bitwarden-ssh-agent`:

```bash
export SSH_AUTH_SOCK="$HOME/.bitwarden-ssh-agent.sock"
```

Cópia em [`config/uwsm/env.d/20-bitwarden-ssh-agent`](../config/uwsm/env.d/20-bitwarden-ssh-agent). Vale para o desktop/sessão após o próximo login.

### 3. Apontar o agente nos terminais (bash)

Adicione ao final de `~/.bashrc`:

```bash
# Use o agente SSH do Bitwarden Desktop (as chaves ficam no cofre do Bitwarden)
export SSH_AUTH_SOCK="$HOME/.bitwarden-ssh-agent.sock"
```

Snippet em [`config/bash/bashrc-bitwarden-ssh-agent.snippet`](../config/bash/bashrc-bitwarden-ssh-agent.snippet).

No terminal que já está aberto, aplique sem reiniciar:

```bash
source ~/.bashrc
```

### Pré-requisitos

- Bitwarden Desktop em execução (autostart em `~/.config/autostart/bitwarden.desktop`).
- Agente SSH habilitado no Bitwarden: **Settings → SSH agent** (`global_desktopSettings_sshAgentEnabled` em `~/.config/Bitwarden/data.json` deve estar `true`).
- Chave `VPS (ED25519)` cadastrada no cofre do Bitwarden.

## Verificação

```bash
# Em um terminal novo (ou após source ~/.bashrc)
echo "$SSH_AUTH_SOCK"
# /home/sivaldo/.bitwarden-ssh-agent.sock

ssh-add -l
# deve listar as chaves do Bitwarden (Github, Codeberg, VPS...)

ssh root@192.241.188.35 'echo SSH_OK; hostname'
# SSH_OK
# ubuntu-s-1vcpu-1gb-nyc2
```

> Observação: se o Bitwarden não estiver aberto, o socket não existe e o `ssh` falha com `Could not open a connection to your authentication agent`. Abra o Bitwarden (e desbloqueie o cofre) antes de usar SSH.
