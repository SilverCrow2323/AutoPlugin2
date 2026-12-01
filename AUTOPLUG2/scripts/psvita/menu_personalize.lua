--[[ 
	Autoinstall plugin

	Licensed by Creative Commons Attribution-ShareAlike 4.0
	http://creativecommons.org/licenses/by-sa/4.0/
	
	Dev: TheHeroeGAC
	Designed By Gdljjrod & DevDavisNunez.
	Collaborators: BaltazaR4 & Wzjk.
]]

--dofiles

local VitaNearest_callback = function ()
	VitaNearest()
end

local autoboot_callback = function ()
	autoboot()
end

local customQuickMenu_callback = function ()
	config_quickmenu()
end

local convertimgsplash_callback = function ()
	customimgsplash()
end

local customwarning_callback = function ()

	local text = osk.init(LANGUAGE["INSTALLP_OSK_TITLE"], LANGUAGE["INSTALLP_OSK_TEXT"])
	if not text then return end

	local fp = io.open(path_tai.."custom_warning.txt", "wb")
	if fp then
		fp:write(string.char(0xFF)..string.char(0xFE))
		fp:write(os.toucs2(text))
		fp:close()
		files.delete("ux0:tai/custom_warning.txt")
		files.delete("uma0:tai/custom_warning.txt")
		if os.message(LANGUAGE["RESTART_QUESTION"],1) == 1 then
			change = true
			exit_bye_bye()
		end
	end
end

local customTransImpose_callback = function ()

	local text = osk.init(LANGUAGE["TRANSIMPOSE_OSK_TITLE"], 125, 3, __OSK_TYPE_NUMBER, __OSK_MODE_TEXT)
	if not text then return end

	local fp = io.open("ur0:data/trimpose.txt", "wb")
	if fp then
		fp:write(tonumber(text))
		fp:close()

		if back then back:blit(0,0) end
			message_wait(LANGUAGE["TRANSIMPOSE_LEVEL"])
		os.delay(1500)

		if os.message(LANGUAGE["RESTART_QUESTION"],1) == 1 then
			change = true
			exit_bye_bye()
		end

	end
end

local function personalize_guide(title, body)
	os.dialog(body, "GUIDE & ABOUT — "..title)
end

