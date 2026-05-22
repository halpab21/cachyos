local colors = require("colors")

hl.config({
    general = {
        gaps_in = 2,
        gaps_out = 5,

        border_size = 3,

        col = {
            active_border = colors.border_active,
            inactive_border = colors.border_inactive,
        },
    },
    decoration = {
        rounding = 5,
        rounding_power = 10,

        active_opacity = 0.90,
        inactive_opacity = 0.85,
    },
    animations = {
        enabled = true,
    },
})
