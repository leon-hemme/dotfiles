-- laptop-*

-- Monitors
hl.monitor({
    output = "",
    mode = "preferred",
    position = "auto",
    scale = 1,
})

-- Touchpad
hl.device({
    name = "synps/2-synaptics-touchpad",
    sensitivity = -1.0,
})

return {}
