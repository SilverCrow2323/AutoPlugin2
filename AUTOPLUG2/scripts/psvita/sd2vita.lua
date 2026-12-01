--[[ 
	Autoinstall plugin

	Licensed by Creative Commons Attribution-ShareAlike 4.0
	http://creativecommons.org/licenses/by-sa/4.0/
	
	Dev: TheHeroeGAC
	Designed By Gdljjrod & DevDavisNunez.
	Collaborators: BaltazaR4 & Wzjk.
]]

function install()
	local lenw1 = screen.textwidth(LANGUAGE["SD2VITA_1_WARNING"])
	local lenw2 = screen.textwidth(LANGUAGE["SD2VITA_2_WARNING"])
	local lenw3 = screen.textwidth(LANGUAGE["SD2VITA_3_WARNING"])
	local lenw4 = screen.textwidth(LANGUAGE["SD2VITA_4_WARNING"])
	local lenw5 = screen.textwidth(LANGUAGE["SD2VITA_5_WARNING"])

	local flag = false
	local x_lenw1, x_lenw2, x_lenw3, x_lenw4, x_lenw5 = 25, 25, 25, 25, 25
	while true do
		buttons.read()
		if change or ReloadConfig then buttons.homepopup(0) else buttons.homepopup(1) end

		if back2 then back2:blit(0,0) end
		if snow then stars.render() end
		wave:blit(0.7,50)

		screen.print(480, 18, LANGUAGE["MENU_TITLE_SD2VITA"], 1.0,color.white,color.blue, __ACENTER)

		if lenw1 > 935 then
			x_lenw1 = screen.print(x_lenw1, 80, LANGUAGE["SD2VITA_1_WARNING"], 1, color.white, 0x0, __SLEFT, 935)
		else
			screen.print(25, 80, LANGUAGE["SD2VITA_1_WARNING"], 1, color.white, 0x0, __ALEFT)
		end

		if lenw2 > 935 then
			x_lenw2 = screen.print(x_lenw2, 110, LANGUAGE["SD2VITA_2_WARNING"], 1, color.white, 0x0, __SLEFT, 935)
		else
			screen.print(25, 110, LANGUAGE["SD2VITA_2_WARNING"], 1, color.white, 0x0, __ALEFT)
		end

		if lenw3 > 935 then
			x_lenw3 = screen.print(x_lenw3, 150, LANGUAGE["SD2VITA_3_WARNING"], 1, color.white, 0x0, __SLEFT, 935)
		else
			screen.print(25, 150, LANGUAGE["SD2VITA_3_WARNING"], 1, color.white, 0x0, __ALEFT)
		end

		if lenw4 > 935 then
			x_lenw4 = screen.print(x_lenw4, 175, LANGUAGE["SD2VITA_4_WARNING"], 1, color.white, 0x0, __SLEFT, 935)
		else
			screen.print(25, 175, LANGUAGE["SD2VITA_4_WARNING"], 1, color.white, 0x0, __ALEFT)
		end

		if lenw5 > 935 then
			x_lenw5 = screen.print(x_lenw5, 210, LANGUAGE["SD2VITA_5_WARNING"], 1, color.white, 0x0, __SLEFT, 935)
		else
			screen.print(25, 210, LANGUAGE["SD2VITA_5_WARNING"], 1, color.white, 0x0, __ALEFT)
		end

		if files.exists("gro0:") then
			local device_info = os.devinfo("gro0:")
			if device_info then
				flag = true
				screen.print(480, 250, LANGUAGE["SD2VITA_GAMECARD_DETECTED"], 1.5, color.white, color.blue, __ACENTER)
				screen.print(480, 280, LANGUAGE["SD2VITA_GAMECARD_REMOVED"], 1.3, color.white, color.blue, __ACENTER)
			else
				flag = false
			end
		end

		if not flag then
			if buttonskey then buttonskey:blitsprite(10, 448, saccept) end
			screen.print(35, 450, LANGUAGE["SD2VITA_INSTALL"], 1, color.white, color.blue, __ALEFT)
		end

		if buttonskey then buttonskey:blitsprite(10, 523, scancel) end
		screen.print(35, 525, LANGUAGE["SD2VITA_CANCEL"], 1, color.white, color.blue, __ALEFT)

		if buttonskey3 then buttonskey3:blitsprite(920,518,1) end
		screen.print(915,522,LANGUAGE["STRING_CLOSE"],1,color.white,color.blue, __ARIGHT)

		screen.flip()

		--Exit
		if buttons.start then
			exit_bye_bye()
		end

		if buttons.cancel then return
		elseif buttons.accept then
			if not flag then break else os.message(LANGUAGE["SD2VITA_GAMECARD_DETECTED"]) end
		end
	end

	change = true
	buttons.homepopup(0)

	--delete if plugin gamesd.skprx
	tai.del("KERNEL", "ur0:tai/gamesd.skprx")
	--delete if plugin usbmc.skprx
	tai.del("KERNEL", "ur0:tai/usbmc.skprx")
	--Disable Yamt
	if files.exists("ur0:tai/yamt.cfg") then
		local fp = io.open("ur0:tai/yamt.cfg", "r+")
		if fp then
			fp:seek("set",0x01)
			fp:write(0)
			fp:close()
		end
	end

	--Install plugin to tai folder
	files.copy(path_plugins.."storagemgr.skprx", "ur0:tai")
	files.copy(path_plugins.."storage_config.txt", "ur0:tai")

	--Insert plugin to Config
	tai.put("KERNEL", "ur0:tai/storagemgr.skprx", 1)

	tai.sync()

	if back2 then back2:blit(0,0) end
		message_wait(LANGUAGE["MENU_PSVITA_INSTALL_SD2VITA"] .. "\n\n" .. LANGUAGE["STRING_INSTALLED"])
	os.delay(2000)

	configure()
	exit_bye_bye()

