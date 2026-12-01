-- Rich standalone PS Vita application catalogue.
-- VPK applications are kept separate from taiHEN plugin payloads.
-- Only entries with an audited direct release asset expose Install/Reinstall.

local function app_category(app)
    if app.category then return app.category end
    local kinds = {
        plugin_installer = "Plugin Installer",
        standalone_config_manager = "Configuration Manager",
        homebrew_store = "Homebrew Store",
        legacy_boot_manager = "Boot Tools",
        boot_animation_installer = "Boot Tools",
        legacy_per_title_plugin_manager = "Legacy Plugin Manager",
        homebrew_store_and_plugin_manager = "Homebrew Store & Plugin Manager",
        standalone_toolbox_with_plugin_manager = "Utility Toolbox",
        taihen_user_plugin = "System Plugin",
        standalone_usb_streaming_app_with_plugin = "USB Streaming",
        standalone_livearea_utility = "LiveArea Utility",
        vpk_plugin_installer = "Plugin Installer",
        equalizer_companion_app = "Plugin Companion",
        standalone_save_manager = "Save Manager",
        system_toolbox = "System Tools",
        plugin_companion = "Plugin Companion"
    }
    return kinds[app.type] or "Homebrew Application"
end

local function app_is_installed(app)
    return app.title_id ~= nil and game.exists(app.title_id)
end

local function app_icon(app)
    if not app.title_id then return nil end
    local paths = {"ux0:app/"..app.title_id.."/sce_sys/icon0.png","ur0:app/"..app.title_id.."/sce_sys/icon0.png"}
    for i=1,#paths do
        if files.exists(paths[i]) then
            local icon = image.load(paths[i])
            if icon then icon:resize(38,38) end
            return icon
        end
    end
    return nil
end

local function draw_app_icon(app, icon, x, y)
    if icon then
        icon:blit(x,y)
    else
        -- Consistent built-in fallback; no missing-art placeholder files required.
        draw.fillrect(x,y,38,38,color.shine:a(75))
        draw.rect(x,y,38,38,color.white:a(150))
        screen.print(x+19,y+10,"APP",0.62,color.white,0x0,__ACENTER)
    end
end

local function app_install(app, reinstall)
    if not app.download_url or not app.download_filename then
        os.dialog("The release package has not yet been imported and verified for AutoPlugin2. Open the source/release page and install the VPK with VitaShell.", app.name)
        return
    end
    if not files.exists("ux0:data/AUTOPLUGIN2/vpks/") then files.mkdir("ux0:data/AUTOPLUGIN2/vpks/") end
    local target = "ux0:data/AUTOPLUGIN2/vpks/"..app.download_filename
    files.delete(target)
    __file = app.name.." "..tostring(app.version or "")
    local old_callback = onNetGetFile
    onNetGetFile = nil
    local res = http.download(app.download_url,target)
    onNetGetFile = old_callback
    if not (res and res.headers and res.headers.status_code == 200 and files.exists(target)) then
        files.delete(target)
        __file = ""
        os.message("Download failed. Check the Wi-Fi connection and try again.")
        return
    end
    if app.expected_size and files.size and files.size(target) ~= app.expected_size then
        files.delete(target)
        __file = ""
        os.message("Package size verification failed. Installation was cancelled.")
        return
    end
    if app.sha256 and files.sha256 then
        local digest = files.sha256(target)
        if not digest or string.lower(tostring(digest)) ~= string.lower(app.sha256) then
            files.delete(target)
            __file = ""
            os.message("SHA-256 verification failed. Installation was cancelled.")
            return
        end
    elseif app.sha256 then
        os.dialog("The official release publishes a SHA-256 digest, but this ONElua build does not expose a SHA-256 file helper. The HTTPS download and published package size will be checked; cryptographic verification is unavailable on this device.", "Package verification")
        if app.expected_size and files.size and files.size(target) ~= app.expected_size then
            files.delete(target)
            __file = ""
            os.message("Package size verification failed. Installation was cancelled.")
            return
        end
    end
    local icon = get_icon0(target)
    if icon then icon:center() end
    game.install(target,false)
    files.delete(target)
    __file = ""
    if reinstall then
        os.message("Reinstall request completed. Check the LiveArea bubble and launch the app.")
    else
        os.message("Install request completed. Check the LiveArea bubble.")
    end
end

local function app_uninstall(app)
    if not app.title_id or not game.exists(app.title_id) then return end
    if os.message("Uninstall "..app.name.." from this Vita?\n\nThe application will be removed. Back up important data first; save-data handling may be separate.",1) == 1 then
        game.delete(app.title_id)
    end
end

