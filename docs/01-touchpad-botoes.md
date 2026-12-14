# 01 — Arrumando os botões do Touchpad / Mousepad no Omarchy

## O problema

Por padrão, o Omarchy habilita o modo **clickfinger** para touchpads em `/usr/share/omarchy/default/hypr/input.lua`:

```lua
touchpad = {
  natural_scroll = false,
  clickfinger_behavior = true,
  scroll_factor = 0.4,
}
```

Com `clickfinger_behavior = true`, o driver `libinput` ignora as áreas físicas de botão (canto inferior esquerdo / canto inferior direito) em touchpads do tipo *clickpad*:

- Clicar em **qualquer lugar** com **1 dedo** envia **botão esquerdo (principal)** — inclusive no canto inferior direito.
- Para enviar **botão direito**, é necessário clicar com **2 dedos** simultaneamente.

Isso faz parecer que o botão direito do mousepad não funciona quando você pressiona o canto inferior direito esperando o comportamento tradicional de notebook.

---

## A solução

Desabilitar `clickfinger_behavior` no arquivo de override do usuário (`~/.config/hypr/input.lua`) para restaurar o comportamento por **áreas físicas de botão**:

- **Canto inferior esquerdo / área principal (1 dedo):** botão principal (esquerdo).
- **Canto inferior direito:** botão direito.
- **Toque (tap-to-click):**
  - 1 dedo = botão esquerdo
  - 2 dedos = botão direito
  - 3 dedos = botão do meio

> **Importante:** Nunca edite `/usr/share/omarchy/default/hypr/input.lua`, pois atualizações do Omarchy sobrescrevem essa pasta. Sempre use `~/.config/hypr/input.lua`.

---

## Passo a passo

### 1. Identificar o dispositivo (opcional)

Para confirmar que o touchpad foi detectado pelo Hyprland:

```bash
hyprctl devices
```

Procure na seção `mice:` por um dispositivo com `-touchpad` no nome (por exemplo, `msft0001:01-04f3:31be-touchpad`).

### 2. Editar `~/.config/hypr/input.lua`

Adicione (ou ajuste) o bloco `hl.config` em `~/.config/hypr/input.lua` (há também uma cópia pronta em [`config/hypr/input.lua`](../config/hypr/input.lua)):

```lua
hl.config({
  input = {
    touchpad = {
      -- Usa áreas físicas (canto inferior esquerdo = principal, canto inferior direito = direito)
      -- em vez do modo clickfinger (2 dedos para clicar com o direito).
      clickfinger_behavior = false,

      -- Mantém tap-to-click e arrastar com toque habilitados (1 = esquerdo, 2 = direito, 3 = meio).
      tap_to_click = true,
      tap_and_drag = true,

      -- Desativa o touchpad brevemente enquanto digita para evitar cliques acidentais.
      disable_while_typing = true,
    },
  },
})
```

### 3. Recarregar e validar o Hyprland

Execute os comandos abaixo no terminal:

```bash
hyprctl reload
hyprctl configerrors
```

- `hyprctl reload` deve retornar `ok`.
- `hyprctl configerrors` deve retornar **vazio** (nenhum erro de sintaxe ou configuração).

### 4. Conferir os valores aplicados

```bash
hyprctl getoption input:touchpad:clickfinger_behavior
hyprctl getoption input:touchpad:tap-to-click
hyprctl getoption input:touchpad:tap-and-drag
hyprctl getoption input:touchpad:disable_while_typing
```

Resultado esperado para `clickfinger_behavior`:

```text
bool: false
set: true
```

---

## Ajustes opcionais úteis (no mesmo bloco `touchpad`)

- **Scroll natural (estilo macOS/celular):** `natural_scroll = true`
- **Velocidade do scroll:** `scroll_factor = 0.4` (diminua ou aumente conforme preferência)
- **Sensibilidade do cursor** (vai direto dentro de `input = { ... }`, fora de `touchpad`): `sensitivity = 0.2`
- **Desativar tap-and-drag** (toque seguido de movimento não arrasta janelas/texto): `tap_and_drag = false`