end

function configure()
	local original = read_storage_config()
	local mounts = {
		{ name = "none", friendly = LANGUAGE["MOUNT_NONE_FRIENDLY"], index = 1 },
		{ name = "ux0",  friendly = LANGUAGE["MOUNT_UX0_FRIENDLY"],  index = 2 },
		{ name = "xmc0", friendly = LANGUAGE["MOUNT_XMC0_FRIENDLY"], index = 3},
		{ name = "imc0", friendly = LANGUAGE["MOUNT_IMC0_FRIENDLY"], index = 4 },
		{ name = "uma0", friendly = LANGUAGE["MOUNT_UMA0_FRIENDLY"], index = 5 },
		{ name = "grw0", friendly = LANGUAGE["MOUNT_GRW0_FRIENDLY"], index = 6 },
	}
	local devices = {
		{ name = "MCD", friendly = LANGUAGE["SD2VITA_MCD_FRIENDLY"], mount = mounts[1] },
		{ name = "INT", friendly = LANGUAGE["SD2VITA_INT_FRIENDLY"], mount = mounts[1] },
		{ name = "GCD", friendly = LANGUAGE["SD2VITA_GCD_FRIENDLY"], mount = mounts[1] },
		{ name = "UMA", friendly = LANGUAGE["SD2VITA_UMA_FRIENDLY"], mount = mounts[1] }
	}

	devices = parse_mounts(devices, mounts, original)

	local scrollm = newScroll(devices, #devices)

	while true do
		buttons.read()
		if change or ReloadConfig then buttons.homepopup(0) else buttons.homepopup(1) end

		if back2 then back2:blit(0,0) end
		if snow then stars.render() end
		wave:blit(0.7,50)

		draw.fillrect(0,0,960,55,color.black:a(100))
		draw.offsetgradrect(0,0,960,55,color.black:a(85),color.black:a(135),0x0,0x0,20)
		screen.print(480, 20, LANGUAGE["SD2VITA_CONFIG_TITLE"], 1.0,color.white,color.blue, __ACENTER)

		screen.print(5, 80, LANGUAGE["SD2VITA_CONFIG_DEVICE"], 1, color.white, 0x0, __ALEFT)
		screen.print(480, 80, LANGUAGE["SD2VITA_CONFIG_MOUNT"], 1, color.white, 0x0, __ALEFT)

		local y = 145
		for i = scrollm.ini, scrollm.lim do
			if i == scrollm.sel then draw.offsetgradrect(0,y-12,960,40,color.shine:a(75),color.shine:a(135),0x0,0x0,20) end
			--draw.fillrect(0, y - 7, 960, 29, color.green:a(90)) end
			screen.print(5, y, devices[i].name .. " (" .. devices[i].friendly .. ")", 1, color.white, 0x0, __ALEFT)
			screen.print(480, y, devices[i].mount.name .. " (" .. devices[i].mount.friendly .. ")", 1, color.white, 0x0, __ALEFT)
			y += 45
		end

		if buttonskey2 then buttonskey2:blitsprite(5, 448, 0) end
		if buttonskey2 then buttonskey2:blitsprite(35, 448, 1) end
		screen.print(70, 450, LANGUAGE["SD2VITA_CONFIG_CHANGE"], 1, color.white, color.black, __ALEFT)

		if buttonskey then buttonskey:blitsprite(5, 473, scancel) end
		screen.print(30, 475, LANGUAGE["SD2VITA_CONFIG_CANCEL"], 1, color.white, color.black, __ALEFT)

		if buttonskey then buttonskey:blitsprite(5, 498, __TRIANGLE) end
		screen.print(30, 500, LANGUAGE["SD2VITA_CONFIG_SAVE"], 1, color.white, color.black, __ALEFT)

		if buttonskey3 then buttonskey3:blitsprite(920,518,1) end
		screen.print(915,522,LANGUAGE["STRING_CLOSE"],1.0,color.white,color.blue, __ARIGHT)

		screen.flip()

		--Controls
		if buttons.up or buttons.analogly < -60 then scrollm:up() end
		if buttons.down or buttons.analogly > 60 then scrollm:down() end

		if buttons.cancel then return end

		--Exit
		if buttons.start then
			exit_bye_bye()
		end

		if buttons.triangle then check_storage_config(devices) end

		if buttons.released.left then
			devices[scrollm.sel].mount = mounts[new_mount(devices[scrollm.sel].mount.index, #mounts, false)]
		end

		if buttons.released.right then
			devices[scrollm.sel].mount = mounts[new_mount(devices[scrollm.sel].mount.index, #mounts, true)]
		end

	end
end

function new_mount(current, max, up)
	local newNumber = 0
	if up then
		newNumber = current + 1
	else
		newNumber = current - 1
	end

	if newNumber > max then
		newNumber = 1
	elseif newNumber < 1 then
		newNumber = max
	end

	return newNumber
end

function check_storage_config(devices)
	local valid = check_mount_duplicates(devices)

	if valid then valid = check_mount_ux0(devices) end

	if valid then
		save_storage_config(devices)
	else
		os.message(LANGUAGE["SD2VITA_INVALID_CONFIG"])
	end
end

function check_mount_duplicates(devices)
	local a={}
	for i=1,#devices do
		local current = devices[i].mount.index
		if current > 1 then
			for j=1,#a do
				if a[j] == current then
					return false
				end
			end
			a[#a+1] = current
		end
	end

	return true
end

function check_mount_ux0(devices)
	for i=1,#devices do
		if devices[i].mount.name == "ux0" then return true end
	end
	return false
end

function save_storage_config(devices)
	local d = ""
	for i=1,#devices do
		if devices[i].mount.index > 1 then
			d = d..devices[i].name.."="..devices[i].mount.name.."\n"
		end
	end
	files.write("ur0:tai/storage_config.txt", d)

	if back2 then back2:blit(0,0) end
	os.message(LANGUAGE["SD2VITA_UPDATED_CONFIG"])
	os.delay(2000)
	change = true
	--exit_bye_bye()
end

function read_storage_config()

	if not files.exists("ur0:tai/storage_config.txt") then files.copy(path_plugins.."storage_config.txt", "ur0:tai") end

	local data = {}
	for line in io.lines("ur0:tai/storage_config.txt") do
		table.insert(data,line)
	end

	return data
end

function parse_mounts(devices, mounts, original)
	for i=1,#original do
		for j=1,#devices do
			if original[i]:sub(1,3) == devices[j].name then
				for k=1,#mounts do
					if original[i]:sub(5) == mounts[k].name then
						devices[j].mount = mounts[k]
					end
				end
			end
		end
	end

	return devices
end

-- SD2Vita driver overview. YAMT and StorageMgr are alternatives:
-- never install one over the other or translate one driver's config into the other.
local function sd2vita_driver_state()
	local storage_mgr = tai.find("KERNEL", "storagemgr.skprx") ~= nil
	local yamt_kernel = tai.find("KERNEL", "ur0:tai/yamt.skprx") ~= nil or tai.find("KERNEL", "yamt.skprx") ~= nil
	local yamt_helper = tai.find("KERNEL", "ur0:tai/yamt_helper.skprx") ~= nil or tai.find("KERNEL", "yamt_helper.skprx") ~= nil
	local yamt_settings = tai.find("NPXS10015", "ur0:tai/yamt.suprx") ~= nil or tai.find("NPXS10015", "yamt.suprx") ~= nil
	local yamt_files = files.exists("ur0:tai/yamt.skprx") or files.exists("ur0:tai/yamt_helper.skprx") or files.exists("ur0:tai/yamt.suprx") or files.exists("ur0:tai/yamt.cfg")
	return storage_mgr, (yamt_kernel or yamt_helper or yamt_settings or yamt_files)
end

function sd2vita()
	local storage_mgr, yamt = sd2vita_driver_state()
	if storage_mgr and yamt then
		os.dialog("Both StorageMgr and YAMT files or registrations were detected. These drivers are alternatives and must not be active together. AutoPlugin2 has stopped here without changing either driver. Review taiHEN config.txt and the Ensō boot configuration, then remove one driver with its own supported uninstaller.", "SD2Vita Driver Conflict")
		return
	elseif yamt then
		os.dialog("YAMT is already installed. Keep YAMT as your SD2Vita storage driver, or uninstall it with the official YAMT installer before switching to StorageMgr. YAMT Lite and Full manage their mount settings in System Settings > Devices > Storage Devices. AutoPlugin2 will not install StorageMgr over YAMT.", "SD2Vita Driver: YAMT")
		return
	elseif storage_mgr then
		if not files.exists("ur0:tai/storage_config.txt") then files.copy(path_plugins.."storage_config.txt", "ur0:tai") end
		configure()
	else
		os.dialog("No YAMT or StorageMgr driver was detected. You can install StorageMgr from this page. YAMT is the alternative driver and must be installed with its official installer. Use only one SD2Vita driver at a time.", "SD2Vita Driver Selection")
		if os.message("Install StorageMgr as the SD2Vita driver?",1) == 1 then install() end
	end
end
