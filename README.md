# dotfiles-omarchy

Repositório pessoal com configurações e guias práticos para personalizar o **Omarchy** (Arch Linux + Hyprland).

Cada ajuste fica organizado com sua documentação em [`docs/`](docs/) e os arquivos de configuração correspondentes em [`config/`](config/), para facilitar a consulta e replicação em futuras instalações.

## Guias e Configurações

| # | Tema | Documentação | Config |
|---|------|--------------|--------|
| 01 | Touchpad / Mousepad (botão direito e botão principal por áreas físicas) | [01-touchpad-botoes.md](docs/01-touchpad-botoes.md) | [config/hypr/input.lua](config/hypr/input.lua) |
| 02 | Teclado ThinkPad ABNT2 (tecla `/` e `?` no lugar do Ctrl direito) | [02-teclado-thinkpad-abnt2.md](docs/02-teclado-thinkpad-abnt2.md) | [config/hypr/input-thinkpad-abnt2.lua](config/hypr/input-thinkpad-abnt2.lua) |

## Repositórios relacionados

- [Holyrics-in-omarchy](https://github.com/sivaldodavi/Holyrics-in-omarchy) — guia separado para instalação e configuração do Holyrics no Omarchy/Hyprland (não duplicado aqui; consulte e aplique diretamente por lá quando estiver configurando o sistema).

## Regras Gerais no Omarchy

- **Nunca edite** arquivos em `/usr/share/omarchy/` (eles são sobrescritos nas atualizações do sistema).
- Coloque sempre suas customizações em `~/.config/` (no caso do Hyprland, em `~/.config/hypr/`).
- Após editar arquivos `.lua` do Hyprland, valide com:
  ```bash
  hyprctl reload
  hyprctl configerrors
  ```
