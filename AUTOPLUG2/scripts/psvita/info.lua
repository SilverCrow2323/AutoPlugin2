--[[ 
	Autoinstall plugin

	Licensed by Creative Commons Attribution-ShareAlike 4.0
	http://creativecommons.org/licenses/by-sa/4.0/
	
	Dev: TheHeroeGAC
	Designed By Gdljjrod & DevDavisNunez.
	Collaborators: BaltazaR4 & Wzjk.
]]


-- Clean GitHub Markdown before displaying README in ONElua os.dialog.
-- Display-only transformation: obj.readme retains the original text.
local function clean_markdown(text)
    if type(text) ~= "string" then return "" end
    text = text:gsub("\r\n", "\n"):gsub("\r", "\n")
    local lines = {}
    local in_fence = false
    for line in (text .. "\n"):gmatch("(.-)\n") do
        if line:match("^%s*```") or line:match("^%s*~~~") then
            in_fence = not in_fence
        elseif not in_fence then
            line = line:gsub("!%[([^%]]*)%]%([^)]*%)", "[%1]")
            line = line:gsub("%[([^%]]+)%]%([^)]*%)", "%1")
            line = line:gsub("^%s*#+%s*", "")
            line = line:gsub("^%s*>%s?", "")
            line = line:gsub("^%s*[%*%-%+]%s+", "- ")
            line = line:gsub("%*%*(.-)%*%*", "%1")
            line = line:gsub("__(.-)__", "%1")
            line = line:gsub("%*(.-)%*", "%1")
            line = line:gsub("`([^`]+)`", "%1")
            line = line:gsub("<[^>]+>", "")
            lines[#lines + 1] = line
        end
    end
    return table.concat(lines, "\n")
end

function plugin_info(obj)

	local onNetGetFileOld = onNetGetFile
	onNetGetFile = nil

	local companion_icon = nil
	local companion_installed = obj.companion_title_id ~= nil and game.exists(obj.companion_title_id)
	if obj.companion_title_id then
		local companion_icon_path = "ux0:app/"..obj.companion_title_id.."/sce_sys/icon0.png"
		if files.exists(companion_icon_path) then companion_icon = image.load(companion_icon_path) end
	end
	if not companion_icon and obj.companion_vpk_asset and files.exists(obj.companion_vpk_asset) and get_icon0 then
		companion_icon = get_icon0(obj.companion_vpk_asset)
	end

	local SCREENSHOT,img = nil,nil
	if obj.id then
		SCREENSHOT = string.format("https://raw.githubusercontent.com/%s/%s/master/screenshots/%s", APP_REPO, APP_PROJECT, obj.id)
		img = image.load(screenshots..obj.id)
		if not img then
			local res = http.download(SCREENSHOT, screenshots..obj.id)
			if res.headers and res.headers.status_code == 200 and files.exists(screenshots..obj.id) then
				img = image.load(screenshots..obj.id)
				else files.delete(screenshots..obj.id)
			end
		end
		if img then
			img:resize(575,340)
			img:setfilter(__IMG_FILTER_LINEAR, __IMG_FILTER_LINEAR)
		end
	end

	if obj.link and not obj.status then
		obj.readme = http.get(obj.link)

		if not obj.readme then
			local res = http.download(obj.link,"ux0:data/AUTOPLUGIN2/tmp.txt")
			if res.headers and res.headers.status_code == 200 and files.exists("ux0:data/AUTOPLUGIN2/tmp.txt") then
				obj.readme = files.read("ux0:data/AUTOPLUGIN2/tmp.txt")
			end
			files.delete("ux0:data/AUTOPLUGIN2/tmp.txt")
		end
		if not obj.readme then obj.status = false else obj.status = true end
	end

	-- README now shown on Triangle press (not automatic)
	onNetGetFile = onNetGetFileOld

	local crc1,crc2,crc3,installed_prx = nil,nil,nil,false
	if obj.path_prx then crc1 = files.crc32(obj.path_prx) or nil end
	if obj.crc2 and obj.path2 and obj.path != "sysident.suprx" then
		crc2 = files.crc32(path_tai..obj.path2) or nil
	end--files.exists(path_tai..obj.path2)
	if obj.crc3 and obj.path3 then
		crc3= files.crc32(path_tai..obj.path3) or nil
	end

--[[
	--PLugins que se pueden modificar sus valores,texto o imagen
	local customize,flag = nil,false
	if obj.path_prx then
		if obj.path == "TrImpose.suprx" then customize = customTransImpose_callback
			flag = true
		elseif obj.path == "custom_boot_splash.skprx" then customize = convertimgsplash_callback
			flag = true
		elseif obj.path == "AutoBoot.suprx" then customize = autoboot_callback
			flag = true
		elseif obj.path == "custom_warning.suprx" then customize = customwarning_callback
			flag = true
		elseif obj.path == "quickmenuplus.suprx" then customize = customQuickMenu_callback
			flag = true
		end
	end
]]
	--checks addons
	local addons = nil

	if obj.path == "reAuth.skprx" then
		addons = { 
			{ path = "libhttp.suprx", exists = false },
			{ path = "libssl.suprx", exists = false },
			{ path = "reAuth.suprx", exists = false },
		}
		for i = 1,#addons do
			if files.exists("ur0:data/reAuth/"..addons[i].path) then addons[i].exists = true end
		end

	elseif obj.path == "PSVshellPlus_Kernel.skprx" then
		addons = { 
			{ path = "psvshell_plugin.rco", exists = false },
		}
		for i = 1,#addons do
			if files.exists("ur0:data/PSVshell/"..addons[i].path) then addons[i].exists = true end
		end

	elseif obj.path == "sysident.suprx" then
		obj.path3 = "sysident.skprx"
		crc3 = files.crc32(path_tai.."sysident.skprx") or nil

	elseif obj.path == "QuickMenuReborn.suprx" then
		addons = { 
			{ path = "qmr_plugin.rco", exists = false },
		}
		for i = 1,#addons do
			if files.exists("ur0:QuickMenuReborn/"..addons[i].path) then addons[i].exists = true end
		end

		if obj.configpath then
			obj.path3 = obj.config
			crc3 = files.crc32(obj.configpath..obj.config) or nil
		end

	end

	--tai config
	if obj.section2 then obj.idx = tai.find(obj.section2,obj.path2) end
	if obj.section3 and obj.path3 then obj.idx3 = tai.find(obj.section3,obj.path3) end
	if obj.idx != nil then
		--if files.exists(tai.gameid[ obj.section2 ].prx[obj.idx].path) then	end
	end

	local xscr1 = 10
	buttons.interval(10,6)
	while true do
		buttons.read()
		if change or ReloadConfig then buttons.homepopup(0) else buttons.homepopup(1) end

		if back2 then back2:blit(0,0) end
		if snow then stars.render() end
		wave:blit(0.7,50)

		draw.fillrect(0,0,960,55,color.shine:a(15))
		--draw.offsetgradrect(0,0,960,55,color.black:a(85),color.black:a(135),0x0,0x0,20)
		screen.print(480,20,obj.name,1.0,color.white,color.blue,__ACENTER)

		local y1 = 65
		--if obj.crc and obj.v then
			if obj.path_prx then
				if obj.path == "adrenaline_kernel.skprx" then
					screen.print(15, y1, LANGUAGE["MENU_INSTALLED_INFO"],1,color.white,color.blue,__ALEFT)
				else

					if obj.path == "QuickMenuReborn.suprx" and obj.configpath then
						if files.exists(obj.configpath..obj.config) then
							if obj.crc2 == crc3 then
								if screen.textwidth(obj.v) > 150 then
									screen.print(15, y1, LANGUAGE["MENU_INFO_VERSION"].."\n"..obj.v,1,color.white,color.blue,__ALEFT)
									y1 += 25
								else
									screen.print(15, y1, LANGUAGE["MENU_INFO_VERSION"]..obj.v,1,color.white,color.blue,__ALEFT)
								end
							else
								screen.print(15, y1, LANGUAGE["MENU_INFO_VERSION"]..LANGUAGE["MENU_INFO_VERSION_UNK"],1,color.white,color.blue,__ALEFT)
							end
						else
							installed_prx = false
							screen.print(15, y1, LANGUAGE["MENU_INFO_VERSION"]..LANGUAGE["MENU_INFO_VERSION_NONE"],1,color.white,color.blue,__ALEFT)
						end						

					elseif obj.crc == crc1 then
						if screen.textwidth(obj.v) > 150 then
							screen.print(15, y1, LANGUAGE["MENU_INFO_VERSION"].."\n"..obj.v,1,color.white,color.blue,__ALEFT)
							y1 += 25
						else
							screen.print(15, y1, LANGUAGE["MENU_INFO_VERSION"]..obj.v,1,color.white,color.blue,__ALEFT)
						end
					else
						screen.print(15, y1, LANGUAGE["MENU_INFO_VERSION"]..LANGUAGE["MENU_INFO_VERSION_UNK"],1,color.white,color.blue,__ALEFT)
					end
				end
			else
				screen.print(15, y1, LANGUAGE["MENU_INFO_VERSION"]..LANGUAGE["MENU_INFO_VERSION_NONE"],1,color.white,color.blue,__ALEFT)
			end
			y1 += 25
		--end

		if obj.v then
			if screen.textwidth(obj.v) > 150 then
				screen.print(15, y1, LANGUAGE["MENU_INFO_VERSION_AP2"].."\n"..obj.v,1,color.white,color.blue,__ALEFT)
			else
				screen.print(15, y1, LANGUAGE["MENU_INFO_VERSION_AP2"]..obj.v,1,color.white,color.blue,__ALEFT)
			end
		end

        -- Explicit requirement/status metadata. Unknown companion requirements are not guessed.
		local badge_y = 140
		local category_label = obj.catalogue_category or obj.category or (obj.legacy and "Legacy" or "Plugin")
		screen.print(15,badge_y,"CATEGORY: "..tostring(category_label),0.82,color.green,0x0,__ALEFT)
		badge_y += 19
		if obj.companion_vpk or obj.vpk or obj.down or obj.companion_vpk_asset then
			screen.print(15,badge_y,"VPK COMPANION AVAILABLE",0.78,color.yellow,0x0,__ALEFT)
			badge_y += 18
		end
		if obj.config or obj.settings_file or obj.settings_file2 or obj.data_path or obj.data_paths or obj.configpath or obj.dl then
			screen.print(15,badge_y,"EXTRA DATA / CONFIG FILES",0.78,color.white,0x0,__ALEFT)
			badge_y += 18
		end
		local version_text = string.lower(tostring(obj.v or ""))
		if obj.experimental or version_text:find("beta",1,true) or version_text:find("experimental",1,true) or version_text:find("alpha",1,true) then
			screen.print(15,badge_y,"EXPERIMENTAL - test build; compatibility may change",0.82,color.orange,0x0,__ALEFT)
			badge_y += 19
		end
		if obj.status == "legacy" or obj.legacy == true then
			screen.print(15,badge_y,"LEGACY - "..tostring(obj.legacy_warning or "Obsolete or unmaintained; use only if needed."),0.82,color.orange,0x0,__ALEFT)
			badge_y += 19
		end
		if obj.update_available or obj.upstream_version then
			screen.print(15,badge_y,"UPDATE AVAILABLE: "..tostring(obj.upstream_version or "New version detected"),0.82,color.orange,0x0,__ALEFT)
			badge_y += 19
			if obj.upstream_update_note then
				screen.print(15,badge_y,tostring(obj.upstream_update_note),0.72,color.yellow,0x0,__ALEFT)
				badge_y += 19
			end
		end
		if obj.companion_vpk or obj.vpk or obj.down or obj.companion_vpk_asset then
			local requirement = obj.companion_required == true and "REQUIRED" or (obj.companion_required == false and "OPTIONAL" or "STATUS NOT VERIFIED")
			local companion_name = obj.companion_label or "Companion application"
			screen.print(15,badge_y,"Companion VPK: "..requirement.." - "..companion_name,0.82,color.yellow,0x0,__ALEFT)
			badge_y += 19
		end
		if obj.settings_file then
			local settings_path = (obj.settings_path or obj.configpath or path_tai or "ur0:tai/")..obj.settings_file
			local required = obj.settings_required == true and "REQUIRED" or "OPTIONAL"
			screen.print(15,badge_y,"Settings: "..required.." - "..settings_path,0.82,color.yellow,0x0,__ALEFT)
			badge_y += 19
		end
		if obj.settings_file2 then
			local settings_path2 = (obj.settings_path2 or obj.configpath2 or path_tai or "ur0:tai/")..obj.settings_file2
			screen.print(15,badge_y,"Settings: OPTIONAL - "..settings_path2,0.82,color.yellow,0x0,__ALEFT)
			badge_y += 19
		end
		if (obj.settings_file or obj.settings_file2) and obj.settings_role then
			screen.print(15,badge_y,obj.settings_role,0.78,color.white,0x0,__ALEFT)
			badge_y += 18
		end
		if obj.dependencies and #obj.dependencies > 0 then
			screen.print(15,badge_y,"Dependencies: "..table.concat(obj.dependencies,", "),0.82,color.yellow,0x0,__ALEFT)
			badge_y += 19
		end
		if obj.conflicts and #obj.conflicts > 0 then
			screen.print(15,badge_y,"Conflicts: "..table.concat(obj.conflicts,", "),0.82,color.orange,0x0,__ALEFT)
			badge_y += 19
		end
		--Addons
		local y = math.max(140,badge_y)
		if addons and #addons > 0 then
			screen.print(15, y, LANGUAGE["MENU_INFO_ADDONS"],1,color.white,color.blue,__ALEFT)
			y+=20
			for i = 1,#addons do
				--addons[i].len  = screen.print(15, y, addons[i].path,1,color.white,color.blue,__ALEFT)
				if addons[i].exists == true then
					screen.print(15, y, addons[i].path,1,color.green,0x0,__ALEFT)
				else
					screen.print(15, y, addons[i].path,1,color.yellow,0x0,__ALEFT)
				end
				y+=20
			end
		end

	if obj.path_prx then
		--Tai Config
		if obj.section then
			y+=20
			screen.print(15, y, "[ "..obj.section.." ]",1,color.white,0x0,__ALEFT)
		end
		if obj.path then
			y+=20
			if files.exists(obj.path_prx) then
				screen.print(15, y, obj.path,1,color.green,0x0,__ALEFT)
			else
				screen.print(15, y, obj.path,1,color.yellow,0x0,__ALEFT)
			end
		end
		if obj.section2 then
			y+=20
			screen.print(15, y, "[ "..obj.section2.." ]",1,color.white,0x0,__ALEFT)
		end
		if obj.path2 and obj.section2 then
			y+=20
			if obj.idx then
				screen.print(15, y, obj.path2,1,color.green,0x0,__ALEFT)
			else
				screen.print(15, y, obj.path2,1,color.yellow,0x0,__ALEFT)
			end
		end
		if obj.path3 and obj.section3 then
			y+=20
			screen.print(15, y, "[ "..obj.section3.." ]",1,color.white,0x0,__ALEFT)
			y+=20
			if obj.idx3 then
				screen.print(15, y, obj.path3,1,color.green,0x0,__ALEFT)
			else
				screen.print(15, y, obj.path3,1,color.yellow,0x0,__ALEFT)
			end
		end

		--CRC
		-- Skip Checking CRC for plugins with 3 paths/sections/CRCs (e.g. vita-turbo-wifi)
		if not (obj.path3 and obj.section3 and obj.crc3) then
			if obj.path != "adrenaline_kernel.skprx" then
				if obj.path2 and crc2 then
					print_crc(y,obj.crc2,crc2,obj.path2)
				end
			end
		end
	end

		draw.fillrect(380,60,578,342,color.shine:a(35))
		draw.rect(380,60,578,342,color.green)
		if img then
			img:blit(380,60)
		end
		if obj.companion_vpk or obj.vpk or obj.down then
			draw.fillrect(390,330,66,66,color.black:a(150))
			if companion_icon then
				companion_icon:resize(58,58)
				companion_icon:blit(394,334)
			else
				draw.fillrect(394,334,58,58,color.shine:a(75))
				draw.rect(394,334,58,58,color.white)
				screen.print(423,354,"APP",0.72,color.white,0x0,__ACENTER)
			end
			screen.print(470,345,tostring(obj.companion_label or "Companion app"),0.72,color.white,color.black,__ALEFT)
			screen.print(470,365,companion_installed and "INSTALLED — OPEN FROM LIVEAREA" or (obj.companion_title_id and "AVAILABLE IN APP CATALOGUE" or "COMPANION GUIDE"),0.62,color.yellow,color.black,__ALEFT)
		end

		draw.fillrect(0,403,960,35,color.shine:a(55))
		if obj.desc then
			if screen.textwidth(obj.desc) > 925 then
				xscr1 = screen.print(xscr1, 415, obj.desc,1,color.green, 0x0,__SLEFT,935)
			else
				screen.print(480, 415, obj.desc,1,color.green, 0x0,__ACENTER)
			end
		end

--		if flag then
--			if buttonskey then buttonskey:blitsprite(10,472,__TRIANGLE) end
--			screen.print(45,475,LANGUAGE["MENU_INFO_PERSONALIZE"],1,color.white,color.blue, __ALEFT)
--		end

		if buttonskey then buttonskey:blitsprite(10,515,saccept) end
		if obj.catalogue_only then
			screen.print(45,518,"OPEN INSTALLATION GUIDE / STATUS",1,color.yellow,color.blue,__ALEFT)
		elseif obj.path == "QuickMenuReborn.suprx" and obj.configpath then
			idx = tai.find(obj.section,obj.path)

			if not idx then screen.print(45,518,LANGUAGE["MENU_INSTALL_INFO"],1,color.white,color.blue, __ALEFT)
			else
		
				if files.exists(tai.gameid[ obj.section ].prx[idx].path) and files.exists(obj.configpath..obj.config) then
					screen.print(45,518,LANGUAGE["MENU_REINSTALL_INFO"],1,color.white,color.blue, __ALEFT)
				elseif files.exists(tai.gameid[ obj.section ].prx[idx].path) and not files.exists(obj.configpath..obj.config) then
					screen.print(45,518,LANGUAGE["MENU_INSTALL_INFO"],1,color.white,color.blue, __ALEFT)
				else
					screen.print(45,518,LANGUAGE["MENU_INSTALL_INFO"],1,color.white,color.blue, __ALEFT)
				end
			end
		else

			if obj.path_prx then
				screen.print(45,518,LANGUAGE["MENU_REINSTALL_INFO"],1,color.white,color.blue, __ALEFT)
			else
				screen.print(45,518,LANGUAGE["MENU_INSTALL_INFO"],1,color.white,color.blue, __ALEFT)
			end
		end

		if buttonskey3 then buttonskey3:blitsprite(920,518,1) end
		screen.print(915,518,LANGUAGE["STRING_CLOSE"],1,color.white,color.blue, __ARIGHT)

		-- Triangle: show README
		screen.print(915,493,obj.guide_about and "GUIDE & ABOUT" or (LANGUAGE["MENU_INFO_README"] or "Show README"),1,color.white,color.blue,__ARIGHT)
		if buttonskey then buttonskey:blitsprite(930,490,__TRIANGLE) end

		screen.flip()

		--Controls

		if buttons.cancel then
			os.delay(100)
			return
		end

		--Exit
		if buttons.start then
			exit_bye_bye()
		end

		if buttons.left or buttons.right then xscr1 = 10 end

		if buttons.accept then
			if obj.catalogue_only then
				os.dialog(obj.catalogue_note or "Use the upstream installer. AutoPlugin2 does not yet provide a verified direct installation path for this entry.", obj.name)
			--Install
			elseif obj.path:lower() == "vitacheat.skprx" then--360
				if not files.exists("ux0:data/AUTOPLUGIN2/font365.zip") then
					__file = "Vitacheat (Font)"
					local res = http.download(string.format("https://raw.githubusercontent.com/%s/%s/master/%s/resources/plugins/font365.zip", APP_REPO, APP_PROJECT, APP_FOLDER), "ux0:data/AUTOPLUGIN2/font365.zip")
					if res.headers and res.headers.status_code == 200 and files.exists("ux0:data/AUTOPLUGIN2/font365.zip") then
						plugins_installation(obj)
					else
						files.delete("ux0:data/AUTOPLUGIN2/font365.zip")
						os.message(LANGUAGE["LANG_ONLINE_FAILDB"].."\n\n"..LANGUAGE["UPDATE_WIFI_IS_ON"])
					end
				else
					plugins_installation(obj)
				end
			else plugins_installation(obj) end

			break
		end

		-- Triangle: show README
		if buttons.triangle then
			if obj.catalogue_only then
				os.dialog(obj.catalogue_note or "Use the upstream installer. AutoPlugin2 does not yet provide a verified direct installation path for this entry.", "GUIDE & ABOUT — "..obj.name)
			elseif obj.guide_about then
				os.dialog(obj.guide_about, "GUIDE & ABOUT — "..obj.name)
			else
				os.dialog(clean_markdown(obj.readme or LANGUAGE["PLUGINS_NO_README_ONLINE"]), obj.name.."\n")
			end
		end

		vol_mp3()

	end

end

function print_crc(_y,_crc1,_crc2,_name)
	_y+=30
	screen.print(15, _y, LANGUAGE["MENU_INFO_CRC"],1,color.white,color.blue,__ALEFT)
	_y+=20
	if _crc1 == _crc2 then
	screen.print(15, _y, _name,1,color.green,0x0,__ALEFT)
	else
		screen.print(15, _y, _name,1,color.yellow,0x0,__ALEFT)
	end
end