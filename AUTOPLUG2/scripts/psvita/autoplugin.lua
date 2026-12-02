--[[ 
	Autoinstall plugin

	Licensed by Creative Commons Attribution-ShareAlike 4.0
	http://creativecommons.org/licenses/by-sa/4.0/
	
	Dev: TheHeroeGAC
	Designed By Gdljjrod & DevDavisNunez.
	Collaborators: BaltazaR4 & Wzjk.
]]

day = tonumber(os.date("%d"))
month = tonumber(os.date("%m"))
snow = false
if (month == 12 and (day >= 20 and day <= 25)) then snow = true end

screenshots = "ux0:data/AUTOPLUGIN2/screenshots/"
files.mkdir(screenshots)

-- Exact duplicate and mutually-exclusive family guard.
local PLUGIN_EXCLUSIVE_GROUPS = {
 {"nonpdrm.skprx","nonpdrm_un.skprx"},
 {"ref00d.skprx","0syscall6.skprx"},
 {"psvshellplus_kernel.skprx","psvshell.skprx","psvshell_mod.skprx"},
 {"shellbat.suprx","shellsecbat.suprx"},
 {"vitacheat.skprx","vitacheat360.skprx"},
 {"nospsemudrm_kern.skprx","nospsemudrm_kern_mod.skprx"},
 {"nospsemudrm_user.suprx","nospsemudrm_user_mod.suprx"},
 {"udcd_uvc.skprx","udcd_uvc_oled_off.skprx","udcd_uvc_lcd_off.skprx","vitacam.skprx"},
 {"repad.skprx","ds3vita.skprx","ds4vita.skprx","ds34vita.skprx","vitacontrol.skprx"},
 {"padunlock.skprx","nolockscreen.suprx"},
 {"quickmenuplus.suprx","quickmenuminus.suprx"}
}
local function plugin_basename(path)
 if not path then return "" end
 return files.nopath(tostring(path):lower())
end
local function catalogue_preflight(obj)
 if obj.manual_install_only then
  os.dialog(tostring(obj.manual_install_note or "This entry requires manual installation. Follow the upstream guide and verify the target firmware/model before proceeding."),tostring(obj.name or "Manual installation required"))
  return false
 end
 local wanted_names={}
 local function check_path(path,expected_section)
  if not path then return true end
  local basename=plugin_basename(path)
  wanted_names[basename]=true
  for section,data in pairs(tai.gameid or {}) do
   for i=1,#(data.prx or {}) do
    if plugin_basename(data.prx[i].path)==basename and section~=expected_section then
     os.message("Duplicate plugin blocked: "..basename.." is already loaded in ["..section.."]; expected ["..tostring(expected_section).."].")
     return false
    end
   end
  end
  return true
 end
 if not check_path(obj.path,obj.section) then return false end
 if not check_path(obj.path2,obj.section2) then return false end
 if not check_path(obj.path3,obj.section3 or obj.section2) then return false end
 for i=1,#PLUGIN_EXCLUSIVE_GROUPS do
  local group=PLUGIN_EXCLUSIVE_GROUPS[i]; local selected
  for j=1,#group do if wanted_names[group[j]] then selected=group[j] end end
  if selected then
   for section,data in pairs(tai.gameid or {}) do
    for j=1,#(data.prx or {}) do
     local installed=plugin_basename(data.prx[j].path)
     for k=1,#group do
      if installed==group[k] and installed~=selected then
       os.message("Conflicting plugin blocked. "..selected.." cannot be installed while "..installed.." is active in ["..section.."]. Remove the existing variant first.")
       return false
      end
     end
    end
   end
  end
 end
 -- Per-entry conflict metadata is also enforced, not merely displayed.
 for i=1,#(obj.conflicts or {}) do
  local conflict=plugin_basename(obj.conflicts[i])
  for section,data in pairs(tai.gameid or {}) do
   for j=1,#(data.prx or {}) do
    if plugin_basename(data.prx[j].path)==conflict then
     os.message("Conflicting plugin blocked: "..conflict.." is active in ["..section.."]. Remove it before installing "..tostring(obj.name)..".")
     return false
    end
   end
  end
 end
 -- Optional add-ons must not be installed until their declared base modules are active.
 for i=1,#(obj.requires or {}) do
  local required=plugin_basename(obj.requires[i])
  local found=false
  for section,data in pairs(tai.gameid or {}) do
   for j=1,#(data.prx or {}) do
    if plugin_basename(data.prx[j].path)==required then found=true end
   end
  end
  if not found then
   os.message(tostring(obj.name).." requires "..required.." to be installed first. No download or tai config changes were made.")
   return false
  end
 end
 return true
end


