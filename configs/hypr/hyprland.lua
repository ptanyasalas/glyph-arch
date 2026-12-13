-- glyph-arch · Hyprland (Lua) · Nothing OS 5.0 / Lucent
-- Reference: https://wiki.hypr.land/configuring/

-- Please note not all available settings / options are set here.
-- For a full list, see the wiki

-- You can (and should!!) split this configuration into multiple files
-- Create your files separately and then require them like this:
-- require("myColors")


------------------
---- MONITORS ----
------------------

-- See https://wiki.hypr.land/configuring/core/monitors/
--
-- The Lucent layout is tuned for a 1920x1080 panel at 1x, which is also
-- what VirtualBox's VMSVGA/VBoxSVGA output reports.  Keeping scale at 1
-- avoids the fractional-scale shimmer on the 18 px rounding and keeps the
-- 38 px dock pixel-crisp.
--
-- HiDPI examples:
--   hl.monitor({ output = "eDP-1", mode = "2880x1800@120", position = "0x0", scale = 2 })
--   hl.monitor({ output = "DP-1",  mode = "3840x2160@60",  position = "0x0", scale = 1.5 })
hl.monitor({
    output   = "",
    mode     = "preferred",
    position = "auto",
    scale    = 1,
})


---------------------
---- MY PROGRAMS ----
---------------------

-- Set programs that you use
local terminal    = "foot"
local fileManager = "thunar"
local launcher    = "rofi -show drun -theme \"$HOME/.config/rofi/lucent.rasi\""
local controlCtr  = "eww open --toggle control-center"


-------------------
---- AUTOSTART ----
-------------------

-- See https://wiki.hypr.land/configuring/core/autostart/

-- Plugins first: `hyprpm reload` makes hyprbars available and triggers a
-- config re-evaluation, at which point the plugin block at the bottom of
-- this file registers the Lucent titlebar buttons.
hl.on("hyprland.start", function ()
    hl.exec.cmd("hyprpm reload -n")

    -- Wallpaper: the generated fluted-glass PNG when the deploy script has
    -- linked it, otherwise a flat Lucent canvas so the session still starts.
    hl.exec.cmd("sh -c 'wp=\"$HOME/.config/glyph-arch/wallpapers/lucent-fluted-dark.png\"; if [ -f \"$wp\" ]; then exec swaybg -i \"$wp\" -m fill; else exec swaybg -c \"#0a0a0a\"; fi'")

    hl.exec.cmd("waybar")
    hl.exec.cmd("mako")
    hl.exec.cmd("nm-applet --indicator")
    hl.exec.cmd("blueman-applet")
    hl.exec.cmd("sh -c 'systemctl --user start hyprpolkitagent 2>/dev/null || true'")

    -- Eww owns the desktop widgets.  Starting the daemon explicitly and
    -- waiting briefly keeps the first `open-many` from racing startup.
    hl.exec.cmd("eww daemon")
    hl.exec.cmd("sh -c 'sleep 0.5; eww open-many hero battery ram media calendar'")
end)


-------------------------------
---- ENVIRONMENT VARIABLES ----
-------------------------------

-- See https://wiki.hypr.land/configuring/core/environment-variables/

-- Cursors
hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")
hl.env("XCURSOR_THEME", "Adwaita")

-- Toolkit backends and a matching dark GTK surface for Thunar / dialogs.
hl.env("GTK_THEME", "Adwaita:dark")
hl.env("GDK_BACKEND", "wayland,x11")
hl.env("QT_QPA_PLATFORM", "wayland;xcb")
hl.env("QT_WAYLAND_DISABLE_WINDOWDECORATION", "1")
hl.env("SDL_VIDEODRIVER", "wayland")
hl.env("CLUTTER_BACKEND", "wayland")
hl.env("MOZ_ENABLE_WAYLAND", "1")
hl.env("ELECTRON_OZONE_PLATFORM_HINT", "auto")


-----------------------
----- PERMISSIONS -----
-----------------------

-- See https://wiki.hypr.land/configuring/core/advanced-configuration/permissions/
-- Please note permission changes here require a Hyprland restart and are not applied on-the-fly
-- for security reasons

-- hl.config({
--   ecosystem = {
--     enforce_permissions = true,
--   },
-- })

-- hl.permission("/usr/(bin|local/bin)/grim", "screencopy", "allow")
-- hl.permission("/usr/(lib|libexec|lib64)/xdg-desktop-portal-hyprland", "screencopy", "allow")
-- hl.permission("/usr/(bin|local/bin)/hyprpm", "plugin", "allow")


-----------------------
---- LOOK AND FEEL ----
-----------------------

