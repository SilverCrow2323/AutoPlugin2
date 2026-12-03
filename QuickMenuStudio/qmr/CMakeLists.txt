cmake_minimum_required(VERSION 3.16)
if(NOT DEFINED CMAKE_TOOLCHAIN_FILE)
  set(CMAKE_TOOLCHAIN_FILE "$ENV{VITASDK}/share/vita.toolchain.cmake" CACHE PATH "VitaSDK toolchain")
endif()
include("$ENV{VITASDK}/share/vita.cmake" REQUIRED)
project(quickmenu_studio_qmr C ASM)
add_executable(quickmenu_studio_qmr main.c qmr_imports.S)
target_include_directories(quickmenu_studio_qmr PRIVATE
  "${CMAKE_CURRENT_SOURCE_DIR}/include"
)
target_compile_options(quickmenu_studio_qmr PRIVATE -Wall -Wextra -Werror=implicit-function-declaration -O2)
target_link_options(quickmenu_studio_qmr PRIVATE -nostdlib)
target_link_libraries(quickmenu_studio_qmr
  SceIofilemgr_stub
  SceLibKernel_stub
)
vita_create_self(quickmenu_studio_qmr.suprx quickmenu_studio_qmr CONFIG quickmenu_studio_qmr.yml UNSAFE)
