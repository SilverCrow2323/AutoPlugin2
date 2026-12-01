--[[ 
    PS Vita standalone applications and plugin-management utilities.
    This registry is intentionally separate from plugins.lua:
    VPK applications are not taiHEN modules and must never be passed
    to the plugin installer as .skprx/.suprx payloads.

    Entries marked "discovery_only" have not yet had their exact VPK
    release asset imported and verified in AutoPlugin2.
]]

homebrew_apps = {
    {
        name = "Tweaks/Plugins Installer",
        author = "badmanwazzy37",
        version = "1.1",
        type = "plugin_installer",
        title_id = "TWKS00001",
        vpk = "tweaks_installer.vpk",
        plugin = "tweaks.suprx",
        plugin_path = "ur0:tai/tweaks.suprx",
        section = "NPXS10015",
        load_order = "first",
        config = "ur0:data/tweaks/config.txt",
        log = "ur0:data/tweaks/log.txt",
        firmware = "HENkaku / h-encore / HENlo / Ensō",
        source = "https://github.com/chazzarchibald-ops/vita-tweaks-plugins",
        release = "https://store.brewology.com/vita/tweaks-plugins-installer/",
        status = "discovery_only",
        description = "Installs and updates Tweaks/Plugins, a Settings user plugin that consolidates installed plugins' settings pages and can toggle taiHEN config entries."
    },
    {
        name = "COCKPIT",
        author = "ghostmeson",
        version = "1.04",
        type = "standalone_config_manager",
        title_id = "COCKPIT01",
        vpk = "cockpit-v01.04-b172.vpk",
        sha256 = "6f4937e3f7881c308c297949f68aca52c7cd8a0fa85614cd8f9417fdd4721fec",
        firmware = "PS Vita 3.65 + permanent Ensō",
        pstv = false,
        unsafe_homebrew = true,
        source = "https://github.com/ghostmeson/vitacockpit",
        release = "https://store.brewology.com/vita/cockpit/",
        status = "discovery_only",
        description = "Standalone taiHEN config manager with staged changes, current/next-boot state, original/session/undo restore points and live system readout. Installs no taiHEN plugin of its own."
    },
    {
        name = "Vita Homebrew Browser",
        author = "VitaDB community",
        type = "homebrew_store",
        source = "https://vhbb.download/",
        status = "discovery_only",
        description = "Native VitaDB homebrew browser and downloader. Requires Unsafe Homebrew access to install downloaded applications."
    },
    {
        name = "Better Homebrew Browser",
        author = "Ibrahim778",
        version = "1.46",
        type = "homebrew_store",
        title_id = "BHBB00001",
        vpk = "BetterHomebrewBrowser.vpk",
        source = "https://github.com/Ibrahim778/BetterHomebrewBrowser",
        release = "https://store.brewology.com/vita/better-homebrew-browser/",
        status = "discovery_only",
        experimental = true,
        description = "PAF-based homebrew store client browsing CBPS-DB and VitaDB with background downloads. The 1.46 listing explicitly marks the build untested/open beta."
    },
    {
        name = "VitaDB Downloader",
        type = "homebrew_store",
        source = "https://www.psx-place.com/resources/categories/utilities-apps.35/",
        status = "discovery_only",
        description = "Official VitaDB client for browsing and installing homebrew."
    },
    {
        name = "Custom Boot Splash Manager / CBS-Manager",
        author = "SKGleba",
        version = "3.1",
        type = "legacy_boot_manager",
        vpk = "cbs_manager.vpk",
        source = "https://github.com/SKGleba/CBS-Manager",
        release = "https://www.gamebrew.org/Custom_Boot_Splash_Manager_Vita",
        status = "legacy",
        successor = "vita-bootanim",
        writes = {"Ensō boot configuration", "taiHEN config.txt"},
        data_paths = {"ur0:tai/boot_splash.img", "ur0:tai/boot_animation.img", "ur0:tai/lboot_animation.img"},
        description = "Legacy boot splash/animation manager. Upstream repository is archived and explicitly recommends vita-bootanim instead."
    },
    {
        name = "vita-bootanim",
        author = "SKGleba",
        version = "1.1",
        type = "boot_animation_installer",
        title_id = "SKGVBANIM",
        vpk = "vbanim.vpk",
        animation_file = "ur0:tai/boot.rcf",
        firmware = "Ensō 3.60-3.73 (tested 3.65)",
        source = "https://github.com/SKGleba/VitaTools/tree/main/vita-bootanim/source",
        release = "https://store.brewology.com/vita/vita-bootanim/",
        status = "discovery_only",
        successor_of = "Custom Boot Splash Manager / CBS-Manager",
        description = "Installs the boot animation plugin; animations are generated on PC with mkanim, ImageMagick and gzip."
    },
    {
        name = "VITAPluginsManager",
        author = "STLcardsWS",
        version = "0.6",
        type = "legacy_per_title_plugin_manager",
        source = "https://www.psx-place.com/resources/vita-plugins-manager.406/",
        status = "legacy",
        description = "Old Vitamin/Mai per-title manager using game.txt and ux0:/plugins folders; not a modern taiHEN global plugin manager."
    },
    {
        name = "VitaForge",
        author = "josephinoo",
        version = "0.1.16",
        type = "homebrew_store_and_plugin_manager",
        title_id = "VITAFORGE",
        vpk = "vitaforge.vpk",
        sha256 = "d93a051634fb23d54e01ac30f19ab49a49c0b48aeff38d96992aa3cd5ae7ce7a",
        release = "https://github.com/josephinoo/vitaForge/releases/tag/v0.1.16",
        source = "https://github.com/josephinoo/vitaForge",
        plugin_manager_beta = true,
        status = "discovery_only",
        description = "Native Rust homebrew catalogue and installer for Vita, PSP and PS1 content. Includes taiHEN plugin installation and a beta plugin manager with config backups, safe module updates, dependency warnings and import/export profiles; back up config.txt before using plugin management."
    },
    {
        name = "VitaTweakBox",
        author = "BenMitnicK / BMK-Studio",
        version = "3.1",
        type = "standalone_toolbox_with_plugin_manager",
        title_id = "VTBX00001",
        vpk = "VTBX00001-03.10-VitaTweakBox.vpk",
        sha256 = "d8a0a9aa1368b59bf69adcb3759553c421f83f5b164de066f07c3156f6b978e4",
        release = "https://github.com/BMK-Studio/VitaTweakBox/releases/tag/3.1",
        source = "https://github.com/BMK-Studio/VitaTweakBox",
        status = "discovery_only",
        description = "Modified VitaShell-based toolbox with integrated Plugin Manager and Theme Manager, file viewers, book reader, music player and HomebrewUpdate/HomebrewPatch integration."
    },
    {
        name = "HomeBrewUpdate (BMK Studio)",
        author = "BenMitnicK / BMK-Studio",
        version = "1.6",
        type = "taihen_user_plugin",
        module = "HomebrewUpdate.suprx",
        module_path = "ur0:tai/HomebrewUpdate.suprx",
        section = "main",
        release_asset = "https://github.com/BMK-Studio/HomeBrewUpdate/releases/download/1.6/HomebrewUpdate.suprx",
        sha256 = "dd28b10904799be27c7cbe834d0f538a33a8d99440b9dfe82710e382424845c1",
        settings_file = "ux0:data/HomebrewUpdater/setting.ini",
        requires_compatible_app_manifest = "sce_sys/homebrew_update.ini",
        source = "https://github.com/BMK-Studio/HomeBrewUpdate",
        status = "discovery_only",
        description = "User plugin providing LiveArea update checks, Vita download-manager transfers, VPK integrity/app/version verification and installation for homebrew whose developers ship the required homebrew_update.ini manifest."
    },
    {
        name = "VitaHomebrewUpdate (zm2283145)",
        author = "zm2283145",
        version = "1.0.1",
        type = "taihen_user_plugin",
        module = "vita-homebrew-update.suprx",
        module_path = "ur0:tai/vita-homebrew-update.suprx",
        section_options = {"main", "ALL", "title_id"},
        release = "https://store.brewology.com/vita/vitahomebrewupdate/",
        source = "https://store.brewology.com/vita/vitahomebrewupdate/",
        status = "discovery_only",
        description = "Separate homebrew update-notification plugin. Do not merge its identity or release history with BMK-Studio HomeBrewUpdate."
    },
    {
        name = "VitaUSBStream",
        author = "BenMitnicK / BMK-Studio",
        version = "1.4",
        type = "standalone_usb_streaming_app_with_plugin",
        title_id = "VUSC00001",
        vpk = "VUSC00001-01.40-VitaUSBStream.vpk",
        sha256 = "a4c95719e98e5cd9bb5cef8190c30d5c5c077dc2d7ee4567cc74c0ddd67c99c0",
        release = "https://github.com/BMK-Studio/VitaUSBStream/releases/tag/1.4",
        source = "https://github.com/BMK-Studio/VitaUSBStream",
        replaces = {"udcd_uvc.skprx", "legacy UDCD-UVC audio bridge"},
        status = "discovery_only",
        experimental = true,
        description = "All-in-one VPK for USB UVC video and UAC audio streaming, with camera/microphone modes and automatic installation/update of its kernel plugin. Beta; remove old UDCD-UVC/audio-bridge config lines before installing. Passive startup improves coexistence, but never load a legacy replacement alongside it."
    },

    {
        name = "NestFolder",
        author = "Rinnegatamante",
        version = "1.0.3",
        type = "standalone_livearea_utility",
        title_id = "NESTF0001",
        vpk = "nestfolder.vpk",
        firmware = "3.60-3.74",
        release = "https://store.brewology.com/vita/nestfolder/",
        source = "https://store.brewology.com/vita/nestfolder/",
        status = "discovery_only",
        description = "Standalone VPK adding nested folders to LiveArea. Not a taiHEN plugin and must remain in the application catalogue."
    },
    {
        name = "Caffeine for Vita Installer",
        author = "M-Essa11",
        version = "1.0.1",
        type = "vpk_plugin_installer",
        title_id = "CFNE00001",
        vpk = "CaffeineForVita.vpk",
        installs_plugin = "caffeine.suprx",
        plugin_asset = "caffeine.png",
        plugin_destination = "ur0:QuickMenuReborn/",
        requires = {"QuickMenuReborn 2.5"},
        conflicts = {"NoSleep"},
        install_modes = {"vpk_installer", "autoplugin_direct"},
        direct_install_status = "needs_payload_audit",
        release = "https://store.brewology.com/vita/caffeine-for-vita/",
        source = "https://store.brewology.com/vita/caffeine-for-vita/",
        status = "discovery_only",
        description = "Installer VPK for the QuickMenuReborn sleep-prevention toggle. AutoPlugin2 direct mode must reproduce plugin and icon placement and validate QuickMenuReborn 2.5."
    },
    {
        name = "FTP for Vita Installer",
        author = "M-Essa11",
        version = "1.0.0",
        type = "vpk_plugin_installer",
        title_id = "FTPV00001",
        vpk = "FTPForVita.vpk",
        installs_plugin = "FTPForVita.suprx",
        plugin_asset = "ftp_for_vita.png",
        plugin_destination = "ur0:QuickMenuReborn/",
        requires = {"QuickMenuReborn 2.5"},
        conflicts = {"ftpeverywhere.suprx"},
        install_modes = {"vpk_installer", "autoplugin_direct"},
        direct_install_status = "needs_payload_audit",
        release = "https://store.brewology.com/vita/ftp-for-vita/",
        source = "https://store.brewology.com/vita/ftp-for-vita/",
        status = "discovery_only",
        description = "Installer VPK for a Quick Menu FTP toggle. Both FTP Everywhere and FTP for Vita use TCP port 1337; direct mode requires the exact plugin and icon payloads."
    },
    {
        name = "Apollo Save Tool",
        version = "2.4.0",
        type = "standalone_save_manager",
        source = "https://www.psx-place.com/resources/categories/utilities-apps.35/",
        status = "discovery_only",
        description = "Save-game management utility."
    }
}
