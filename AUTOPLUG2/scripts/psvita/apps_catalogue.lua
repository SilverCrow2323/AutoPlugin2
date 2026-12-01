-- Standalone PS Vita applications and plugin managers.
-- This screen is informational: discovery_only entries are not downloadable
-- or installable from AutoPlugin2 until their VPK assets are imported/verified.

function homebrew_apps_menu()
    if type(homebrew_apps) ~= "table" or #homebrew_apps == 0 then
        os.message("No homebrew applications are registered.")
        return
    end

    local scroll = newScroll(homebrew_apps, 8)
    local xscroll = 10
    local last_selected = scroll.sel
    buttons.interval(10, 6)

    while true do
        buttons.read()
        if last_selected ~= scroll.sel then
            xscroll = 10
            last_selected = scroll.sel
        end
        if back then back:blit(0,0) end
        if snow then stars.render() end
        wave:blit(0.7,50)

        draw.fillrect(0,0,960,55,color.shine:a(15))
        screen.print(480,20,"HOMEBREW APPS & MANAGERS",1.0,color.white,color.blue,__ACENTER)

        local y = 105
        for i=scroll.ini,scroll.lim do
            local app = homebrew_apps[i]
            if i == scroll.sel then
                draw.offsetgradrect(5,y-14,950,42,color.shine:a(65),color.shine:a(40),0x0,color.shine:a(5),21)
            end
            local version = app.version and ("  v"..tostring(app.version)) or ""
            screen.print(28,y,tostring(app.name)..version,0.88,color.white,color.blue,__ALEFT)
            local state = app.status or "discovery_only"
            local state_color = color.yellow
            if state == "legacy" then state_color = color.yellow end
            if state == "verified" then state_color = color.yellow end
            screen.print(930,y,string.upper(state),0.66,state_color,color.blue,__ARIGHT)
            y += 42
        end

        local selected = homebrew_apps[scroll.sel]
        if selected then
            screen.print(25,425,tostring(selected.type or "application"),0.66,color.yellow,0x0,__ALEFT)
            local identity = ""
            if selected.version then identity = identity.."v"..tostring(selected.version) end
            if selected.title_id then identity = identity.."  |  "..tostring(selected.title_id) end
            if identity ~= "" then screen.print(935,425,identity,0.64,color.white,0x0,__ARIGHT) end

            local artifact = selected.vpk or selected.module or selected.plugin
            if artifact then
                screen.print(25,450,"PACKAGE / MODULE: "..tostring(artifact),0.60,color.white,0x0,__ALEFT)
            end
            local target = selected.plugin_path or selected.animation_file
            if target then
                screen.print(25,472,"DESTINATION: "..tostring(target),0.58,color.white,0x0,__ALEFT)
            elseif selected.section then
                screen.print(25,472,"taiHEN SECTION: *"..tostring(selected.section),0.58,color.white,0x0,__ALEFT)
            end

            local desc = tostring(selected.description or "")
            if screen.textwidth(desc) > 910 then
                xscroll = screen.print(xscroll,505,desc,0.72,color.white,color.blue,__SLEFT,910)
            else
                screen.print(480,505,desc,0.72,color.white,color.blue,__ACENTER)
            end
            local note = "DISCOVERY ONLY: package not yet verified for AutoPlugin2 installation."
            if selected.status == "legacy" then
                note = "LEGACY: retained for reference; prefer its documented successor where available."
            elseif selected.status == "verified" then
                note = "VERIFIED ENTRY: package and installation workflow have been checked."
            end
            screen.print(480,545,note,0.62,color.yellow,0x0,__ACENTER)
        end

        screen.flip()

        if buttons.up or buttons.analogly < -60 then
            if scroll:up() then xscroll = 10 end
        end
        if buttons.down or buttons.analogly > 60 then
            if scroll:down() then xscroll = 10 end
        end
        if buttons.left or buttons.right then xscroll = 10 end
        if buttons.cancel then break end
        vol_mp3()
    end
end
