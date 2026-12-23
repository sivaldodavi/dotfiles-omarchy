# 04 — Barra sem clima/relógios mundiais e Brave como navegador padrão

## O que foi feito

1. Removidos da barra os widgets embutidos:
   - `omarchy.weather` (clima);
   - `omarchy.elsewhen` (relógios pelo mundo — cidades Fortaleza, London, Dubai, Tokyo e Los Angeles).
2. Mantido apenas `omarchy.system-update` em `bar.layout.centerEnd`.
3. **Brave** configurado como navegador padrão do Omarchy e dos handlers XDG.
4. **Google Chrome** removido dos padrões e limpos os resíduos de perfil/configuração do usuário.

> Esses widgets são **embutidos** do Omarchy Shell, não plugins de usuário instalados via git. Por isso não se usa `omarchy plugin remove`; basta removê-los da lista em `~/.config/omarchy/shell.json`, que o shell recarrega automaticamente ao salvar.

---

## Passo a passo

### 1. Remover clima e relógios mundiais da barra

Backup e edição de `~/.config/omarchy/shell.json`:

```bash
cp -a ~/.config/omarchy/shell.json ~/.config/omarchy/shell.json.bak-$(date +%Y%m%d%H%M%S)

jq '.bar.layout.centerEnd |= map(select(.id != "omarchy.weather" and .id != "omarchy.elsewhen"))' \
  ~/.config/omarchy/shell.json > /tmp/shell.json.new \
  && mv /tmp/shell.json.new ~/.config/omarchy/shell.json

jq '.bar.layout.centerEnd' ~/.config/omarchy/shell.json
```

Resultado esperado:

```json
[
  {
    "id": "omarchy.system-update"
  }
]
```

Uma cópia do `shell.json` resultante está em [`config/omarchy/shell.json`](../config/omarchy/shell.json).

### 2. Trocar o navegador padrão para Brave

```bash
omarchy default browser brave
omarchy default browser    # deve imprimir: brave
```

Handlers XDG (`~/.config/mimeapps.list`) ficam assim:

```ini
[Default Applications]
text/html=brave-browser.desktop
x-scheme-handler/http=brave-browser.desktop
x-scheme-handler/https=brave-browser.desktop
x-scheme-handler/about=brave-browser.desktop
x-scheme-handler/unknown=brave-browser.desktop
```

### 3. Remover o Google Chrome

Se o pacote estiver instalado, use o comando do Omarchy:

```bash
omarchy remove browser chrome
```

Neste equipamento o pacote `google-chrome` já não estava instalado (restavam só resíduos). Limpeza feita:

```bash
rm -rf ~/.config/google-chrome \
  ~/.config/google-chrome-beta \
  ~/.config/google-chrome-unstable \
  ~/.config/chrome-flags.conf
```

Resíduos do sistema (opcionais, exigem root):

```bash
sudo rm -rf /opt/google/chrome /etc/opt/chrome
```

---

## Verificação

```bash
omarchy default browser
# brave

cat ~/.config/omarchy/shell.json | jq '.bar.layout.centerEnd'
# [{"id":"omarchy.system-update"}]

grep -E 'brave|chrome' ~/.config/mimeapps.list
# deve mostrar apenas brave-browser.desktop
```