function homebrew_apps_menu()
    if type(homebrew_apps) ~= "table" or #homebrew_apps == 0 then
        os.message("No homebrew applications are registered.")
        return
    end

    local scroll = newScroll(homebrew_apps, 6)
    local xscroll = 10
    local last_selected = scroll.sel
    local icon_cache = {}
    buttons.interval(10,6)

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

        local y = 78
        for i=scroll.ini,scroll.lim do
            local app = homebrew_apps[i]
            if i == scroll.sel then
                draw.offsetgradrect(5,y-7,950,46,color.shine:a(65),color.shine:a(40),0x0,color.shine:a(5),21)
            end
            if app.title_id and icon_cache[app.title_id] == nil then
                icon_cache[app.title_id] = app_icon(app) or false
            end
            local icon = app.title_id and icon_cache[app.title_id] or nil
            if icon == false then icon = nil end
            draw_app_icon(app,icon,18,y-3)
            screen.print(68,y,tostring(app.name),0.84,color.white,color.blue,__ALEFT)
            local meta = (app.version and ("v"..tostring(app.version)) or "Version n/a")
            if app.author then meta = meta.."  •  "..app.author end
            screen.print(68,y+17,meta,0.56,color.white,0x0,__ALEFT)
            local installed = app_is_installed(app)
            local state = installed and "INSTALLED" or (app.status == "legacy" and "LEGACY" or (app.download_url and "DOWNLOAD" or "INFO ONLY"))
            local state_color = installed and color.green or (app.status == "legacy" and color.orange or color.yellow)
            screen.print(930,y+4,state,0.62,state_color,0x0,__ARIGHT)
            y += 49
        end

        local selected = homebrew_apps[scroll.sel]
        if selected then
            local installed = app_is_installed(selected)
            local status = selected.status or "discovery_only"
            screen.print(20,408,tostring(app_category(selected)),0.62,color.yellow,0x0,__ALEFT)
            screen.print(940,408,"UPDATED: "..tostring(selected.updated or "Date not verified"),0.62,color.white,0x0,__ARIGHT)
            screen.print(20,432,"AUTHOR: "..tostring(selected.author or "Not listed"),0.62,color.white,0x0,__ALEFT)
            local firmware = selected.firmware and ("  |  "..selected.firmware) or ""
            screen.print(940,432,"VERSION: "..tostring(selected.version or "Not listed")..firmware,0.58,color.white,0x0,__ARIGHT)
            local desc = tostring(selected.description or "No description available.")
            if screen.textwidth(desc,0.66) > 920 then
                xscroll = screen.print(xscroll,460,desc,0.66,color.white,color.blue,__SLEFT,920)
            else
                screen.print(480,460,desc,0.66,color.white,color.blue,__ACENTER)
            end
            local package = selected.vpk and ("VPK: "..selected.vpk) or "VPK package: not recorded"
            screen.print(20,490,package,0.58,color.white,0x0,__ALEFT)
            local note
            if installed then
                note = selected.download_url and "X REINSTALL     SQUARE UNINSTALL     TRIANGLE GUIDE" or "INSTALLED  |  Uninstall available  |  Reinstall via official package"
            elseif selected.download_url then
                note = "X INSTALL     TRIANGLE GUIDE"
            else
                note = string.upper(status).."  |  PACKAGE NOT YET VERIFIED FOR DIRECT INSTALL"
            end
            screen.print(480,530,note,0.68,installed and color.green or color.yellow,0x0,__ACENTER)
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

        local selected = homebrew_apps[scroll.sel]
        if selected and buttons.triangle then
            local guide = tostring(selected.description or "")
            guide = guide.."\n\nAuthor: "..tostring(selected.author or "Not listed")
            guide = guide.."\nVersion: "..tostring(selected.version or "Not listed")
            guide = guide.."\nLast update: "..tostring(selected.updated or "Not verified")
            guide = guide.."\nCategory: "..tostring(app_category(selected))
            guide = guide.."\nSource: "..tostring(selected.source or "Not listed")
            guide = guide.."\nRelease: "..tostring(selected.release or "Not listed")
            if selected.companion_for then guide = guide.."\nCompanion for: "..selected.companion_for end
            os.dialog(guide,"APP GUIDE & ABOUT — "..selected.name)
        end
        if selected and buttons.accept then
            if app_is_installed(selected) then
                if selected.download_url then
                    if os.message("Reinstall "..selected.name.." using the registered release package?",1) == 1 then
                        app_install(selected,true)
                    end
                else
                    os.dialog("This application is installed, but AutoPlugin2 has no verified package asset for reinstall. Use the official source/release page and VitaShell.",selected.name)
                end
            elseif selected.download_url then
                if os.message("Download and install "..selected.name.."?",1) == 1 then app_install(selected,false) end
            else
                os.dialog("AutoPlugin2 has not yet verified a direct VPK asset for this entry. Use the official release/source page and install with VitaShell.",selected.name)
            end
        end
        if selected and buttons.square and app_is_installed(selected) then
            app_uninstall(selected)
        end
        vol_mp3()
    end
end
