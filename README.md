# dotfiles-omarchy

Repositório pessoal com configurações e guias práticos para personalizar o **Omarchy** (Arch Linux + Hyprland).

Cada ajuste fica organizado com sua documentação em [`docs/`](docs/) e os arquivos de configuração correspondentes em [`config/`](config/), para facilitar a consulta e replicação em futuras instalações.

## Guias e Configurações

| # | Tema | Documentação | Config |
|---|------|--------------|--------|
| 01 | Touchpad / Mousepad (botão direito e botão principal por áreas físicas) | [01-touchpad-botoes.md](docs/01-touchpad-botoes.md) | [config/hypr/input.lua](config/hypr/input.lua) |
| 02 | Teclado ThinkPad ABNT2 no **Lenovo IdeaPad 3i** (tecla `/` e `?` no lugar do Ctrl direito) | [02-teclado-thinkpad-abnt2.md](docs/02-teclado-thinkpad-abnt2.md) | [config/hypr/input-thinkpad-abnt2.lua](config/hypr/input-thinkpad-abnt2.lua) |
| 03 | Holyrics no Omarchy (projeção em projetor/monitor secundário) | [holyrics/README.md](holyrics/README.md) | [holyrics/install.sh](holyrics/install.sh), [holyrics/examples/](holyrics/examples/) |
| 04 | Barra sem clima/relógios mundiais e Brave como navegador padrão | [04-barra-e-navegador.md](docs/04-barra-e-navegador.md) | [config/omarchy/shell.json](config/omarchy/shell.json) |
| 05 | SSH via agente do Bitwarden (corrige `Permission denied (publickey)`) | [05-ssh-agent-bitwarden.md](docs/05-ssh-agent-bitwarden.md) | [config/uwsm/env.d/20-bitwarden-ssh-agent](config/uwsm/env.d/20-bitwarden-ssh-agent), [config/bash/bashrc-bitwarden-ssh-agent.snippet](config/bash/bashrc-bitwarden-ssh-agent.snippet) |

## Holyrics no Omarchy

O conteúdo do antigo repositório **Holyrics-in-omarchy** foi incorporado aqui, na pasta [`holyrics/`](holyrics/):

- Guia completo de instalação/configuração: [`holyrics/README.md`](holyrics/README.md)
- Instalador: [`holyrics/install.sh`](holyrics/install.sh) (regras de janela do Hyprland, saída primária do XWayland, GTK2, fonte Bebas Neue)
- Exemplos: [`holyrics/examples/`](holyrics/examples/) (`holyrics.lua`, `holyrics.desktop`, `autostart.snippet.lua`)
- Skill: [`holyrics/skills/holyrics-omarchy/SKILL.md`](holyrics/skills/holyrics-omarchy/SKILL.md)

## Regras Gerais no Omarchy

- **Nunca edite** arquivos em `/usr/share/omarchy/` (eles são sobrescritos nas atualizações do sistema).
- Coloque sempre suas customizações em `~/.config/` (no caso do Hyprland, em `~/.config/hypr/`).
- Após editar arquivos `.lua` do Hyprland, valide com:
  ```bash
  hyprctl reload
  hyprctl configerrors
  ```
