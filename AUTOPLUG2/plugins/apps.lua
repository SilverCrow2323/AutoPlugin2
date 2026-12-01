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
        title_id = "VHBB00001",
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
        name = "VitaTweakBox",
        version = "3.0",
        type = "standalone_toolbox",
        source = "https://www.psx-place.com/resources/?prefix_id=6",
        status = "discovery_only",
        description = "All-in-one PS Vita toolbox VPK listed by PSX-Place."
    },
    {
        name = "HomebrewUpdate",
        version = "1.4",
        type = "homebrew_update_plugin",
        source = "https://www.psx-place.com/resources/?prefix_id=6",
        status = "discovery_only",
        description = "taiHEN user plugin adding update support to compatible homebrew applications; exact module path and compatibility list still require source audit."
    },
    {
        name = "VitaUSBStream",
        version = "1.10",
        type = "usb_streaming_plugin",
        source = "https://www.psx-place.com/resources/?prefix_id=6",
        status = "discovery_only",
        conflicts_to_review = {"vitastream", "UDCD UVC"},
        description = "USB audio/video streaming plugin. Must be compared with vitastream and UDCD UVC for overlapping hooks and mutual exclusion before installation is offered."
    },
    {
        name = "OpenNow Vita",
        version = "0.3.0",
        type = "standalone_streaming_app",
        source = "https://www.psx-place.com/resources/?prefix_id=6",
        status = "discovery_only",
        description = "Native GeForce NOW client for PS Vita."
    },
    {
        name = "GreenVita",
        version = "0.1.8",
        type = "standalone_streaming_app",
        source = "https://www.psx-place.com/resources/?prefix_id=6",
        status = "discovery_only",
        description = "Xbox Cloud Gaming client for PS Vita."
    },
    {
        name = "VivoTube",
        version = "1.3.3",
        type = "standalone_media_app",
        source = "https://www.psx-place.com/resources/",
        status = "discovery_only",
        description = "Unofficial YouTube client for PS Vita."
    },
    {
        name = "ViTube Music",
        version = "1.3",
        type = "standalone_media_app",
        source = "https://www.psx-place.com/resources/",
        status = "discovery_only",
        description = "YouTube Music client for PS Vita."
    },
    {
        name = "RetroFlow Launcher",
        type = "standalone_launcher",
        source = "https://www.psx-place.com/resources/categories/utilities-apps.35/",
        status = "discovery_only",
        description = "Launcher and frontend for retro games and homebrew."
    },
    {
        name = "SwitchView UI",
        type = "standalone_shell_customization",
        source = "https://www.psx-place.com/resources/categories/utilities-apps.35/",
        status = "discovery_only",
        description = "Shell/launcher customization application."
    },
    {
        name = "Custom Themes Manager",
        type = "standalone_theme_manager",
        source = "https://www.psx-place.com/resources/categories/utilities-apps.35/",
        status = "discovery_only",
        description = "Browse and install custom LiveArea themes."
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
