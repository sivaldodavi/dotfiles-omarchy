-- Projetor BenQ (800x600): escala 1. Sem isso o Hyprland usa escala 2 e a
-- projeção fica com metade da resolução lógica (400x300).
hl.monitor({ output = "HDMI-A-1", mode = "preferred", position = "auto", scale = 1 })
