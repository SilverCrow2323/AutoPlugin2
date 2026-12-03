#include <psp2/types.h>
#include <psp2/appmgr.h>
#include <psp2/io/fcntl.h>
#include <psp2/io/stat.h>
#include <psp2/kernel/clib.h>
#include <psp2/kernel/modulemgr.h>
#include <taihen.h>

#define QMS_VERSION "0.1.0"
#define QMS_CATEGORY "/CONFIG/QMSTUDIO"
#define QMS_DISABLED "ur0:data/quickmenu-studio/disabled"
#define QMS_DATA_DIR "ur0:data/quickmenu-studio"
#define LIB_SCELIBKERNEL 0xCAE9ACE6
#define NID_LOAD_START_MODULE 0x2DCC4AFA
#define LIB_SCEPAFMISC 0x3D643CE8
#define NID_LOAD_XML_LAYOUT 0x19FE55A8
#define LIB_SCEREGMGR 0xC436F916
#define NID_REG_GET_INT 0x16DDF3DC
#define NID_REG_SET_INT 0xD72EA399
#define NID_REG_GET_INFO 0x58421DD1
#define LIB_SCEPAFTOPLEVEL 0x4D9A9DD0
#define NID_GET_TEXT 0x19CEFDA7
#define PAGE_MAX 32768
#define EXTRA_MAX 2048

static SceUID g_load_hook = -1, g_xml_hook = -1, g_get_hook = -1, g_set_hook = -1, g_info_hook = -1, g_text_hook = -1;
static tai_hook_ref_t g_load_ref, g_xml_ref, g_get_ref, g_set_ref, g_info_ref, g_text_ref;
static int g_ui_hooked;
static char g_page[PAGE_MAX + EXTRA_MAX];
static const char g_rows[] =
    "<setting_list id=\"qms_settings\" title=\"qms_page_title\" icon=\"tex_spanner\">"
    "<toggle_switch id=\"qms_enabled\" title=\"qms_enabled_title\" icon=\"tex_spanner\" hint=\"qms_enabled_hint\" key=\"" QMS_CATEGORY "/enabled\"/>"
    "<label id=\"qms_info\" title=\"qms_info_title\" description=\"qms_info_text\"/>"
    "</setting_list>";
static unsigned short g_text[8][512];
static int g_text_index;

