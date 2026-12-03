# QuickMenuReborn API provenance

The companion uses the public widget API from Ibrahim778/QuickMenuReborn, branch `vdsuite`.

- Header: `src/quickmenureborn/qm_reborn.h`
- Type definitions: `src/quickmenureborn/c_types.h`
- Sample module: `sample_plugin/src/main.c`
- Build example: `sample_plugin/CMakeLists.txt`

The API's own usage guide states that QuickMenuReborn widgets are userland integrations and that kernel plugins need a separate userland bridge. QuickMenu Studio therefore does not call kernel-plugin functions from this SUPRX.
