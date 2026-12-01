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

local function app_requires_plugin_cleanup(app)
    return app.plugin ~= nil or app.module ~= nil or app.installs_plugin ~= nil or app.plugin_path ~= nil or
        app.animation_file ~= nil or app.vpk_installer == true or app.type == "plugin_installer" or
        app.type == "vpk_plugin_installer" or app.type == "taihen_user_plugin" or
        app.type == "equalizer_companion_app" or app.type == "standalone_usb_streaming_app_with_plugin" or
        app.type == "legacy_boot_manager" or app.type == "boot_animation_installer"
end

local function app_icon(app)
    if not app.title_id then return nil end
    local paths = {"ux0:app/"..app.title_id.."/sce_sys/icon0.png","ur0:app/"..app.title_id.."/sce_sys/icon0.png"}
    for i=1,#paths do
        if files.exists(paths[i]) then
            local icon = image.load(paths[i])
            if icon then icon:resize(60,60) end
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
        draw.fillrect(x,y,60,60,color.shine:a(75))
        draw.rect(x,y,60,60,color.white:a(150))
        screen.print(x+30,y+22,"APP",0.72,color.white,0x0,__ACENTER)
    end
end

local function app_install(app, reinstall)
    if app.manual_install_only then
        os.dialog(tostring(app.manual_install_note or "This package requires manual installation. Follow the upstream guide and verify firmware, model and hardware requirements."), app.name)
        return
    end
    if app.hardware_family == "PCH-1000" and (hw.model() == "Vita Slim" or hw.model() == "PlayStation TV") then
        os.dialog("This installer is for the PS Vita 1000 (PCH-1000) accessory port. The detected model is "..tostring(hw.model())..". No package was downloaded or installed.",app.name)
        return
    end
    if app.required_firmware then
        local firmware = tostring(os.swversion() or "")
        local allowed = false
        for required in tostring(app.required_firmware):gmatch("[^/]+") do
            if firmware:find(required,1,true) then allowed = true end
        end
        if not allowed then
            os.dialog("This installer is intended for firmware "..app.required_firmware..". Detected system version: "..firmware..". The download/install action has been blocked.",app.name)
            return
        end
    end
    if app.requires_enso and not (files.exists("ur0:tai/boot_config.txt") or files.exists("vs0:tai/boot_config.txt")) then
        os.dialog("YAMT requires an active Ensō installation. No Ensō boot configuration was detected. Do not install YAMT on this system until Ensō is installed and verified.",app.name)
        return
    end
    for i=1,#(app.conflicts or {}) do
        local conflict = tostring(app.conflicts[i])
        if tai.find("KERNEL",conflict) or tai.find("ALL",conflict) or tai.find("NPXS10015",conflict) then
            os.dialog("Installation blocked: "..conflict.." is already active. Disable and remove the conflicting storage driver using its own documented procedure, reboot, then try again.",app.name)
            return
        end
    end
    if app.requires_plugin and not (tai.find("KERNEL",app.requires_plugin) or tai.find("ALL",app.requires_plugin)) then
        os.dialog("Install the required plugin first: "..app.requires_plugin,app.name)
        return
    end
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

function install_catalogue_app_by_id(title_id)
    if type(homebrew_apps) ~= "table" then return false end
    for i=1,#homebrew_apps do
        local app = homebrew_apps[i]
        if app.title_id == title_id then
            if app_is_installed(app) then
                os.message(app.name.." is already installed. Open the app catalogue to reinstall or inspect it.")
                return true
            end
            app_install(app,false)
            return true
        end
    end
    os.message("The requested installer is not registered in the application catalogue.")
    return false
end

local function app_uninstall(app)
    if not app.title_id or not game.exists(app.title_id) then return end
    if app_requires_plugin_cleanup(app) then
        os.dialog("This application also installs or manages plugin/boot files. AutoPlugin2 has not verified a complete cleanup procedure for this package, so generic deletion is blocked to prevent orphaned modules or boot entries. Use the application's own uninstaller or documented removal procedure first.",app.name)
        return
    end
    if os.message("Uninstall "..app.name.." from this Vita?\n\nThe application will be removed. Back up important data first; save-data handling may be separate.",1) == 1 then
        game.delete(app.title_id)
    end
end