-- Refer to https://wiki.hypr.land/configuring/core/config-options/
hl.config({
    general = {
        gaps_in  = 6,
        gaps_out = 12,

        border_size = 1,

        -- Nothing OS 5.0 hairlines: white at 12% when active,
        -- almost invisible at 6% when inactive.
        col = {
            active_border   = { colors = { "rgba(255,255,255,0.12)" }, angle = 45 },
            inactive_border = "rgba(255,255,255,0.06)",
        },

        -- Set to true to enable resizing windows by clicking and dragging on borders and gaps
        resize_on_border = false,

        -- Please see https://wiki.hypr.land/configuring/extra/tearing/ before you turn this on
        allow_tearing = false,

        layout = "dwindle",
    },

    decoration = {
        rounding       = 18,
        rounding_power = 3, -- between circle (2) and squircle (4): softer Nothing corners

        -- Change transparency of focused and unfocused windows
        active_opacity   = 1.0,
        inactive_opacity = 1.0,

        -- Barely-there elevation; Lucent relies on material, not shadow.
        shadow = {
            enabled      = true,
            range        = 10,
            render_power = 2,
            color        = 0x55000000,
        },

        -- Crisp Lucent frost: small radius, two passes, mild grain.
        blur = {
            enabled  = true,
            size     = 6,
            passes   = 2,
            vibrancy = 0.12,
            noise    = 0.02,
        },
    },

    animations = {
        enabled = true,
    },
})

-- Default curves and animations, see https://wiki.hypr.land/configuring/core/animations/
hl.curve("easeOutQuint",   { type = "bezier", points = { {0.23, 1},    {0.32, 1}    } })
hl.curve("easeInOutCubic", { type = "bezier", points = { {0.65, 0.05}, {0.36, 1}    } })
hl.curve("linear",         { type = "bezier", points = { {0, 0},       {1, 1}       } })
hl.curve("almostLinear",   { type = "bezier", points = { {0.5, 0.5},   {0.75, 1}    } })
hl.curve("quick",          { type = "bezier", points = { {0.15, 0},    {0.1, 1}     } })

-- Default springs
hl.curve("easy",           { type = "spring", mass = 1, stiffness = 238.1191, damping = 24.21279333 })

-- Nothing OS 5.0 motion: short, decisive ease-out moves. No bounces.
hl.animation({ leaf = "global",        enabled = true,  speed = 8,    bezier = "default" })
hl.animation({ leaf = "border",        enabled = true,  speed = 8,    bezier = "easeOutQuint" })
hl.animation({ leaf = "windows",       enabled = true,  speed = 5.5,  spring = "easy" })
hl.animation({ leaf = "windowsIn",     enabled = true,  speed = 5.5,  spring = "easy",         style = "popin 94%" })
hl.animation({ leaf = "windowsOut",    enabled = true,  speed = 3.5,  bezier = "quick",        style = "popin 94%" })
hl.animation({ leaf = "fadeIn",        enabled = true,  speed = 2.8,  bezier = "almostLinear" })
hl.animation({ leaf = "fadeOut",       enabled = true,  speed = 2.4,  bezier = "almostLinear" })
hl.animation({ leaf = "fade",          enabled = true,  speed = 3.5,  bezier = "quick" })
hl.animation({ leaf = "layers",        enabled = true,  speed = 4.2,  bezier = "easeOutQuint" })
hl.animation({ leaf = "layersIn",      enabled = true,  speed = 5,    bezier = "easeOutQuint", style = "fade" })
hl.animation({ leaf = "layersOut",     enabled = true,  speed = 3,    bezier = "quick",        style = "fade" })
hl.animation({ leaf = "fadeLayersIn",  enabled = true,  speed = 2.5,  bezier = "almostLinear" })
hl.animation({ leaf = "fadeLayersOut", enabled = true,  speed = 2.2,  bezier = "almostLinear" })
hl.animation({ leaf = "workspaces",    enabled = true,  speed = 3,    bezier = "almostLinear", style = "fade" })
hl.animation({ leaf = "workspacesIn",  enabled = true,  speed = 2.6,  bezier = "almostLinear", style = "fade" })
hl.animation({ leaf = "workspacesOut", enabled = true,  speed = 3,    bezier = "almostLinear", style = "fade" })
hl.animation({ leaf = "zoomFactor",    enabled = true,  speed = 7,    bezier = "quick" })

-- Ref https://wiki.hypr.land/configuring/core/rules/workspace-rules/
-- "Smart gaps" / "No gaps when only"
-- uncomment all if you wish to use that.
-- hl.workspace_rule({ workspace = "w[tv1]", gaps_out = 0, gaps_in = 0 })
-- hl.workspace_rule({ workspace = "f[1]",   gaps_out = 0, gaps_in = 0 })
-- hl.window_rule({
--     name  = "no-gaps-wtv1",
--     match = { float = false, workspace = "w[tv1]" },
--     border_size = 0,
--     rounding    = 0,
-- })
-- hl.window_rule({
--     name  = "no-gaps-f1",
--     match = { float = false, workspace = "f[1]" },
--     border_size = 0,
--     rounding    = 0,
-- })

