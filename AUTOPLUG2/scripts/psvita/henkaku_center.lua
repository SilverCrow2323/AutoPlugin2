-- HENkaku Control Center
-- Unified firmware, exploit, Ensō and storage dashboard.
-- Read-only system detection is deliberately conservative: no undocumented
-- ONElua APIs are assumed for model, serial, exploit payload or unsafe mode.

local function hcc_driver_state()
    local storage = tai.find("KERNEL","storagemgr.skprx") ~= nil or files.exists("ur0:tai/storagemgr.skprx")
    local yamt = tai.find("KERNEL","yamt.skprx") ~= nil or tai.find("KERNEL","ur0:tai/yamt.skprx") ~= nil or
        tai.find("KERNEL","yamt_helper.skprx") ~= nil or tai.find("KERNEL","ur0:tai/yamt_helper.skprx") ~= nil or
        tai.find("NPXS10015","yamt.suprx") ~= nil or files.exists("ur0:tai/yamt.skprx") or
        files.exists("ur0:tai/yamt_helper.skprx") or files.exists("ur0:tai/yamt.suprx") or files.exists("ur0:tai/yamt.cfg")
    local gamesd = tai.find("KERNEL","gamesd.skprx") ~= nil or files.exists("ur0:tai/gamesd.skprx")
    local usbmc = tai.find("KERNEL","usbmc.skprx") ~= nil or files.exists("ur0:tai/usbmc.skprx")
    local sdgamesd = tai.find("KERNEL","sdgamesd.skprx") ~= nil or files.exists("ur0:tai/sdgamesd.skprx")
    local count = 0
    if storage then count += 1 end
    if yamt then count += 1 end
    if gamesd then count += 1 end
    if usbmc then count += 1 end
    if sdgamesd then count += 1 end
    return { storage=storage, yamt=yamt, gamesd=gamesd, usbmc=usbmc, sdgamesd=sdgamesd, conflict=count>1, count=count }
end

local function hcc_enso_state()
    local ur0 = files.exists("ur0:tai/boot_config.txt")
    local vs0 = files.exists("vs0:tai/boot_config.txt")
    return ur0 or vs0, ur0, vs0
end

local function hcc_firmware()
    return tostring(os.swversion() or "Unknown")
end

local function hcc_checkbox(x,y,label,checked,detail)
    draw.rect(x,y+2,15,15,color.white:a(190))
    if checked then
        draw.fillrect(x+3,y+5,9,9,color.green)
        screen.print(x+7,y+3,"X",0.48,color.white,0x0,__ACENTER)
    end
    screen.print(x+23,y,label,0.68,color.white,0x0,__ALEFT)
    if detail then screen.print(x+430,y,detail,0.62,checked and color.green or color.yellow,0x0,__ARIGHT) end
end

local function hcc_mount_map(driver)
    local map = { ux0="Not assigned", uma0="Not assigned" }
    if driver.storage and files.exists("ur0:tai/storage_config.txt") then
        local data = files.read("ur0:tai/storage_config.txt") or ""
        for line in data:gmatch("[^\r\n]+") do
            local device,mount = line:match("^%s*([%w]+)%s*=%s*([%w]+)%s*$")
            if device and mount then
                local friendly = ({ GCD="SD2Vita", MCD="Sony Memory Card", INT="Internal Storage", UMA="USB / PSVSD" })[device] or device
                if mount == "ux0" then map.ux0 = friendly
                elseif mount == "uma0" then map.uma0 = friendly end
            end
        end
    elseif driver.yamt then
        map.ux0, map.uma0 = "Managed by YAMT", "Managed by YAMT"
    end
    return map
end

local function hcc_partition_line(partition, description, assignment, y)
    local present = files.exists(partition..":")
    local info = present and os.devinfo(partition..":") or nil
    local state = info and "MOUNTED" or "NOT MOUNTED"
    local status_color = info and color.green or color.yellow
    screen.print(38,y,partition..":",0.68,color.white,0x0,__ALEFT)
    screen.print(180,y,description,0.62,color.white,0x0,__ALEFT)
    screen.print(560,y,tostring(assignment or "—"),0.62,color.white,0x0,__ALEFT)
    screen.print(925,y,state,0.62,status_color,0x0,__ARIGHT)
