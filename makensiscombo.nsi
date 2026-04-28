# Note: AMD64DIR and x86DIR must be passed to the compiler

!delfile /nonfatal "${AMD64DIR}\NSIS.exe"

!ifndef VER_MAJOR
!define /ReDef /Math VER_MAJOR ${NSIS_PACKEDVERSION} >>> 24
!define /ReDef /IntFmt VER_MAJOR "%X" ${VER_MAJOR}
!define /ReDef /Math VER_MINOR ${NSIS_PACKEDVERSION} & 0xff000
!define /ReDef /Math VER_MINOR ${VER_MINOR} >>> 12
!define /ReDef /IntFmt VER_MINOR "%X" ${VER_MINOR}
!endif
!searchreplace VERSION ${NSIS_VERSION} "v" ""

!cd "${AMD64DIR}\Examples"
!include "makensis.nsi"

!macro ForEach items sep precode postcode
!undef /noerrors _tmp_ForEach_Item
!undef /noerrors _tmp_ForEach_Rest
!searchparse /ignorecase /noerrors `${items}` "" _tmp_ForEach_Item `${sep}` _tmp_ForEach_Rest
!ifdef _tmp_ForEach_Item
${precode}`${_tmp_ForEach_Item}`${postcode}
!endif
!ifdef _tmp_ForEach_Rest
!insertmacro ForEach `${_tmp_ForEach_Rest}` `${sep}` `${precode}` `${postcode}`
!endif
!macroend

!include LogicLib.nsh

Section -Hybrid
  SetDetailsPrint textonly
  DetailPrint "Finalizing"
  SetDetailsPrint listonly

  SetOutPath $InstDir\Bin
  File "${x86DIR}\Bin\RegTool-x86.bin"
  
  SetOutPath $InstDir\Stubs
  !macro AddArchStubs method srcdir
    File "${srcdir}\Stubs\${method}_solid-x86-ansi"
    File "${srcdir}\Stubs\${method}_solid-x86-unicode"
    File "${srcdir}\Stubs\${method}-x86-ansi"
    File "${srcdir}\Stubs\${method}-x86-unicode"
  !macroend
  !insertmacro ForEach bzip2|lzma|zlib | '!insertmacro AddArchStubs ' ' "${x86DIR}"'


  !macro AddArchPlugin name
    SetOutPath $InstDir\PlugIns\x86-ansi
    File "${x86DIR}\PlugIns\x86-ansi\${name}.dll"
    SetOutPath $InstDir\PlugIns\x86-unicode
    File "${x86DIR}\PlugIns\x86-unicode\${name}.dll"
  !macroend
  !macro AddArchPluginFromSection sid
    ${If} ${SectionIsSelected} ${${sid}}
      !searchReplace /ignorecase sid ${sid} "SecPlugins" ""
      !searchReplace /ignorecase sid ${sid} "SplashT" "AdvSplash"
      !searchReplace /ignorecase sid ${sid} "IO" "InstallOptions"
      !searchReplace /ignorecase sid ${sid} "Dialogs" "nsDialogs"
      !insertmacro AddArchPlugin ${sid}
    ${EndIf}
  !macroend
  !insertmacro ForEach "SecPluginsBanner SecPluginsLangDLL SecPluginsnsExec SecPluginsSplash SecPluginsSplashT SecPluginsSystem SecPluginsMath SecPluginsDialer SecPluginsIO SecPluginsDialogs SecPluginsStartMenu SecPluginsBgImage SecPluginsUserInfo SecPluginsNSISDL SecPluginsVPatch" " " '!insertmacro AddArchPluginFromSection ' ''
  !insertmacro AddArchPlugin TypeLib

  Goto +2
  File "/oname=src.nsi" "${__FILEDIR__}\${__FILE__}"

  SetDetailsPrint both
SectionEnd

!macro AppendInfo name nsisdir outfile
!tempfile AppendInfo_tmpfile
!system '"${nsisdir}\makensis" /HDRINFO >> "${AppendInfo_tmpfile}"'
!searchparse /noerrors /file "${AppendInfo_tmpfile}" "NSIS_SOURCE_DATE_EPOCH=" TMP_EPOCH ","
!searchparse /noerrors /file "${AppendInfo_tmpfile}" "NSIS_PACKEDVERSION=" TMP_PACKEDVERSION ","
!delfile "${AppendInfo_tmpfile}"
!undef AppendInfo_tmpfile
!appendfile "${outfile}" "${name}"
!if "${TMP_PACKEDVERSION}0" > 0
!appendfile "${outfile}" " ${TMP_PACKEDVERSION}"
!endif
!if "${TMP_EPOCH}0" > 0
!appendfile "${outfile}" " Epoch=${TMP_EPOCH}"
!endif
!appendfile "${outfile}" "$\n"
!macroend

!tempfile tmpfile
!insertmacro AppendInfo "x86" "${x86DIR}" "${tmpfile}"
!insertmacro AppendInfo "AMD64" "${AMD64DIR}" "${tmpfile}"
PEAddResource "${tmpfile}" "Text" "#1"
!delfile "${tmpfile}"
!undef tmpfile