local function stage_remote_plugin_payloads(obj)
 local download_dir = "ux0:data/AUTOPLUGIN2/plugin_downloads/"
 local staged = {}
 local items = {
  {path=obj.path,url=obj.remote_url,size=obj.remote_size,sha256=obj.remote_sha256},
  {path=obj.path2,url=obj.remote_url2,size=obj.remote_size2,sha256=obj.remote_sha256_2},
  {path=obj.path3,url=obj.remote_url3,size=obj.remote_size3,sha256=obj.remote_sha256_3}
 }
 local needed = false
 for i=1,#items do if items[i].path and items[i].url then needed = true end end
 if not needed then return staged end
 files.mkdir(download_dir)
 for i=1,#items do
  local item=items[i]
  if item.path and item.url then
   local destination=download_dir..files.nopath(item.path)
   files.delete(destination)
   local response=http.download(item.url,destination)
   local status=response and response.headers and tonumber(response.headers.status_code) or 0
   if status~=200 or not files.exists(destination) then
    files.delete(download_dir)
    os.message("Plugin download failed: "..files.nopath(item.path).." (HTTP "..tostring(status).."). No tai config changes were made.")
    return nil
   end
   if item.size and files.size and files.size(destination)~=item.size then
    files.delete(download_dir)
    os.message("Plugin download rejected: "..files.nopath(item.path).." has an unexpected file size. No tai config changes were made.")
    return nil
   end
   if item.sha256 and files.sha256 then
    local digest=files.sha256(destination)
    if not digest or string.lower(tostring(digest))~=string.lower(item.sha256) then
     files.delete(download_dir)
     os.message("Plugin download rejected: "..files.nopath(item.path).." failed SHA-256 verification. No tai config changes were made.")
     return nil
    end
   elseif item.sha256 then
    os.dialog("The upstream release publishes a SHA-256 digest, but this ONElua build has no SHA-256 helper. HTTPS and package-size checks will be used; cryptographic verification is unavailable on this device.","Package verification")
   end
   staged[item.path]=destination
  end
 end
 return staged
end