end

local function hcc_mount_editor()
    local targets = {
        { name="ux0", source="GCD" },
        { name="uma0", source="MCD" },
        { name="imc0", source="INT" },
        { name="xmc0", source="none" },
        { name="grw0", source="none" }
    }
    local sources = {
        { id="none", label="Not assigned" },
        { id="GCD", label="SD2Vita" },
        { id="MCD", label="Sony Memory Card" },
        { id="INT", label="Internal Storage" },
        { id="UMA", label="USB / PSVSD" }
    }
    local friendly = { GCD="SD2Vita", MCD="Sony Memory Card", INT="Internal Storage", UMA="USB / PSVSD" }
    local config_path = "ur0:tai/storage_config.txt"
    if not files.exists(config_path) then
        if files.exists(path_plugins.."storage_config.txt") then
            files.copy(path_plugins.."storage_config.txt","ur0:tai/storage_config.txt")
        end
    end
    local current = {}
    for i=1,#targets do current[targets[i].name] = targets[i].source or "none" end
    if files.exists(config_path) then
        local data = files.read(config_path) or ""
        for line in data:gmatch("[^\\r\\n]+") do
            local device,mount = line:match("^%s*([%w]+)%s*=%s*([%w]+)%s*$")
            if device and current[mount] ~= nil then current[mount] = device end
        end
    end
    local scroll = newScroll(targets,#targets)
    buttons.interval(10,6)
    while true do
        buttons.read()
        if back2 then back2:blit(0,0) end
        if snow then stars.render() end
        wave:blit(0.7,50)
        draw.fillrect(0,0,960,55,color.black:a(100))
        screen.print(480,20,"STORAGE MOUNT CONFIGURATION",0.95,color.white,color.blue,__ACENTER)
        screen.print(35,78,"MOUNT POINT",0.68,color.yellow,0x0,__ALEFT)
        screen.print(500,78,"ASSIGNED STORAGE SOURCE",0.68,color.yellow,0x0,__ALEFT)
        local y = 125
        for i=scroll.ini,scroll.lim do
            local target = targets[i]
            local selected = current[target.name] or "none"
            if i == scroll.sel then draw.offsetgradrect(15,y-12,930,43,color.shine:a(75),color.shine:a(35),0x0,color.shine:a(8),20) end
            screen.print(35,y,target.name..":",0.88,color.white,0x0,__ALEFT)
            screen.print(500,y,friendly[selected] or "Not assigned",0.82,selected == "none" and color.yellow or color.green,0x0,__ALEFT)
            y += 58
        end
        screen.print(30,430,"LEFT / RIGHT: CHANGE SOURCE",0.62,color.white,color.blue,__ALEFT)
        screen.print(30,458,"TRIANGLE: SAVE    CIRCLE: CANCEL",0.62,color.white,color.blue,__ALEFT)
        screen.print(30,490,"Exactly one source must be assigned to ux0:. A source can be used only once.",0.56,color.yellow,0x0,__ALEFT)
        screen.print(30,515,"Changes take effect after reboot. This editor does not format storage.",0.56,color.white,0x0,__ALEFT)
        screen.flip()

        if buttons.up or buttons.analogly < -60 then scroll:up() end
        if buttons.down or buttons.analogly > 60 then scroll:down() end
        if buttons.cancel then return end
        if buttons.released.left or buttons.released.right then
            local target = targets[scroll.sel]
            local index = 1
            for i=1,#sources do if sources[i].id == current[target.name] then index = i end end
            local step = buttons.released.right and 1 or -1
            local attempts = 0
            repeat
                index += step
                if index > #sources then index = 1 elseif index < 1 then index = #sources end
                attempts += 1
                local candidate = sources[index].id
                local used = false
                for j=1,#targets do
                    if j ~= scroll.sel and current[targets[j].name] == candidate and candidate ~= "none" then used = true end
                end
                if not used then current[target.name] = candidate; break end
            until attempts >= #sources
        end
        if buttons.triangle then
            if current.ux0 == "none" then
                os.message("ux0: must have a storage source assigned.")
            else
                local used = {}
                local output = {}
                local order = {"MCD","INT","GCD","UMA"}
                for i=1,#targets do
                    local source = current[targets[i].name]
                    if source ~= "none" then
                        if used[source] then
                            output = nil
                            break
                        end
                        used[source] = true
                    end
                end
                if output then
                    for i=1,#order do
                        local source = order[i]
                        for j=1,#targets do
                            if current[targets[j].name] == source then
                                output[#output+1] = source.."="..targets[j].name
                            end
                        end
                    end
                    local content = table.concat(output,"\n").."\n"
                    local previous = files.read(config_path)
                    if previous and time_machine and time_machine.snapshot then
                        if not time_machine.snapshot("before_storage_mount_edit",previous) then
                            os.message("Could not create a recovery snapshot. Mount configuration was not changed.")
                            return
                        end
                    end
                    local backup = config_path..".autoplugin2.bak"
                    if previous then files.copy(config_path,backup) end
                    local tmp = config_path..".tmp"
                    if not files.write(tmp,content) or files.read(tmp) ~= content or not files.write(config_path,content) or files.read(config_path) ~= content then
                        if previous then files.write(config_path,previous) else files.delete(config_path) end
                        files.delete(tmp)
                        os.message("Mount configuration write failed. Previous settings were restored.")
                        return
                    end
                    files.delete(tmp)
                    if os.message("Mount configuration saved. Reboot now to apply the new assignments?",1) == 1 then
                        change = true
                        exit_bye_bye()
                    else
                        os.dialog("Mount configuration saved. Reboot the Vita before relying on the new assignments.", "Storage Configuration")
                        return
                    end
                else
                    os.message("A storage source is assigned to more than one mount point. Choose each source only once.")
                end
            end
        end
        vol_mp3()
    end
end

local function hcc_install_storagemgr()
    local driver = hcc_driver_state()
    if driver.conflict or driver.yamt or driver.gamesd or driver.usbmc or driver.sdgamesd then
        os.dialog("Another storage driver is installed or registered. AutoPlugin2 will not install StorageMgr over YAMT, gamesd, usbmc or another SD2Vita driver. Remove the existing driver with its own supported uninstaller, reboot, then return here.", "Storage Driver Safety Check")
        return
    end
    if driver.storage then
        os.dialog("StorageMgr is already detected. Use Mount Configuration to edit its existing storage_config.txt file.", "StorageMgr")
        return
    end
    if os.message("Install StorageMgr v3.2?\n\nThis downloads the official kernel module, backs up any existing target files, adds the KERNEL entry and requires a reboot. It does not format the microSD card.",1) ~= 1 then return end

    local folder = "ux0:data/AUTOPLUGIN2/downloads/"
    files.mkdir("ux0:data/AUTOPLUGIN2/")
    files.mkdir("ux0:data/AUTOPLUGIN2/downloads/")
    local download = folder.."storagemgr.skprx"
    __file = "StorageMgr v3.2"
    local old_callback = onNetGetFile
    onNetGetFile = nil
    local response = http.download("https://github.com/TeamFAPS/PSVita-StorageMgr/releases/download/v3.2/storagemgr.skprx",download)
    onNetGetFile = old_callback
    __file = ""
    if not (response and response.headers and response.headers.status_code == 200 and files.exists(download)) then
        files.delete(download)
        os.message("StorageMgr download failed. No system files were changed.")
        return
    end
    if files.size and files.size(download) ~= 17285 then
        files.delete(download)
        os.message("StorageMgr package size did not match the official v3.2 asset. Installation cancelled.")
        return
    end

    files.mkdir("ur0:tai/")
    local had_plugin = files.exists("ur0:tai/storagemgr.skprx")
    local had_config = files.exists("ur0:tai/storage_config.txt")
    if had_plugin then files.copy("ur0:tai/storagemgr.skprx","ur0:tai/storagemgr.skprx.autoplugin2.bak") end
    if had_config then
        files.copy("ur0:tai/storage_config.txt","ur0:tai/storage_config.txt.autoplugin2.bak")
    elseif files.exists(path_plugins.."storage_config.txt") then
        files.copy(path_plugins.."storage_config.txt","ur0:tai/storage_config.txt")
        if not files.exists("ur0:tai/storage_config.txt") then
            os.message("Could not create storage_config.txt. No plugin files were changed.")
            return
        end
    else
        os.message("The bundled StorageMgr sample configuration is missing. Installation cancelled.")
        return
    end
    files.copy(download,"ur0:tai/storagemgr.skprx")
    if not files.exists("ur0:tai/storagemgr.skprx") then
        if not had_config then files.delete("ur0:tai/storage_config.txt") end
        os.message("Could not copy StorageMgr into ur0:tai. Existing configuration was left untouched.")
        return
    end
    tai.put("KERNEL","ur0:tai/storagemgr.skprx",1)
    if not tai.sync() then
        tai.del("KERNEL","ur0:tai/storagemgr.skprx")
        files.delete("ur0:tai/storagemgr.skprx")
        if had_plugin and files.exists("ur0:tai/storagemgr.skprx.autoplugin2.bak") then
            files.copy("ur0:tai/storagemgr.skprx.autoplugin2.bak","ur0:tai/storagemgr.skprx")
        end
        if had_config and files.exists("ur0:tai/storage_config.txt.autoplugin2.bak") then
            files.copy("ur0:tai/storage_config.txt.autoplugin2.bak","ur0:tai/storage_config.txt")
        elseif not had_config then
            files.delete("ur0:tai/storage_config.txt")
        end
        os.message("Could not save taiHEN config.txt. StorageMgr installation was rolled back.")
        return
    end
    change = true
    if os.message("StorageMgr v3.2 is installed and registered. A reboot is required before it can mount storage. Restart now?",1) == 1 then
        exit_bye_bye()
    else
        os.dialog("Installation files are in place. Reboot the Vita before using StorageMgr. Configure mounts from HENkaku Control Center after reboot.", "StorageMgr Installed")
    end
end

local function hcc_action(action)
    local firmware = hcc_firmware()
    local driver = hcc_driver_state()
    local enso = hcc_enso_state()
    if action == 1 then
        if firmware:find("3.60",1,true) then
            os.uri("https://henkaku.xyz/")
        elseif firmware:find("3.65",1,true) or firmware:find("3.68",1,true) or firmware:find("3.74",1,true) then
            os.uri("https://vita.hacks.guide/installing-h-encore.html")
        else
            os.uri("https://vita.hacks.guide/")
        end
    elseif action == 2 then
        if firmware:find("3.60",1,true) then
            install_catalogue_app_by_id("MLCL00002")
        else
            os.dialog("HENkaku Offline Installer is for the 3.60 email exploit. It is not the correct installer for firmware "..firmware..". Use the firmware-specific h-encore / HENlo method instead.", "Offline Installer Compatibility")
        end
    elseif action == 3 then
        if firmware:find("3.65",1,true) then
            if enso then
                os.dialog("An Ensō boot configuration is already present. The installer can still be useful for repair, but do not reinstall or uninstall Ensō unless you have read the official guide and prepared a recovery plan.", "Ensō Already Detected")
            end
            if os.message("Download the official Ensō v1.1 installer for firmware 3.65?\n\nInstalling Ensō permanently modifies the boot process. This action only installs the VPK; it does not activate Ensō.",1) == 1 then
                install_catalogue_app_by_id("MLCL00003")
            end
        else
            os.dialog("This registered Ensō package is the 3.65 installer. Detected firmware: "..firmware..". The installer download has been blocked. Use the matching official Ensō guide for your firmware.", "Ensō Compatibility")
        end
    elseif action == 4 then
        if driver.conflict then
            os.dialog("More than one storage driver was detected. Resolve the conflict before installing or switching drivers.", "Storage Driver Conflict")
        elseif driver.storage or driver.yamt or driver.gamesd or driver.usbmc or driver.sdgamesd then
            os.dialog("A storage driver is already present. Do not install YAMT over StorageMgr or another driver. Remove the current driver with its own supported uninstaller first.", "Storage Driver Safety Check")
        elseif not enso then
            os.dialog("YAMT requires Ensō and supports firmware 3.60 / 3.65. No Ensō boot configuration was detected, so installation is blocked.", "YAMT Requirements")
        else
            install_catalogue_app_by_id("SKGYAMT01")
        end
    elseif action == 5 then
        hcc_install_storagemgr()
    elseif action == 6 then
        if driver.conflict then
            os.dialog("Storage driver conflict detected. Mount editing is locked until only one driver remains.", "Storage Driver Conflict")
        elseif driver.storage then
            hcc_mount_editor()
        elseif driver.yamt then
            os.dialog("YAMT mount settings are managed in the Vita Settings application:\nSettings > Devices > Storage Devices\n\nSelect Use YAMT, then assign ux0: and uma0: as required. Do not edit StorageMgr's storage_config.txt while YAMT is active.", "YAMT Mount Settings")
        else
            os.dialog("No supported SD2Vita driver was detected. Install YAMT (requires Ensō, firmware 3.60/3.65) or StorageMgr, then return here to configure mounts.", "Mount Configuration")
        end
    elseif action == 7 then
        install_catalogue_app_by_id("SKGD3PL0Y")
    elseif action == 8 then
        homebrew_apps_menu()
    end
end

function henkaku_control_center()
    local actions = {
        { text="HENkaku Online Unlock / Guide", desc="Firmware-aware entry point for the official exploit instructions." },
        { text="Install HENkaku Offline Installer", desc="3.60 only. Installs the email-based offline exploit VPK." },
        { text="Install Ensō Installer", desc="3.65 package. Installs the official VPK; permanent activation remains manual." },
        { text="Install YAMT Installer", desc="Requires Ensō, firmware 3.60/3.65 and no other storage driver." },
        { text="Install StorageMgr v3.2", desc="Downloads the official kernel module and safely registers it in taiHEN." },
        { text="Mount Configuration", desc="Opens StorageMgr's mount editor or explains YAMT's Settings controls." },
        { text="Install VitaDeploy", desc="Install the all-in-one deployment and maintenance toolbox from its verified release package." },
        { text="Homebrew Apps & Managers", desc="Open the full app catalogue, including all registered applications and companion tools." }
    }
    local scroll = newScroll(actions,5)
    buttons.interval(10,6)
    while true do
        buttons.read()
        if change or ReloadConfig then buttons.homepopup(0) else buttons.homepopup(1) end
        if back then back:blit(0,0) end
        if snow then stars.render() end
        wave:blit(0.7,50)

        local firmware = hcc_firmware()
        local driver = hcc_driver_state()
        local enso, enso_ur0, enso_vs0 = hcc_enso_state()
        local map = hcc_mount_map(driver)
        local sysident = tai.find("NPXS10015","sysident.suprx") ~= nil or tai.find("NPXS10016","sysident.suprx") ~= nil or files.exists("ur0:tai/sysident.suprx")

        draw.fillrect(0,0,960,55,color.shine:a(18))
        screen.print(480,17,"HENKAKU CONTROL CENTER",1.08,color.white,color.blue,__ACENTER)
        screen.print(480,39,"FIRMWARE  •  EXPLOIT  •  ENSO  •  STORAGE",0.56,color.white,0x0,__ACENTER)

        -- System identity panel
        draw.fillrect(15,65,455,150,color.black:a(75))
        draw.rect(15,65,455,150,color.white:a(75))
        screen.print(30,75,"SYSTEM IDENTITY",0.78,color.yellow,0x0,__ALEFT)
        screen.print(30,102,"Device",0.64,color.white,0x0,__ALEFT)
        screen.print(440,102,"PlayStation Vita family",0.64,color.green,0x0,__ARIGHT)
        screen.print(30,126,"Firmware installed",0.64,color.white,0x0,__ALEFT)
        screen.print(440,126,firmware,0.68,color.green,0x0,__ARIGHT)
        screen.print(30,150,"System identifier",0.64,color.white,0x0,__ALEFT)
        screen.print(440,150,sysident and "Sysident plugin detected" or "Not exposed by ONElua",0.58,color.yellow,0x0,__ARIGHT)
        screen.print(30,174,"Model / serial",0.64,color.white,0x0,__ALEFT)
        screen.print(440,174,sysident and "View Settings > System Information" or "Not queried (privacy / API limit)",0.54,color.white,0x0,__ARIGHT)
        screen.print(30,197,"Unsafe Homebrew",0.64,color.white,0x0,__ALEFT)
        screen.print(440,197,"Status not exposed by current runtime",0.54,color.yellow,0x0,__ARIGHT)

        -- Exploit and CFW panel
        draw.fillrect(485,65,460,150,color.black:a(75))
        draw.rect(485,65,460,150,color.white:a(75))
        screen.print(500,75,"HENKAKU & ENSO STATUS",0.78,color.yellow,0x0,__ALEFT)
        hcc_checkbox(500,102,"Firmware installed",true,firmware)
        hcc_checkbox(500,126,"HENkaku enabled",true,"ACTIVE SESSION")
        hcc_checkbox(500,150,"Ensō installed",enso,enso and "BOOT CONFIG FOUND" or "NOT DETECTED")
        screen.print(500,178,"Environment",0.64,color.white,0x0,__ALEFT)
        local environment = enso and ("CFW "..firmware) or ("HENkaku session "..firmware)
        screen.print(925,178,environment,0.68,enso and color.green or color.yellow,0x0,__ARIGHT)
        screen.print(500,198,"Ensō path",0.52,color.white,0x0,__ALEFT)
        screen.print(925,198,enso_ur0 and "ur0:tai/boot_config.txt" or (enso_vs0 and "vs0:tai/boot_config.txt" or "No boot config found"),0.52,color.white,0x0,__ARIGHT)

        -- Storage panel
        draw.fillrect(15,225,930,130,color.black:a(75))
        draw.rect(15,225,930,130,color.white:a(75))
        screen.print(30,234,"STORAGE & MOUNT OVERVIEW",0.78,color.yellow,0x0,__ALEFT)
        local driver_name = driver.conflict and "CONFLICT — LOCKED" or (driver.storage and "StorageMgr" or (driver.yamt and "YAMT" or (driver.gamesd and "gamesd" or (driver.usbmc and "usbmc" or (driver.sdgamesd and "sdgamesd" or "No SD2Vita driver")))))
        screen.print(925,234,driver_name,0.62,driver.conflict and color.red or color.green,0x0,__ARIGHT)
        screen.print(38,260,"MOUNT",0.56,color.white,0x0,__ALEFT)
        screen.print(180,260,"PARTITION",0.56,color.white,0x0,__ALEFT)
        screen.print(560,260,"ASSIGNED SOURCE",0.56,color.white,0x0,__ALEFT)
        screen.print(925,260,"STATE",0.56,color.white,0x0,__ARIGHT)
        hcc_partition_line("ux0","Main storage",map.ux0,282)
        hcc_partition_line("uma0","Secondary storage",map.uma0,304)
        hcc_partition_line("imc0","Internal memory","System managed",326)

        -- Actions
        screen.print(25,368,"CONTROL CENTER ACTIONS",0.72,color.yellow,0x0,__ALEFT)
        local y = 390
        for i=scroll.ini,scroll.lim do
            if i == scroll.sel then
                draw.offsetgradrect(15,y-4,930,25,color.shine:a(70),color.shine:a(35),0x0,color.shine:a(8),18)
            end
            screen.print(30,y,actions[i].text,0.67,color.white,color.blue,__ALEFT)
            y += 27
        end
        screen.print(480,520,"UP/DOWN: SELECT   X: OPEN   O: BACK",0.58,color.white,color.blue,__ACENTER)
        screen.flip()

        if buttons.up or buttons.analogly < -60 then scroll:up() end
        if buttons.down or buttons.analogly > 60 then scroll:down() end
        if buttons.cancel then break end
        if buttons.accept then hcc_action(scroll.sel) end
        vol_mp3()
    end
end
