#pragma once

// 版本号的唯一出处：App.rc 包含本文件生成 App.res，打包时 AppxManifest.xml 的 Version 也从这里读取
#define VER_MAJOR 0
#define VER_MINOR 1
#define VER_BUILD 5
#define VER_REVISION 0

#define _STR(x) #x
#define VER_STR(x) _STR(x)

#define FILE_VER_NUM VER_MAJOR, VER_MINOR, VER_BUILD, VER_REVISION
#define FILE_VER_STR                                                           \
  VER_STR(VER_MAJOR)                                                           \
  "." VER_STR(VER_MINOR) "." VER_STR(VER_BUILD) "." VER_STR(VER_REVISION)
#define PROD_VER_NUM FILE_VER_NUM
#define PROD_VER_STR FILE_VER_STR
