-- Holyrics é um app X11/Java; manter janelas flutuantes para o tiler
-- do Hyprland não gerenciá-las (foi feito para WMs não-tiling).
o.window("Holyrics", { float = true, no_blur = true, opaque = true })

-- Camadas de vídeo de fundo do Holyrics: só vão para o projetor (HDMI-A-1),
-- sem fullscreen para não competir com a janela pública.
o.window({ class = "Holyrics", title = "^Presentation - Video BG Layer.*$" }, {
  float = true,
  monitor = "HDMI-A-1",
  no_anim = true,
  no_focus = true,
  no_blur = true,
  opaque = true,
  no_dim = true,
  no_shadow = true,
  ["hyprbars:no_bar"] = true,
})

-- Só a janela pública e o papel de parede público vão para o projetor em
-- fullscreen, sem roubar foco, sem blur/dim/sombra e mantendo a tela acesa.
o.window({ class = "Holyrics", title = "^(Presentation - Public|Wallpaper - Public)$" }, {
  float = true,
  fullscreen = true,
  monitor = "HDMI-A-1",
  no_anim = true,
  no_focus = true,
  no_blur = true,
  opaque = true,
  no_dim = true,
  no_shadow = true,
  idle_inhibit = "always",
  ["hyprbars:no_bar"] = true,
})
