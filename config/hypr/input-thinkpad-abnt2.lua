-- Exemplo de configuração para teclado Lenovo/IBM ThinkPad ABNT2 no Omarchy.
-- Mescle estas opções dentro do seu hl.config({ input = { ... } }) em ~/.config/hypr/input.lua.

hl.config({
  input = {
    kb_layout = "br",
    kb_variant = "thinkpad", -- ou "thinkpad_nodeadkeys"
    kb_model = "abnt2",
  },
})