static int str_eq(const char *a, const char *b) {
    if (!a || !b) return 0;
    while (*a && *b && *a == *b) { ++a; ++b; }
    return *a == *b;
}
static int contains(const char *s, const char *needle) {
    int n = 0;
    if (!s || !needle || !*needle) return 0;
    while (needle[n]) n++;
    for (; *s; ++s) {
        int i = 0;
        while (i < n && s[i] == needle[i]) i++;
        if (i == n) return 1;
    }
    return 0;
}
static int is_ours(const char *category) { return str_eq(category, QMS_CATEGORY); }
static int enabled_now(void) {
    SceIoStat st;
    return sceIoGetstat(QMS_DISABLED, &st) < 0;
}
static int marker_write(void) {
    SceUID fd;
    sceIoMkdir(QMS_DATA_DIR, 0777);
    fd = sceIoOpen(QMS_DISABLED, SCE_O_WRONLY | SCE_O_CREAT | SCE_O_TRUNC, 0777);
    if (fd < 0) return fd;
    sceIoClose(fd);
    return 0;
}
static const char *const_text(const char *id) {
    if (str_eq(id, "qms_page_title")) return "QuickMenu Studio " QMS_VERSION;
    if (str_eq(id, "qms_enabled_title")) return "Enable Quick Menu Studio";
    if (str_eq(id, "qms_enabled_hint")) return "Show or hide the QuickMenuReborn companion. A change takes effect when the companion is loaded again; reboot if it is already resident.";
    if (str_eq(id, "qms_info_title")) return "QuickMenu Studio";
    if (str_eq(id, "qms_info_text")) return "Manage QuickMenuReborn widgets, plugin states, game information, storage, visual controls and configuration recovery from the PS Vita Quick Menu.";
    return 0;
}
static void *to_u16(const char *s) {
    unsigned short *out = g_text[g_text_index++ & 7];
    int i = 0;
    while (s && s[i] && i < 510) { out[i] = (unsigned char)s[i]; i++; }
    out[i] = 0;
    return out;
}
static const char *find_bytes(const char *s, int len, const char *needle) {
    int n = 0, i, j;
    while (needle[n]) n++;
    for (i = 0; i + n <= len; ++i) {
        for (j = 0; j < n && s[i+j] == needle[j]; ++j) {}
        if (j == n) return s + i;
    }
    return 0;
}
static const char *list_close(const char *s, int len, const char *opening) {
    const char *p = find_bytes(s, len, opening);
    const char *end = s + len;
    int depth = 0;
    if (!p) return 0;
    while (p < end) {
        const char *o = find_bytes(p, (int)(end-p), "<setting_list");
        const char *c = find_bytes(p, (int)(end-p), "</setting_list>");
        if (!c) return 0;
        if (o && o < c) { depth++; p = o + 12; }
        else { depth--; if (depth == 0) return c; p = c + 15; }
    }
    return 0;
}
static int insert_rows(void *out, void *buf, int size, void *a4) {
    static const char marker[] = "plugin=\"console_info_plugin\"";
    const char *src = (const char *)buf;
    if (src && size > 0 && size < PAGE_MAX && find_bytes(src, size, marker)) {
        const char *at = list_close(src, size, "<setting_list id=\"id_system\"");
        if (at) {
            int head = (int)(at - src);
            int rowlen = (int)sizeof(g_rows) - 1;
            sceClibMemcpy(g_page, src, head);
            sceClibMemcpy(g_page + head, g_rows, rowlen);
            sceClibMemcpy(g_page + head + rowlen, at, size - head);
            return TAI_CONTINUE(int, g_xml_ref, out, g_page, size + rowlen, a4);
        }
    }
    return TAI_CONTINUE(int, g_xml_ref, out, buf, size, a4);
}
static int reg_get_int(const char *category, const char *name, int *value) {
    if (is_ours(category) && value && str_eq(name, "enabled")) {
        *value = enabled_now();
        return 0;
    }
    return TAI_CONTINUE(int, g_get_ref, category, name, value);
}
static int reg_set_int(const char *category, const char *name, int value) {
    if (is_ours(category) && str_eq(name, "enabled")) {
        if (value) sceIoRemove(QMS_DISABLED);
        else marker_write();
        return 0;
    }
    return TAI_CONTINUE(int, g_set_ref, category, name, value);
}
static int reg_get_info(const char *category, void *info, int unk) {
    if (is_ours(category)) {
        if (info) *(int *)((char *)info + 8) = 0x00040000;
        return 0;
    }
    return TAI_CONTINUE(int, g_info_ref, category, info, unk);
}
static void *get_text(void *arg, char **id) {
    const char *s = (id && *id) ? const_text(*id) : 0;
    if (s) return to_u16(s);
    return TAI_CONTINUE(void *, g_text_ref, arg, id);
}
static SceUID load_start_module(const char *path, SceSize args, void *argp, int flags, void *option, int *status) {
    SceUID ret = TAI_CONTINUE(SceUID, g_load_ref, path, args, argp, flags, option, status);
    if (!g_ui_hooked && path && contains(path, "system_settings_core")) {
        g_ui_hooked = 1;
        g_xml_hook = taiHookFunctionImport(&g_xml_ref, "SceSettings", LIB_SCEPAFMISC, NID_LOAD_XML_LAYOUT, (const void *)insert_rows);
        g_get_hook = taiHookFunctionImport(&g_get_ref, "SceSystemSettingsCore", LIB_SCEREGMGR, NID_REG_GET_INT, (const void *)reg_get_int);
        g_set_hook = taiHookFunctionImport(&g_set_ref, "SceSystemSettingsCore", LIB_SCEREGMGR, NID_REG_SET_INT, (const void *)reg_set_int);
        g_info_hook = taiHookFunctionImport(&g_info_ref, "SceSystemSettingsCore", LIB_SCEREGMGR, NID_REG_GET_INFO, (const void *)reg_get_info);
        g_text_hook = taiHookFunctionImport(&g_text_ref, "SceSystemSettingsCore", LIB_SCEPAFTOPLEVEL, NID_GET_TEXT, (const void *)get_text);
    }
    return ret;
}
int module_start(SceSize args, void *argp) {
    (void)args; (void)argp;
    sceIoMkdir(QMS_DATA_DIR, 0777);
    g_load_hook = taiHookFunctionImport(&g_load_ref, "SceSettings", LIB_SCELIBKERNEL, NID_LOAD_START_MODULE, (const void *)load_start_module);
    return SCE_KERNEL_START_SUCCESS;
}
int module_stop(SceSize args, void *argp) {
    (void)args; (void)argp;
    if (g_text_hook >= 0) taiHookRelease(g_text_hook, g_text_ref);
    if (g_info_hook >= 0) taiHookRelease(g_info_hook, g_info_ref);
    if (g_set_hook >= 0) taiHookRelease(g_set_hook, g_set_ref);
    if (g_get_hook >= 0) taiHookRelease(g_get_hook, g_get_ref);
    if (g_xml_hook >= 0) taiHookRelease(g_xml_hook, g_xml_ref);
    if (g_load_hook >= 0) taiHookRelease(g_load_hook, g_load_ref);
    return SCE_KERNEL_STOP_SUCCESS;
}