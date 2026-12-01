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