-- See https://wiki.hypr.land/configuring/layouts/dwindle-layout/ for more
hl.config({
    dwindle = {
        preserve_split = true, -- You probably want this
    },
})

-- See https://wiki.hypr.land/configuring/layouts/master-layout/ for more
hl.config({
    master = {
        new_status = "master",
    },
})

-- See https://wiki.hypr.land/configuring/layouts/scrolling-layout/ for more
hl.config({
    scrolling = {
        fullscreen_on_one_column = true,
    },
})


----------------
----  MISC  ----
----------------

hl.config({
    misc = {
        force_default_wallpaper = 0,     -- No stock anime wallpapers; swaybg owns the backdrop
        disable_hyprland_logo   = true,  -- Clean #0A0A0A start-up canvas
        mouse_move_enables_dpms = true,
        key_press_enables_dpms  = true,
    },
})


----------------
---- LAYERS ----
----------------

hl.config({
    layers = {
        allow_new_top_layers_over_existing_fullscreen = true, -- Set to false to make newly mapped top layers render below existing covering fullscreen window
    },
})


---------------
---- INPUT ----
---------------

hl.config({
    input = {
        kb_layout  = "es",
        kb_variant = "",
        kb_model   = "",
        kb_options = "",
        kb_rules   = "",

        follow_mouse = 1,

        sensitivity = 0, -- -1.0 - 1.0, 0 means no modification.

        touchpad = {
            natural_scroll = false,
        },
    },
})

hl.gesture({
    fingers = 3,
    direction = "horizontal",
    action = "workspace"
})

-- Example per-device config
-- See https://wiki.hypr.land/configuring/core/devices/ for more
hl.device({
    name        = "epic-mouse-v1",
    sensitivity = -0.5,
})


---------------------
---- KEYBINDINGS ----
---------------------

local mainMod = "SUPER" -- Sets "Windows" key as main modifier

-- Lucent system keys.
hl.bind(mainMod .. " + SPACE",  hl.dsp.exec_cmd(launcher))
hl.bind(mainMod .. " + RETURN", hl.dsp.exec_cmd(terminal))
hl.bind(mainMod .. " + E",      hl.dsp.exec_cmd(fileManager))
hl.bind(mainMod .. " + I",      hl.dsp.exec_cmd(controlCtr))
hl.bind(mainMod .. " + Q",      hl.dsp.window.close())
hl.bind(mainMod .. " + F",      hl.dsp.window.fullscreen({ mode = "fullscreen", action = "toggle" }))
hl.bind(mainMod .. " + V",      hl.dsp.window.float({ action = "toggle" }))
hl.bind(mainMod .. " + B",      hl.dsp.exec_cmd("firefox"))

-- Shutdown / session.
hl.bind(mainMod .. " + M", hl.dsp.exec_cmd("command -v hyprshutdown >/dev/null 2>&1 && hyprshutdown || hyprctl dispatch 'hl.dsp.exit()'"))

-- Layout helpers.
hl.bind(mainMod .. " + P", hl.dsp.window.pseudo())
hl.bind(mainMod .. " + J", hl.dsp.layout("togglesplit"))    -- dwindle only