function menu_personalize()

	local menu = {
		{ text = LANGUAGE["MENU_PSVITA_INSTALL_NEAREST"],	desc = LANGUAGE["INSTALLP_DESC_VITANEARESTN"],	        funct = VitaNearest_callback,
			guide = "VitaNearest helps locate and use nearby Vita features. This entry does not expose file-backed plugin parameters. Follow the on-screen prompts and keep the original settings unless you know why they should change." },
	}

	if tai.find("main",path_tai.."AutoBoot.suprx") then
		table.insert(menu, { text = "AutoBoot — Startup App", desc = LANGUAGE["MENU_EXTRAS_AUTOBOOT_DESC"], funct = autoboot_callback,
			guide = "AutoBoot starts the selected homebrew application during system startup. Choose an application that is already installed and known to launch correctly. Keep a recovery route available and avoid selecting apps that require user interaction or network access before the system is ready. Restart to verify changes." })
	end

	if tai.find("KERNEL",path_tai.."custom_boot_splash.skprx") then
		table.insert(menu, { text = "Custom Boot Splash", desc = LANGUAGE["MENU_EXTRAS_CONVERT_BOOTSPLASH"], funct = convertimgsplash_callback,
			guide = "This tool converts an image into the boot splash format used by the installed splash plugin. Use a Vita-sized image, keep important content away from the edges, and retain the original image as a backup. A restart is required to verify the result. A malformed image may prevent the splash from displaying, but should not replace the system boot files." })
	end

	if tai.find("main",path_tai.."custom_warning.suprx") then
		table.insert(menu, { text = "Custom Warning Message", desc = LANGUAGE["MENU_EXTRAS_CUSTOM_WARNING"], funct = customwarning_callback,
			guide = "Edit the message shown by the Custom Warning plugin. Keep the text concise so it fits the display. The message is saved as UTF-16 text in the plugin's data file. Confirm the restart prompt to apply it." })
	end
	
	if tai.find("main",path_tai.."quickmenuplus.suprx") then
		table.insert(menu, { text = "QuickMenu Plus", desc = LANGUAGE["MENU_EXTRAS_QUICKMENU_PLUS"], funct = customQuickMenu_callback,
			guide = "Customize the QuickMenu Plus overlay using its own configuration screen. Change one option at a time and verify the overlay before making further changes. Keep the existing configuration backed up if you have manually edited it." })
	end

	if tai.find("main",path_tai.."TrImpose.suprx") then
		table.insert(menu, { text = "Trimpose — Overlay Transparency", desc = LANGUAGE["MENU_EXTRAS_TRANSP_IMPOSE"], funct = customTransImpose_callback,
			guide = "Adjust the transparency level used by the Trimpose plugin. AutoPlugin2 stores the numeric value in ur0:data/trimpose.txt. Change it gradually and compare the display after each restart. If the overlay becomes difficult to read, restore the previous value or your backup." })
	end


	-- Graphics/display companion workflows are listed alongside native editors.
	-- The companion remains responsible for live controls until a native editor is audited.
	if tai.find("ALL","VitaGrafix.suprx") then
		table.insert(menu, { text = "VitaGrafix — Game Profiles", desc = "Configure per-game resolution and FPS profiles with the VitaGrafix companion.", funct = function()
			os.dialog("Open the VitaGrafix Configurator bubble from LiveArea (Title ID VGCF00001). Its shared profile file is ux0:data/VitaGrafix/config.txt. MAIN contains global defaults; per-game TITLE ID sections override them. Use only options supported by each game's patchlist entry.", "VitaGrafix — Game Profiles")
		end, guide = "VitaGrafix uses ux0:data/VitaGrafix/config.txt. MAIN contains global defaults; a game TITLE ID section overrides them. Resolution, FPS and other options vary by game and patch support. Use VitaGrafix Configurator for guided editing. AutoPlugin2 does not guess per-game ranges or rewrite unsupported options." })
	end

	if tai.find("KERNEL","sharpscale.skprx") then
		table.insert(menu, { text = "Sharpscale — Display Settings", desc = "Configure scaling, filtering and PS1 aspect ratio with the Sharpscale companion.", funct = function()
			os.dialog("Open the Sharpscale Configurator bubble from LiveArea (Title ID AKRK00005). Its controls apply live. If the configurator crashes, check that Sharpscale is loaded and review the app's per-title plugin exclusion guidance.", "Sharpscale — Display Settings")
		end, guide = "Sharpscale controls display scaling, bilinear filtering, PS1 aspect ratio and large framebuffer support. Use the matching Sharpscale Configurator VPK for the installed plugin release. Its normal settings apply live; AutoPlugin2 currently provides status and guidance rather than direct runtime controls." })
	end

	if tai.find("KERNEL","vitabright.skprx") then
		table.insert(menu, { text = "VitaBright — LUT Editor", desc = "Open the companion LUT editor to adjust the supported brightness curve.", funct = function()
			os.dialog("Open the VitaBright LUT Editor bubble from LiveArea. Back up the current LUT before editing. The legacy plugin's text LUT is separate from the newer VitaBrightEX panel-specific data.", "VitaBright — LUT Editor")
		end, guide = "The original VitaBright plugin supports a custom OLED gamma LUT. Use its matching LUT Editor and keep the original file backed up. Do not apply an OLED LUT to LCD hardware. AutoPlugin2 does not yet implement a validated LUT editor." })
	end

	if files.exists("ur0:tai/vitabrightex.cfg") then
		table.insert(menu, { text = "VitaBrightEX — Display Filters", desc = "Open the panel-aware VitaBrightEX companion editor from LiveArea.", funct = function()
			os.dialog("Open VitaBrightEX LUT Editor from LiveArea (Title ID VBRIGHTTL). Confirm the detected Vita model and panel recommendation before applying filters. This is separate from the legacy VitaBright editor.", "VitaBrightEX — Display Filters")
		end, guide = "VitaBrightEX is a separate enhanced fork with panel-aware OLED/LCD controls. Its companion editor owns live tuning, saving and factory reset. Do not mix its plugin/configuration files with the older VitaBright release. AutoPlugin2 does not write the panel-specific LUT formats directly." })
	end

	if tai.find("KERNEL","storagemgr.skprx") then
		table.insert(menu, { text = "StorageMgr — Storage Layout", desc = "Configure mount points used by the active StorageMgr driver.", funct = function() configure() end,
			guide = "StorageMgr assigns physical storage devices to Vita mount points. GCD is the game-card adapter (commonly SD2Vita); MCD is the Sony memory card; INT is internal storage; UMA is the secondary storage mount. Keep exactly one device assigned to ux0:. Do not copy a YAMT configuration into StorageMgr. Save only after checking every assignment; duplicate mount targets are rejected. YAMT and StorageMgr are alternatives and must never be enabled together." })
	end

	local scroll = newScroll(menu,#menu)

	local xscroll = 10
    while true do
		buttons.read()
		if change or ReloadConfig then buttons.homepopup(0) else buttons.homepopup(1) end

		if back then back:blit(0,0) end
		if snow then stars.render() end
		wave:blit(0.7,50)

		draw.fillrect(0,0,960,55,color.shine:a(15))
        screen.print(480,20,LANGUAGE["MENU_PSVITA_CUSTOMIZE"],1.0,color.white,color.blue,__ACENTER)
		screen.print(950,20,"TRIANGLE: GUIDE & ABOUT",0.72,color.yellow,0x0,__ARIGHT)

        local y = 115
        for i=scroll.ini, scroll.lim do
			if i == scroll.sel then draw.offsetgradrect(5,y-15,950,45,color.shine:a(65),color.shine:a(40),0x0,color.shine:a(5),21) end

			screen.print(480,y,menu[i].text,1.0,color.white,color.blue,__ACENTER)

			y += 45
        end

		if screen.textwidth(menu[scroll.sel].desc) > 925 then
			xscroll = screen.print(xscroll, 520, menu[scroll.sel].desc,1,color.white,color.blue,__SLEFT,935)
		else
			screen.print(480, 520, menu[scroll.sel].desc,1,color.white,color.blue,__ACENTER)
		end

        screen.flip()

        --Controls
		if buttons.left or buttons.right then xscroll = 10 end

        if buttons.up or buttons.analogly < -60 then
			if scroll:up() then xscroll = 10 end
		end
        if buttons.down or buttons.analogly > 60 then
			if scroll:down() then xscroll = 10 end
		end

		if buttons.cancel then break end
        if buttons.triangle then
			local selected = menu[scroll.sel]
			personalize_guide(selected.text, selected.guide or "A detailed guide will be added after this plugin's settings and safe value ranges have been verified.")
		end

        if buttons.accept then

			if back then back:blit(0,0) end
				message_wait()
			os.delay(150)

			menu[scroll.sel].funct()
		end

		vol_mp3()

    end

end