local function wrap_app_description(value, max_width, scale, max_lines)
    local words = {}
    for word in tostring(value or ""):gmatch("%S+") do words[#words+1] = word end
    local lines, current, index = {}, "", 1
    while index <= #words do
        local candidate = current == "" and words[index] or (current.." "..words[index])
        if screen.textwidth(candidate,scale) <= max_width or current == "" then
            current = candidate
            index += 1
        else
            lines[#lines+1] = current
            current = ""
            if #lines >= max_lines then break end
        end
    end
    if current ~= "" and #lines < max_lines then lines[#lines+1] = current end
    if index <= #words and #lines > 0 then
        local last = lines[#lines]
        while #last > 0 and screen.textwidth(last.." ...",scale) > max_width do
            last = last:sub(1,-2)
        end
        lines[#lines] = last.." ..."
    end
    return table.concat(lines,"\n")
end

function homebrew_apps_menu()
    if type(homebrew_apps) ~= "table" or #homebrew_apps == 0 then
        os.message("No homebrew applications are registered.")
        return
    end

    local scroll = newScroll(homebrew_apps,4)
    local icon_cache = {}
    buttons.interval(10,6)

    while true do
        buttons.read()
        if back then back:blit(0,0) end
        if snow then stars.render() end
        wave:blit(0.7,50)

        draw.fillrect(0,0,960,55,color.shine:a(15))
        screen.print(480,20,"HOMEBREW APPS & MANAGERS",1.0,color.white,color.blue,__ACENTER)

        local y = 66
        for i=scroll.ini,scroll.lim do
            local app = homebrew_apps[i]
            local installed = app_is_installed(app)
            if i == scroll.sel then
                draw.offsetgradrect(5,y,950,106,color.shine:a(70),color.shine:a(35),0x0,color.shine:a(8),21)
            else
                draw.fillrect(5,y,950,106,color.black:a(55))
                draw.rect(5,y,950,106,color.white:a(45))
            end

            if app.title_id and icon_cache[app.title_id] == nil then
                icon_cache[app.title_id] = app_icon(app) or false
            end
            local icon = app.title_id and icon_cache[app.title_id] or nil
            if icon == false then icon = nil end
            draw_app_icon(app,icon,20,y+20)

            screen.print(102,y+8,tostring(app.name),0.88,color.white,color.blue,__ALEFT)
            screen.print(935,y+8,"VERSION "..tostring(app.version or "Not listed"),0.62,color.white,0x0,__ARIGHT)
            screen.print(102,y+29,"AUTHOR: "..tostring(app.author or "Not listed"),0.58,color.white,0x0,__ALEFT)
            screen.print(935,y+29,"UPDATED: "..tostring(app.updated or "Date not verified"),0.58,color.white,0x0,__ARIGHT)
            screen.print(102,y+47,tostring(app_category(app)),0.56,color.green,0x0,__ALEFT)
            if app.vpk then screen.print(935,y+47,"VPK: "..tostring(app.vpk),0.52,color.yellow,0x0,__ARIGHT) end

            local description = wrap_app_description(app.description or "No description available.",810,0.57,2)
            screen.print(102,y+63,description,0.57,color.white,0x0,__ALEFT)

            local action
            local action_color = color.yellow
            if app.manual_install_only then
                action = "MANUAL INSTALL ONLY   |   X VIEW GUIDE"
            elseif installed and app.download_url then
                action = "INSTALLED   |   X REINSTALL   |   SQUARE "..(app_requires_plugin_cleanup(app) and "CLEANUP GUIDE" or "UNINSTALL")
                action_color = color.green
            elseif installed then
                action = "INSTALLED   |   REINSTALL VIA OFFICIAL PACKAGE   |   SQUARE "..(app_requires_plugin_cleanup(app) and "CLEANUP GUIDE" or "UNINSTALL")
                action_color = color.green
            elseif app.download_url then
                action = "AVAILABLE   |   X INSTALL"
            else
                action = string.upper(app.status or "INFO ONLY").."   |   PACKAGE NOT VERIFIED FOR DIRECT INSTALL"
            end
            screen.print(935,y+91,action,0.58,action_color,0x0,__ARIGHT)
            y += 112
        end

        screen.print(480,520,"UP/DOWN: SELECT   X: INSTALL / REINSTALL   SQUARE: UNINSTALL   TRIANGLE: GUIDE & ABOUT",0.58,color.white,color.blue,__ACENTER)
        screen.flip()

        if buttons.up or buttons.analogly < -60 then scroll:up() end
        if buttons.down or buttons.analogly > 60 then scroll:down() end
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
            if selected.manual_install_only then
                os.dialog(tostring(selected.manual_install_note or selected.description or "Manual installation is required."), selected.name)
            elseif app_is_installed(selected) then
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
