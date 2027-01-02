-- desktop-*

-- Monitors
hl.monitor({
    output = "DP-3",
    mode = "2560x1440@144",
    position = "0x0",
    scale = 1,
    vrr = 2,
})

hl.monitor({
    output = "DP-2",
    mode = "1920x1080@60",
    position = "2560x200",
    scale = 1,
})

-- NVIDIA
hl.env("LIBVA_DRIVER_NAME", "nvidia")
hl.env("__GLX_VENDOR_LIBRARY_NAME", "nvidia")
hl.env("GBM_BACKEND", "nvidia-drm")
-- Disable Mozilla's media sandbox so NVIDIA hardware video decoding works
hl.env("MOZ_DISABLE_RDD_SANDBOX", "1")

local mainMonitor = "DP-3"
local rightMonitor = "DP-2"

return {
    primary_monitor = mainMonitor,
    workspace_monitor = function(i)
        return i % 2 == 1 and mainMonitor or rightMonitor
    end,
}
