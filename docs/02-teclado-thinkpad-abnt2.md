# 02 — Teclado ThinkPad ABNT2 no Omarchy (Hyprland) — Lenovo IdeaPad 3i

> **Confirmado no Lenovo IdeaPad 3i (15IGL05, produto 82BU):** mesmo sendo um **IdeaPad**, o teclado ABNT2 deste modelo é o **layout ThinkPad** — a tecla `/ ? °` fica no lugar do **Ctrl direito (`<RCTL>`)**. Portanto, use `kb_variant = "thinkpad"` (e não a variante padrão do `br`). Validado com `hyprctl devices`: `rules: r "", m "abnt2", l "br", v "thinkpad"` → `Portuguese (Brazil, IBM/Lenovo ThinkPad)`.

## O problema

Nos notebooks **IBM / Lenovo ThinkPad** (e no **Lenovo IdeaPad 3i**) com layout **ABNT2**, a tecla de **`/` (barra) e `?` (interrogação)** fica fisicamente no lugar do **Ctrl direito (`<RCTL>`)**, ao lado do AltGr e das setas — e não ao lado do Shift direito.

Por padrão, o Omarchy lê `XKBLAYOUT` e `XKBVARIANT` de `/etc/vconsole.conf` (ou `~/.config/omarchy/keyboard-layouts`), mas:
- deixa `kb_model = ""`;
- usa apenas `br` sem a variante `thinkpad`.

Resultado: ao apertar a tecla `/ ? °` do ThinkPad ABNT2, o sistema interpreta como **Ctrl direito** em vez de digitar `/` ou `?`.

---

## A solução

No XKB, o layout `br` possui a variante específica **`thinkpad`** (`Portuguese (Brazil, IBM/Lenovo ThinkPad)`), definida em `/usr/share/X11/xkb/symbols/br`, que inclui `br(abnt2)` e remapeia `<RCTL>` para `/`, `?`, `°`, `¿`.

Basta configurar `kb_layout = "br"`, `kb_variant = "thinkpad"` e `kb_model = "abnt2"` em `~/.config/hypr/input.lua` (que sobrescreve os padrões do Omarchy).

> **Nota:** Se você também usa o ajuste do touchpad ([`01-touchpad-botoes.md`](01-touchpad-botoes.md)), coloque `kb_layout`, `kb_variant` e `kb_model` dentro do **mesmo** bloco `hl.config({ input = { ... } })` em `~/.config/hypr/input.lua`.

---

## Passo a passo

### 1. Editar `~/.config/hypr/input.lua`

Adicione as opções de teclado dentro de `hl.config({ input = { ... } })` (veja também [`config/hypr/input-thinkpad-abnt2.lua`](../config/hypr/input-thinkpad-abnt2.lua)):

```lua
hl.config({
  input = {
    kb_layout = "br",
    kb_variant = "thinkpad",
    kb_model = "abnt2",
  },
})
```

> Se preferir **sem teclas mortas** (acentos não esperam a próxima letra), use `kb_variant = "thinkpad_nodeadkeys"`.

### 2. Recarregar e validar o Hyprland

```bash
hyprctl reload
hyprctl configerrors
```

- `hyprctl reload` deve retornar `ok`.
- `hyprctl configerrors` deve retornar **vazio**.

### 3. Conferir se o layout e a variante foram aplicados

```bash
hyprctl devices
```

Na seção `Keyboards:`, verifique o teclado interno (ex.: `at-translated-set-2-keyboard`):

```text
rules: r "", m "abnt2", l "br", v "thinkpad", o "omarchy:shift_caps_compose"
active keymap: Portuguese (Brazil, IBM/Lenovo ThinkPad)
```

---

## Dica: combinando com o ajuste do touchpad

Se for usar os dois ajustes juntos no mesmo notebook, seu `~/.config/hypr/input.lua` fica assim:

```lua
hl.config({
  input = {
    kb_layout = "br",
    kb_variant = "thinkpad",
    kb_model = "abnt2",

    touchpad = {
      clickfinger_behavior = false,
      tap_to_click = true,
      tap_and_drag = true,
      disable_while_typing = true,
    },
  },
})
```
