cmake_minimum_required(VERSION 3.16)
if(NOT DEFINED CMAKE_TOOLCHAIN_FILE)
  set(CMAKE_TOOLCHAIN_FILE "$ENV{VITASDK}/share/vita.toolchain.cmake" CACHE PATH "VitaSDK toolchain")
endif()
include("$ENV{VITASDK}/share/vita.cmake" REQUIRED)
project(quickmenu_studio_settings C)
add_executable(quickmenu_studio_settings main.c)
target_compile_options(quickmenu_studio_settings PRIVATE -Wall -Wextra -Werror=implicit-function-declaration -O2)
target_link_options(quickmenu_studio_settings PRIVATE -nostdlib)
target_link_libraries(quickmenu_studio_settings
  taihen_stub
  SceIofilemgr_stub
  SceLibKernel_stub
)
vita_create_self(quickmenu_studio_settings.suprx quickmenu_studio_settings CONFIG quickmenu_studio_settings.yml UNSAFE)