-- Move focus with mainMod + arrow keys
hl.bind(mainMod .. " + left",  hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + right", hl.dsp.focus({ direction = "right" }))
hl.bind(mainMod .. " + up",    hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + down",  hl.dsp.focus({ direction = "down" }))

-- Switch workspaces with mainMod + [1-5]
-- Move active window to a workspace with mainMod + SHIFT + [1-5]
for i = 1, 5 do
    hl.bind(mainMod .. " + " .. i,         hl.dsp.focus({ workspace = i }))
    hl.bind(mainMod .. " + SHIFT + " .. i, hl.dsp.window.move({ workspace = i }))
end

-- Scratchpad, plus the special workspace hyprbars' minimize button uses.
hl.bind(mainMod .. " + S",         hl.dsp.workspace.toggle_special("magic"))
hl.bind(mainMod .. " + SHIFT + S", hl.dsp.window.move({ workspace = "special:magic" }))
hl.bind(mainMod .. " + SHIFT + M", hl.dsp.workspace.toggle_special("minimized"))

-- Scroll through existing workspaces with mainMod + scroll
hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mainMod .. " + mouse_up",   hl.dsp.focus({ workspace = "e-1" }))

-- Move/resize windows with mainMod + LMB/RMB and dragging
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Laptop multimedia keys for volume and LCD brightness
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("pamixer -i 5 --allow-boost"), { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("pamixer -d 5"),              { locked = true, repeating = true })
hl.bind("XF86AudioMute",        hl.dsp.exec_cmd("pamixer -t"),               { locked = true, repeating = true })
hl.bind("XF86AudioMicMute",     hl.dsp.exec_cmd("pamixer --default-source -t"), { locked = true, repeating = true })
hl.bind("XF86MonBrightnessUp",  hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%+"),                  { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown",hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%-"),                  { locked = true, repeating = true })

-- Requires playerctl
hl.bind("XF86AudioNext",  hl.dsp.exec_cmd("playerctl next"),       { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPlay",  hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPrev",  hl.dsp.exec_cmd("playerctl previous"),   { locked = true })


--------------------------------
---- WINDOWS AND WORKSPACES ----
--------------------------------

-- See https://wiki.hypr.land/configuring/core/rules/

-- Example window rules that are useful

local suppressMaximizeRule = hl.window_rule({
    -- Ignore maximize requests from all apps. You'll probably like this.
    name  = "suppress-maximize-events",
    match = { class = ".*" },

    suppress_event = "maximize",
})
-- suppressMaximizeRule:set_enabled(false)

hl.window_rule({
    -- Fix some dragging issues with XWayland
    name  = "fix-xwayland-drags",
    match = {
        class      = "^$",
        title      = "^$",
        xwayland   = true,
        float      = true,
        fullscreen = false,
        pin        = false,
    },

    no_focus = true,
})

-- Hyprland-run windowrule
hl.window_rule({
    name  = "move-hyprland-run",
    match = { class = "hyprland-run" },

    move  = "20 monitor_h-120",
    float = true,
})


--------------------------------
---- LUCENT LAYER MATERIALS ----
--------------------------------

-- Frost the dock, notification surfaces and eww cards so the translucent
-- Lucent fills read as material rather than flat black.
hl.layer_rule({
    name         = "lucent-waybar",
    match        = { namespace = "waybar" },
    blur         = true,
    ignore_alpha = 0.2,
})

hl.layer_rule({
    name         = "lucent-notifications",
    match        = { namespace = "notifications" },
    blur         = true,
    ignore_alpha = 0.2,
})

hl.layer_rule({
    name         = "lucent-rofi",
    match        = { namespace = "rofi" },
    blur         = true,
    ignore_alpha = 0.2,
})

hl.layer_rule({
    name         = "lucent-eww-desktop",
    match        = { namespace = "eww-desktop" },
    blur         = true,
    ignore_alpha = 0.2,
})

hl.layer_rule({
    name         = "lucent-eww-control-center",
    match        = { namespace = "eww-control-center" },
    blur         = true,
    ignore_alpha = 0.2,
})


--------------------------------
---- HYPRBARS · LUCENT BARS ----
--------------------------------

-- The plugin is loaded by `hyprpm reload` from the autostart block.  These
-- two blocks are therefore best-effort: the first evaluation happens before
-- the plugin exists, and the config reload that follows `hyprpm reload`
-- registers the options and buttons.
--
-- Button order is right-to-left, so close is added first.
pcall(function ()
    hl.config({
        plugin = {
            hyprbars = {
                enabled                   = true,
                bar_height                = 26,
                bar_color                 = "rgba(141414cc)",
                bar_blur                  = true,
                bar_text_size             = 11,
                bar_text_font             = "Geist",
                bar_text_weight           = 600,
                bar_text_align            = "left",
                bar_buttons_alignment     = "right",
                bar_part_of_window        = true,
                bar_precedence_over_border = true,
                bar_padding               = 8,
                bar_button_padding        = 6,
                icon_on_hover             = false,
                buttons_on_hover          = false,
                inactive_button_color     = "rgba(3a3a3ccc)",
                on_double_click           = "",
                col = {
                    text = "rgba(ffffffee)",
                },
            },
        },
    })
end)

pcall(function ()
    local hyprbars = hl.plugin and hl.plugin.hyprbars
    if not hyprbars or type(hyprbars.add_button) ~= "function" then
        return
    end

    -- Circular controls: Nothing Red close, white maximize, graphite minimise.
    hyprbars.add_button({
        bg_color = "rgba(d71921ff)",
        fg_color = "rgba(ffffffff)",
        size     = 14,
        icon     = "×",
        action   = "$HOME/.config/hypr/hyprbars-actions.sh close",
    })

    hyprbars.add_button({
        bg_color = "rgba(ffffffff)",
        fg_color = "rgba(000000ff)",
        size     = 14,
        icon     = "+",
        action   = "$HOME/.config/hypr/hyprbars-actions.sh maximize",
    })

    hyprbars.add_button({
        bg_color = "rgba(3a3a3ccc)",
        fg_color = "rgba(ffffffff)",
        size     = 14,
        icon     = "–",
        action   = "$HOME/.config/hypr/hyprbars-actions.sh minimize",
    })
end)
