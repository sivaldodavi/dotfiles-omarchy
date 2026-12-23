-- Teclado ABNT2 no Omarchy. Confirmado no Lenovo IdeaPad 3i (15IGL05 / 82BU):
-- mesmo sendo IdeaPad, o teclado ABNT2 é o layout ThinkPad (tecla / ? no lugar do Ctrl direito),
-- por isso usa kb_variant = "thinkpad".
-- Mescle estas opções dentro do seu hl.config({ input = { ... } }) em ~/.config/hypr/input.lua.

hl.config({
  input = {
    kb_layout = "br",
    kb_variant = "thinkpad", -- ou "thinkpad_nodeadkeys"
    kb_model = "abnt2",
  },
})