function plugins_installation(obj)
 -- Reject malformed catalogue records before touching taiHEN configuration.
 if type(obj) ~= "table" then
  os.message("Installation cancelled: invalid plugin catalogue entry.")
  return
 end
 if type(obj.path) ~= "string" or obj.path == "" then
  os.message("Installation cancelled: this catalogue entry has no valid plugin filename.")
  return
 end
 if type(obj.section) ~= "string" or obj.section == "" then
  os.message("Installation cancelled: this catalogue entry has no valid taiHEN section.")
  return
 end
 if obj.path2 and (type(obj.path2) ~= "string" or obj.path2 == "") then
  os.message("Installation cancelled: invalid secondary plugin filename.")
  return
 end
 if obj.path3 and (type(obj.path3) ~= "string" or obj.path3 == "") then
  os.message("Installation cancelled: invalid third plugin filename.")
  return
 end
 if obj.section2 and not obj.path2 then
  os.message("Installation cancelled: a secondary taiHEN section has no matching plugin file.")
  return
 end
 if obj.section3 and not (obj.path3 or obj.path2) then
  os.message("Installation cancelled: the third taiHEN section has no matching plugin file.")
  return
 end
 if not catalogue_preflight(obj) then return end
 if obj.firmware_only and __VERSION~=obj.firmware_only then
  os.message(tostring(obj.name).." supports only firmware "..tostring(obj.firmware_only)..". Your firmware is "..tostring(__VERSION)..".")
  return
 end
 local current_firmware=tonumber(__VERSION)
 if obj.firmware_min and (not current_firmware or current_firmware<tonumber(obj.firmware_min)) then
  os.message(tostring(obj.name).." requires firmware "..tostring(obj.firmware_min).." or newer.")
  return
 end
 if obj.firmware_max and (not current_firmware or current_firmware>tonumber(obj.firmware_max)) then
  os.message(tostring(obj.name).." supports firmware up to "..tostring(obj.firmware_max)..".")
  return
 end
 local staged_payloads=stage_remote_plugin_payloads(obj)
 if staged_payloads==nil then return end
 local function plugin_source(path)
  return (staged_payloads and staged_payloads[path]) or (path_plugins..path)
 end

	if obj.path:find(string.lower("udcd_uvc"),1,true) and hw.model() == "PlayStation TV" then os.message(LANGUAGE["INSTALLP_WARNING_UDCD"])
	elseif obj.path == "custom_warning.suprx" and ( __VERSION == "3.67" or __VERSION == "3.68" or __VERSION == "3.73") then os.message(LANGUAGE["INSTALLP_CWARNING_360_365"])
	elseif obj.path == "reVita.skprx" and ( __VERSION == "3.67" or __VERSION == "3.68" or __VERSION == "3.73") then os.message(LANGUAGE["INSTALLP_CWARNING_360_365"])
	elseif obj.path == "pspemu-colour-crunch.skprx" and hw.model() != "Vita Slim" then os.message(LANGUAGE["INSTALLP_LCDCOLOURSPACECHANGE"])
	elseif obj.path == "PSVshellPlus_Kernel.skprx" and ( __VERSION != "3.60" and __VERSION != "3.65") then os.message(LANGUAGE["INSTALLP_CWARNING_360_365"])
	elseif obj.path == "AutoBoot.suprx" and tai.find("main","ux0:data/VITADB/vdb_daemon.suprx") then os.message(LANGUAGE["INSTALLP_WARNING_AUTOBOOT"])
	elseif obj.hw and hw.model() != obj.hw then os.message(LANGUAGE["INSTALLP_WARNING_VITATV"])
	else

		--Aqui checaremos posibles conflictos de plugins
		if obj.path == "sharpscale.skprx" and not tai.check("!AKRK00005") then
			tai.putBeforeSection("ALL","*!AKRK00005","")

		elseif obj.path == "vsh.suprx" and not tai.check("!PSPEMUCFW") then
			tai.putBeforeSection("ALL","*!PSPEMUCFW","")

		elseif obj.path == "hide-autoplugin.suprx" then
			if not tai.check("!1MENUVITA") and game.exists("1MENUVITA") then
				tai.putBeforeSection("ALL","*!1MENUVITA","")
			end
			if not tai.check("!1VITASHELL") and game.exists("VITASHELL") then
				tai.putBeforeSection("ALL","*!VITASHELL","")
			end
		--Ds4Touch
		elseif obj.path == "ds4touch.skprx" then
			tai.del("ALL",  "ds4touch.suprx")

		-- Sysident
		elseif obj.path == "sysident.suprx" then
			tai.put("KERNEL", path_tai.."sysident.skprx")
			files.copy(path_plugins.."sysident.skprx", path_tai)
			change = true

		-- QuickMenuPlus
		elseif obj.path == "quickmenuplus.suprx" then
			tai.del("main", "quick_power.suprx")
			tai.del("main", "quick_volume.suprx")
			tai.del("KERNEL", "rapidmenu.skprx")

		-- psp2wpp (wave)
		elseif obj.path == "psp2wpp.suprx" then
			if not files.exists("ux0:data/waveparam.bin") then
				files.copy(path_plugins.."waveparam.bin",obj.configpath)
			end

		-- QuickMenuReborn
		elseif obj.path == "QuickMenuReborn.suprx" then
			files.delete("ux0:QuickMenuReborn/")
			files.copy(path_plugins.."qmr_plugin.rco", "ur0:QuickMenuReborn/")

		--Checking plugin Batt (only 1 of them)
		elseif obj.path == "shellbat.suprx" then
			tai.del("main", "shellsecbat.suprx")
		elseif obj.path == "shellsecbat.suprx" then
			tai.del("main", "shellbat.suprx")

		elseif obj.path == "EmergencyMount.skprx" then
			if not files.exists("ur0:tai/EmergencyMount.bmp") then
				http.download(string.format("https://raw.githubusercontent.com/%s/%s/master/%s/resources/plugins/%s", APP_REPO, APP_PROJECT, APP_FOLDER, "EmergencyMount.bmp"), "ur0:tai/EmergencyMount.bmp")
			end
			
		elseif obj.path == "HonRipper.suprx" then
			files.mkdir("ux0:HonRipper")

		-- Repatch
		elseif obj.path:find(string.lower("repatch"),1,true) then
			tai.del("KERNEL", "repatch.skprx")
			tai.del("KERNEL", "repatch_4.skprx")
			tai.del("KERNEL", "repatch_ex.skprx")
		-- Nonpdrm
		elseif obj.path:find(string.lower("nonpdrm"),1,true) then
			tai.del("KERNEL", "nonpdrm.skprx")
			tai.del("KERNEL", "nonpdrm_un.skprx")
		--Refood or syscall
		elseif obj.path == "reF00D.skprx" then
			tai.del("KERNEL", "0syscall6.skprx")
		elseif obj.path == "0syscall6.skprx" then
			tai.del("KERNEL", "reF00D.skprx")
		--NopspemuDrm
		elseif obj.path == "NoPspEmuDrm_kern.skprx" then
			tai.del("KERNEL","NoPspEmuDrm_kern_mod.skprx")
			tai.del("ALL","NoPspEmuDrm_user_mod.suprx")
		elseif obj.path == "NoPspEmuDrm_kern_mod.skprx" then
			tai.del("KERNEL","NoPspEmuDrm_kern.skprx")
			tai.del("ALL","NoPspEmuDrm_user.suprx")
		--restorepsmdev (replaces MakePsmGreatAgain)
		elseif obj.path == "restorepsmdev.suprx" then
			tai.del("PCSI00007","MakePsmGreatAgain.suprx")
			tai.del("PCSI00009","MakePsmGreatAgain.suprx")
		--Psvshell
		elseif obj.path == "PSVshell.skprx" then
			tai.del("KERNEL", "PSVshell_mod.skprx")
		elseif obj.path == "PSVshell_mod.skprx" then
			tai.del("KERNEL", "PSVshell.skprx")

		--Vitacheat
		elseif obj.path:find(string.lower("vitacheat"),1,true) then
			tai.del("KERNEL", "vitacheat360.skprx")
			tai.del("KERNEL", "vitacheat.skprx")

		--udcd
		elseif obj.path:find(string.lower("udcd_uvc"),1,true) or obj.path:find(string.lower("vitapad.skprx"),1,true) then
			--os.message("delete udcds")
			tai.del("KERNEL", "udcd_uvc.skprx")
			tai.del("KERNEL", "udcd_uvc_oled_off.skprx")
			tai.del("KERNEL", "udcd_uvc_lcd_off.skprx")
		end

		--Aqui vamos a hacer que los vpks se descarguen y se instalen
		if obj.down then
			download_install(obj.down,obj.name_vpk)
		end

		if obj.vpk then
			__file = files.nopath(obj.vpk)
			os.message(__file.." "..LANGUAGE["INSTALLP_QUESTION_VPK"],0)
			local path2vpk = "ux0:data/AUTOPLUGIN2/vpks/"..__file
			--os.message(obj.vpk)--autoplugin2/raw/master/vpks/...vpk
			local res = http.download(obj.vpk, path2vpk)
			if res.headers and res.headers.status_code == 200 and files.exists(path2vpk) then
				game.install("ux0:data/AUTOPLUGIN2/vpks/"..__file,false)
			else
				os.message(LANGUAGE["INSTALLP_NO_VPK"])
			end
		end


		if obj.path == "alienhook.suprx" then
			if game.exists("PCSE00445") then obj.section = "PCSE00445"
			elseif game.exists("PCSB00561") then obj.section = "PCSB00561"
			end
		elseif obj.path == "vitastick.skprx" then
			__file = "vitastick.vpk"
			game.install("resources/plugins/vitastick.vpk",false)
		elseif obj.path == "ModalVol.suprx" then
			__file = "VolumeControl.vpk"
			game.install("resources/plugins/VolumeControl.vpk",false)
		elseif obj.path == "monaural.skprx" then
			__file = "MonauralConfig.vpk"
			game.install("resources/plugins/MonauralConfig.vpk",false)
		elseif obj.path == "pspemu-colour-crunch.skprx" then
			__file = "lcd-colour-crunch.vpk"
			game.install("resources/plugins/lcd-colour-crunch.vpk",false)
		elseif obj.path == "vitabright.skprx" then
			files.delete("tmp")
			if back2 then back2:blit(0,0) end
				message_wait()
			os.delay(250)

			local onNetGetFileOld = onNetGetFile
			onNetGetFile = nil
			http.download("https://github.com/devnoname120/vitabright-lut-editor","tmp")
			onNetGetFile = onNetGetFileOld
			if files.exists("tmp") then
				local objh = html.parsefile("tmp")
				if objh then

					local links = objh:findall(html.TAG_A)
					if links then
						--os.message("Links "..#links)
						for i=1,#links do
							if links[i].href then
								if links[i].href:find("releases/tag/",1,true) then
									--os.message(links[i].href)
									__file = "Vitabrightluteditor "..files.nopath(links[i].href)
									http.download("https://github.com/devnoname120/vitabright-lut-editor/releases/download/"..files.nopath(links[i].href).."/vitabright-lut-editor-1.1.vpk","ux0:data/AUTOPLUGIN2/vpks/vitabrightluteditor.vpk")
									if files.exists("ux0:data/AUTOPLUGIN2/vitabrightluteditor.vpk") then
										game.install("ux0:data/AUTOPLUGIN2/vpks/vitabrightluteditor.vpk",false)
										break
									end
								end
							end
						end
					else
						os.message(LANGUAGE["LANG_ONLINE_FAIL_CONEXION"])
					end
				else
					os.message(LANGUAGE["UPDATE_WIFI_IS_ON"])
				end
			else
				os.message(LANGUAGE["UPDATE_WIFI_IS_ON"])
			end

		elseif obj.path == "VitaGrafix.suprx" then
			if back2 then back2:blit(0,0) end
				message_wait()
			os.delay(250)

			files.copy(path_plugins.."vitagrafix/patch/", "ux0:data/VitaGrafix/")

			local onNetGetFileOld = onNetGetFile
			onNetGetFile = nil
				http.download("https://raw.githubusercontent.com/Electry/VitaGrafixPatchlist/master/patchlist.txt", "ux0:data/VitaGrafix/patchlist.txt")
			onNetGetFile = onNetGetFileOld
			
			download_install("https://github.com/Kirezar/VitaGrafixConfigurator/releases/latest/","VitaGrafixConfigurator.vpk")

		end

		--Clean
		files.delete("tmp")
		files.delete("ux0:data/AUTOPLUGIN2/vpks/")
		files.delete("ux0:data/AUTOPLUGIN2/plugin_downloads/")
		__file = ""

		--Delete plugins Specials
		if obj.tai_del1 and obj.section_del1 then
			--os.message("section1: "..obj.section_del1.."\n".."plugin1: "..obj.tai_del1)
			tai.del(obj.section_del1, obj.tai_del1)
			if obj.section_del1:upper() == "MAIN" or obj.section_del1:upper() == "KERNEL" then change = true end
		end
		if obj.tai_del2 and obj.section_del2 then
			--os.message("section2: "..obj.section_del2.."\n".."plugin2: "..obj.tai_del2)
			tai.del(obj.section_del2, obj.tai_del2)
			if obj.section_del2:upper() == "MAIN" or obj.section_del2:upper() == "KERNEL" then change = true end
		end

		--path_plugins = "resources/plugins/"
        --path_tai = "ur0:tai/"

		--Copy Especial Config for the plugin
		if obj.config and not obj.configpath then files.copy(path_plugins..obj.config, path_tai) end
		if obj.config and obj.configpath then
			if files.ext(obj.config):upper() == "ZIP" then
				files.extract(path_plugins..obj.config,obj.configpath)
			else
				files.copy(path_plugins..obj.config, obj.configpath)
			end
		end
		if obj.config2 and obj.configpath2 then files.copy(path_plugins..obj.config2, obj.configpath2) end

		--Insert plugin to Config
		local pathline_in_config = path_tai..obj.path

		if obj.path == "adrenaline_kernel.skprx" then pathline_in_config = "ux0:app/PSPEMUCFW/sce_module/adrenaline_kernel.skprx" end

		--Aqui colocamos el plugin seleccionado al config tai
		local plugin_name = obj.name
		local plugin_path = obj.path

		local is_udcd_plugin = obj.path and obj.path:find("udcd_uvc_",1,true) ~= nil
		if is_udcd_plugin then
			if hw.model() == "Vita Fat" then
				tai.put(obj.section, path_tai.."udcd_uvc_oled_off.skprx")
				plugin_name = "udcd_uvc_oled"
				plugin_path = "udcd_uvc_oled_off.skprx"
			else
				tai.put(obj.section, path_tai.."udcd_uvc_lcd_off.skprx")
				plugin_name = "udcd_uvc_lcd"
				plugin_path = "udcd_uvc_lcd_off.skprx"
			end
		end

		-- Keep the load-order branch separate from the model-specific UDCD branch.
		-- This avoids a deeply nested outer if/else in the ONElua runtime parser.
		if not is_udcd_plugin then
			if obj.order_after and not tai.find(obj.section,plugin_path) then
				local after_index = tai.find(obj.section,obj.order_after)
				if after_index and tai.gameid[obj.section] and tai.gameid[obj.section].prx[after_index] then
					local insert_line = tai.gameid[obj.section].prx[after_index].line + 1
					table.insert(tai.raw,insert_line,pathline_in_config)
					tai.parse()
				else
					tai.put(obj.section,pathline_in_config)
				end
			elseif obj.order_before and not tai.find(obj.section,plugin_path) then
				local before_index = tai.find(obj.section,obj.order_before)
				if before_index and tai.gameid[obj.section] and tai.gameid[obj.section].prx[before_index] then
					local insert_line = tai.gameid[obj.section].prx[before_index].line
					table.insert(tai.raw,insert_line,pathline_in_config)
					tai.parse()
				else
					tai.put(obj.section,pathline_in_config)
				end
			else
				tai.put(obj.section,pathline_in_config)
			end
		end

		
		--Copy plugin to tai folder
		files.copy(plugin_source(plugin_path), path_tai)

		--Copy Extra Plugin (section2 & Path2)
		if obj.path2 then files.copy(plugin_source(obj.path2), path_tai) end
		-- A secondary section is valid only when a secondary plugin path exists.
		-- Guard both fields: malformed catalogue entries must not concatenate nil.
		if obj.section2 and obj.path2 then tai.put(obj.section2, path_tai..obj.path2) end
		--path3 also loaded in a third section (section3), e.g. a plugin's Settings page in NPXS10015
		if obj.path3 then files.copy(plugin_source(obj.path3), path_tai) end
		if obj.section3 then
			if obj.path3 then
				tai.put(obj.section3, path_tai..obj.path3)
			elseif obj.path2 then
				-- section3 reuses path2 (e.g. turbo storage)
				tai.put(obj.section3, path_tai..obj.path2)
			end
		end

		--Extra
		if obj.path == "vsh.suprx" then files.delete("ur0:/data:/vsh/")

		elseif obj.path == "custom_boot_splash.skprx" and not files.exists("ur0:tai/boot_splash.bin") then--Custom Boot Splash
			local henkaku = image.load("imgs/boot_splash.png")
			if henkaku then img2splashbin(henkaku,false) end

		elseif obj.path == "vitacheat.skprx" then		--Vitacheat 3.65

			files.extract("resources/plugins/vitacheat.zip","ux0:")
			files.delete("ux0:vitacheat/font/font.dat")--delete old font
			files.extract("ux0:data/AUTOPLUGIN2/font365.zip","ux0:vitacheat/font/")--reinstall font
			files.copy("resources/plugins/vitacheat365/vitacheat.suprx","ux0:vitacheat/")

		elseif obj.path == "vitacheat360.skprx" then	--Vitacheat 3.60

			files.delete("ux0:vitacheat/font/font.dat")
			files.extract("resources/plugins/vitacheat.zip","ux0:")
			files.copy("resources/plugins/vitacheat360/vitacheat.suprx","ux0:vitacheat/")

		elseif obj.path == "AutoBoot.suprx" and not files.exists("ux0:data/AutoBoot/boot.cfg") then--AutoBoot
			files.extract("resources/plugins/AutoBoot.zip","ux0:")
		elseif obj.path == "ps4linkcontrols.suprx" and not files.exists("ux0:ps4linkcontrols.txt") then--ps4linkcontrols
			files.extract("resources/plugins/ps4linkcontrols.zip","ux0:")
			-- reVita.skprx
		elseif obj.path == "reVita.skprx" then
			if os.message(LANGUAGE["INSTALLP_DESC_REVITA_GYRO"].."\n",1) == 1 then
				files.copy(path_plugins.."reVitaMotion.suprx", path_tai)
				tai.put("main",  path_tai.."reVitaMotion.suprx")
				change = true
			end
		elseif string.find(obj.name, "QuickLauncher", 1, true) then
			if not files.exists("ux0:data/quicklauncher.txt") then
				files.copy(path_plugins.."quicklauncher.txt", "ux0:data/")
			end
		elseif string.find(obj.name, "DolceWiFi", 1, true) then
			if not files.exists("ur0:data/wifi.png") then
				files.copy(path_plugins.."wifi.png", "ur0:/data/")
			end
			--fruitpeel.suprx
		elseif obj.path == "fruitpeel.suprx" then
			if not files.exists("ur0:/data/fruitpeel.png") then
				files.copy("imgs/fruitpeel.png","ur0:/data/")
			end
		end

		if obj.section2 and obj.section2:upper() == "KERNEL" then change = true	end
		if obj.section:upper() == "MAIN" or obj.section:upper() == "KERNEL" then change = true else	ReloadConfig = true	end

		if back2 then back2:blit(0,0) end
			message_wait(plugin_name.."\n\n"..LANGUAGE["STRING_INSTALLED"])
		os.delay(2000)

	end

end

-- Catalogue classification and installation destination helpers.
local CATALOG_CATEGORIES = {
 "System & Compatibility","Storage & Filesystem","Performance & CPU",
 "Graphics & Display","Audio","Bluetooth & Controllers","Input & Accessibility",
 "Network & Wi-Fi","USB & Streaming","LiveArea & Shell","Quick Menu & Overlays",
 "Cheats & Game Mods","Game-specific Patches","Screenshots & Monitoring","PSP & Adrenaline","Tools & Utilities"
}
local function catalogue_category(obj)
 if obj.category then return obj.category end
 local v=((obj.name or "").." "..(obj.path or "").." "..(obj.path2 or "")):lower()
 if v:find("adrenaline") or v:find("pspemu") or v:find("psp") or v:find("vitacheat") then return "PSP & Adrenaline" end
 if v:find("usb") or v:find("udcd") or v:find("vitastick") or v:find("stream") or v:find("capture") then return "USB & Streaming" end
 if v:find("wifi") or v:find("wlan") or v:find("network") or v:find("itls") or v:find("tls") then return "Network & Wi-Fi" end
 if v:find("ds3") or v:find("ds4") or v:find("controller") or v:find("viimote") or v:find("vitapad") then return "Bluetooth & Controllers" end
 if v:find("quickmenu") or v:find("quick menu") or v:find("quick_power") or v:find("quick_volume") or v:find("overlay") or v:find("vsh.suprx") then return "Quick Menu & Overlays" end
 if v:find("vitagrafix") or v:find("sharpscale") or v:find("resolution") or v:find("display") or v:find("colour") or v:find("color") or v:find("noled") then return "Graphics & Display" end
 if v:find("cpu") or v:find("power") or v:find("lolita") or v:find("psvshell") or v:find("overclock") then return "Performance & CPU" end
 if v:find("audio") or v:find("volume") or v:find("monaural") or v:find("avls") or v:find("sound") then return "Audio" end
 if v:find("cheat") or v:find("patch") or v:find("repatch") or v:find("mod") then return "Cheats & Game Mods" end
 if v:find("screenshot") or v:find("screenrec") or v:find("monitor") or v:find("debug") then return "Screenshots & Monitoring" end
 if v:find("storage") or v:find("yamt") or v:find("storagemgr") or v:find("usbmc") or v:find("iostaging") or v:find("mount") then return "Storage & Filesystem" end
 if v:find("livearea") or v:find("shell") or v:find("autoboot") or v:find("boot") then return "LiveArea & Shell" end
 if v:find("input") or v:find("analog") or v:find("remap") or v:find("stick") or v:find("touch") then return "Input & Accessibility" end
 if v:find("syscall") or v:find("henkaku") or v:find("nonpdrm") or v:find("drm") or v:find("enso") then return "System & Compatibility" end
 return "Tools & Utilities"
end
local function catalogue_destination(obj)
 local out={}
 local function add(v) if v and v~="" then out[#out+1]=v end end
 if obj.path=="adrenaline_kernel.skprx" then add("ux0:app/PSPEMUCFW/sce_module/adrenaline_kernel.skprx")
 elseif obj.path and obj.path:find("udcd_uvc_",1,true) then add("ur0:tai/udcd_uvc_[oled|lcd]_off.skprx (model-selected)")
 else add((path_tai or "ur0:tai/")..(obj.path or "")) end
 if obj.path2 then add((path_tai or "ur0:tai/")..obj.path2) end
 if obj.path3 then add((path_tai or "ur0:tai/")..obj.path3) end
 if obj.config then add((obj.configpath or path_tai or "ur0:tai/")..obj.config) end
 if obj.config2 then add((obj.configpath2 or path_tai or "ur0:tai/")..obj.config2) end
 return table.concat(out," | ")
end

function autoplugin()

	local tb_cop_all = {}
	update_translations(plugins, tb_cop_all)

	for k = #tb_cop_all,1,-1 do
		if tb_cop_all[k].path == "adrenaline_kernel.skprx" and not files.exists("ux0:app/PSPEMUCFW") then
			table.remove(tb_cop_all,k)
		end
		if tb_cop_all[k].REMOVE then
			table.remove(tb_cop_all,k)
		end
	end

	-- Search and category filters. Legacy entries are explicit metadata only.
	for i=1,#tb_cop_all do
		tb_cop_all[i].catalogue_category = catalogue_category(tb_cop_all[i])
		tb_cop_all[i].catalogue_destination = catalogue_destination(tb_cop_all[i])
		local version_text = string.lower(tostring(tb_cop_all[i].v or ""))
		tb_cop_all[i].catalogue_experimental = tb_cop_all[i].experimental == true or version_text:find("beta",1,true) ~= nil or version_text:find("experimental",1,true) ~= nil or version_text:find("alpha",1,true) ~= nil
	end
	local __SEARCH_QUERY = ""
	local __CATEGORY_INDEX = 1
	local __CATEGORY_FILTERS = {"All"}
	for i=1,#CATALOG_CATEGORIES do __CATEGORY_FILTERS[#__CATEGORY_FILTERS+1] = CATALOG_CATEGORIES[i] end
	__CATEGORY_FILTERS[#__CATEGORY_FILTERS+1] = "Legacy"
	local __SHOWING_FILTERED = false
	local __REBUILD_LIST = function()
		local filtered = {}
		local q = string.lower(__SEARCH_QUERY)
		local selected = __CATEGORY_FILTERS[__CATEGORY_INDEX]
		for k=1,#tb_cop_all do
			local p = tb_cop_all[k]
			local legacy = p.status == "legacy" or p.legacy == true
			local category_ok = selected == "All" or (selected == "Legacy" and legacy) or (not legacy and p.catalogue_category == selected)
			local search_ok = q == "" or string.lower((p.name or "").." "..(p.path or "")):find(q,1,true) ~= nil
			if category_ok and search_ok then filtered[#filtered+1] = p end
		end
		__SHOWING_FILTERED = __SEARCH_QUERY ~= "" or selected ~= "All"
		return filtered
	end
	local tb_cop = __REBUILD_LIST()
	local limit = 9
	local scr = newScroll(tb_cop,limit)
	local xscr1 = 10
	scr.ini,scr.sel = 1,1
	if #tb_cop < limit then scr.lim = #tb_cop end

	while true do
		buttons.read()
		if change or ReloadConfig then buttons.homepopup(0) else buttons.homepopup(1) end

		if back2 then back2:blit(0,0) end
		if snow then stars.render() end
		wave:blit(0.7,50)

		screen.print(10,15,LANGUAGE["LIST_PLUGINS"].." "..#tb_cop.."  < "..__CATEGORY_FILTERS[__CATEGORY_INDEX].." >",1,color.white)
		screen.print(480,38,"L: Search   R: Clear search   LEFT/RIGHT: Categories",0.8,color.yellow,color.blue,__ACENTER)
		if __SEARCH_QUERY ~= "" then screen.print(500,15,"["..__SEARCH_QUERY.."]",1,color.yellow,0x0,__ACENTER) end

		--Partition
		draw.fillrect(860,0,100,47, color.green:a(90))
		screen.print(930, 14, "ur0:", 1, color.white, color.blue, __ARIGHT)

		--List of Plugins
		local y = 62
		for i=scr.ini,scr.lim do

			if i == scr.sel then draw.offsetgradrect(3,y-9,944,33,color.shine:a(75),color.shine:a(135),0x0,0x0,21) end

			tb_cop[i].len = screen.print(40,y, tb_cop[i].name, 1.0,color.white,color.blue:a(175),__ALEFT)
			local markers = {}
			if tb_cop[i].companion_vpk or tb_cop[i].vpk or tb_cop[i].down or tb_cop[i].companion_vpk_asset then markers[#markers+1] = "VPK" end
			if tb_cop[i].config or tb_cop[i].settings_file or tb_cop[i].settings_file2 or tb_cop[i].data_path or tb_cop[i].data_paths or tb_cop[i].configpath or tb_cop[i].dl then markers[#markers+1] = "DATA" end
			if tb_cop[i].update_available or tb_cop[i].upstream_version then markers[#markers+1] = "UPDATE" end
			local marker_text = table.concat(markers,"  |  ")
			if marker_text ~= "" then screen.print(900,y+16,marker_text,0.54,(tb_cop[i].update_available or tb_cop[i].upstream_version) and color.orange or color.yellow,color.blue,__ARIGHT) end
			if tb_cop[i].catalogue_category then screen.print(45,y+16,tb_cop[i].catalogue_category,0.54,color.green,color.blue,__ALEFT) end
			if tb_cop[i].catalogue_experimental then
				screen.print(900,y,"[EXPERIMENTAL]",0.72,color.orange,color.blue,__ARIGHT)
			elseif tb_cop[i].legacy == true then
				screen.print(900,y,"[LEGACY]",0.72,color.orange,color.blue,__ARIGHT)
			elseif tb_cop[i].upstream_version then
				screen.print(900,y,"[UPDATE "..tostring(tb_cop[i].upstream_version).."]",0.72,color.orange,color.blue,__ARIGHT)
			end

			idx = tai.find(tb_cop[i].section,tb_cop[i].path)

			if idx != nil then

				tb_cop[i].path_prx = tai.gameid[ tb_cop[i].section ].prx[idx].path

				if tb_cop[i].path == "QuickMenuReborn.suprx" and tb_cop[i].configpath then
					if files.exists(tai.gameid[ tb_cop[i].section ].prx[idx].path) and files.exists(tb_cop[i].configpath..tb_cop[i].config) then
						if dotg then dotg:blit(924,y-1) else draw.fillrect(924,y-2,21,21,color.green:a(205)) end
					elseif files.exists(tb_cop[i].path_prx) and not files.exists(tb_cop[i].configpath..tb_cop[i].config) then
						if tb_cop[i].v then
							screen.print(50 + tb_cop[i].len,y, tb_cop[i].v, 1.0,color.white,color.blue:a(175),__ALEFT)
						end
					else
						if doty then doty:blit(924,y-1) else draw.fillrect(924,y-2,21,21,color.yellow:a(205)) end
					end

				else
					if files.exists(tb_cop[i].path_prx) then
						if dotg then dotg:blit(924,y-1) else draw.fillrect(924,y-2,21,21,color.green:a(205)) end
					else
						if doty then doty:blit(924,y-1) else draw.fillrect(924,y-2,21,21,color.yellow:a(205)) end
					end
				end

			else
				if tb_cop[i].catalogue_only and files.exists((path_tai or "ur0:tai/")..(tb_cop[i].path or "")) then
					tb_cop[i].path_prx = (path_tai or "ur0:tai/")..tb_cop[i].path
					if dotg then dotg:blit(924,y-1) else draw.fillrect(924,y-2,21,21,color.green:a(205)) end
				end
				if tb_cop[i].v then
					screen.print(50 + tb_cop[i].len,y, tb_cop[i].v, 1.0,color.white,color.blue:a(175),__ALEFT)
				end
			end

			if tb_cop[i].path2 == "kuio.skprx" or tb_cop[i].path2 == "ioplus.skprx" then
				screen.print(895,y, " ("..tb_cop[i].path2.." )", 1.0,color.yellow,color.blue,__ARIGHT)
			end

			y+=36
		end

		---- Draw Scroll Bar
		local ybar,hbar = 60, (limit*36)
		draw.fillrect(950,ybar-2,8,hbar,color.shine)
		if scr.maxim > 1 then
			local pos_height = math.max(hbar/scr.maxim, limit)
			draw.fillrect(950, ybar-2 + ((hbar-pos_height)/(scr.maxim-1))*(scr.sel-1), 8, pos_height, color.new(0,255,0))
		end

		if scr.maxim > 0 and tb_cop[scr.sel] then

			if tb_cop[scr.sel].desc then
				if screen.textwidth(tb_cop[scr.sel].desc) > 925 then
					xscr1 = screen.print(xscr1, 405, tb_cop[scr.sel].desc,1,color.green, 0x0,__SLEFT,935)
				else
					screen.print(480, 405, tb_cop[scr.sel].desc,1,color.green, 0x0,__ACENTER)
				end
			end

			local load_sections = tb_cop[scr.sel].section or ""
			if tb_cop[scr.sel].section2 then load_sections = load_sections.." + "..tb_cop[scr.sel].section2 end
			if tb_cop[scr.sel].section3 then load_sections = load_sections.." + "..tb_cop[scr.sel].section3 end
			if load_sections ~= "" then screen.print(950,435,"Load section(s): "..load_sections,0.9,color.yellow,0x0,__ARIGHT) end
			if tb_cop[scr.sel].catalogue_category then screen.print(950,457,"Category: "..tb_cop[scr.sel].catalogue_category,0.9,color.green,0x0,__ARIGHT) end
			if tb_cop[scr.sel].catalogue_destination then screen.print(950,479,"Destination: "..tb_cop[scr.sel].catalogue_destination,0.78,color.yellow,0x0,__ARIGHT) end
			if tb_cop[scr.sel].legacy == true then screen.print(950,500,"LEGACY - "..tostring(tb_cop[scr.sel].legacy_warning or "Obsolete; compatibility is not guaranteed."),0.78,color.orange,0x0,__ARIGHT) end
		end

		-- Search hint
		
		if buttonskey then buttonskey:blitsprite(10,495,scancel) end
		screen.print(45,498,LANGUAGE["STRING_BACK"],1,color.white,color.black, __ALEFT)

		if buttonskey3 then buttonskey3:blitsprite(10,520,1) end
		screen.print(45,525,LANGUAGE["STRING_CLOSE"],1,color.white,color.blue, __ALEFT)

		screen.flip()

		--------------------------	Controls	--------------------------

		if buttons.cancel then
			os.delay(100)
			return
		end

		--Exit
		if buttons.start then
			exit_bye_bye()
		end

		vol_mp3()

		-- Search: L opens OSK
		if buttons.released.l then
			local query = osk.init(LANGUAGE["SEARCH_PLUGIN_OSK_TITLE"], __SEARCH_QUERY)
			if query then
				__SEARCH_QUERY = query
				tb_cop = __REBUILD_LIST()
				scr = newScroll(tb_cop, limit)
				scr.ini, scr.sel = 1, 1
				if #tb_cop < limit then scr.lim = #tb_cop end
				xscr1 = 10
			end
		end

		-- Clear search: R
		if buttons.released.r and __SHOWING_FILTERED then
			__SEARCH_QUERY = ""
			tb_cop = __REBUILD_LIST()
			scr = newScroll(tb_cop, limit)
			scr.ini, scr.sel = 1, 1
			if #tb_cop < limit then scr.lim = #tb_cop end
			xscr1 = 10
		end
		if buttons.released.left or buttons.released.right then
			if buttons.released.right then __CATEGORY_INDEX += 1 else __CATEGORY_INDEX -= 1 end
			if __CATEGORY_INDEX > #__CATEGORY_FILTERS then __CATEGORY_INDEX = 1 end
			if __CATEGORY_INDEX < 1 then __CATEGORY_INDEX = #__CATEGORY_FILTERS end
			tb_cop = __REBUILD_LIST()
			scr = newScroll(tb_cop,limit)
			scr.ini,scr.sel = 1,1
			if #tb_cop < limit then scr.lim = #tb_cop end
			xscr1 = 10
		end

		if scr.maxim > 0 then

			if buttons.left or buttons.right then xscr1 = 10 end

			if buttons.up or buttons.analogly < -60 then
				if scr:up() then xscr1 = 10	end
			end
			if buttons.down or buttons.analogly > 60 then
				if scr:down() then xscr1 = 10 end
			end

			--Install selected plugins
			if buttons.accept then

				if back2 then back2:blit(0,0) end
					message_wait()
				os.delay(300)

				plugin_info(tb_cop[scr.sel])

			end

		end
	end

end
