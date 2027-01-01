Unicode true
!ifndef VERSION
!define VERSION "1.0.0"
!endif
Name "Fengus"
OutFile "Fengus-Windows-x86-Setup.exe"
InstallDir "$LOCALAPPDATA\Programs\Fengus"
InstallDirRegKey HKCU "Software\Fengus" "InstallDir"
RequestExecutionLevel user
SetCompressor /SOLID lzma
BrandingText "Fengus ${VERSION}"

VIProductVersion "${VERSION}.0"
VIAddVersionKey "ProductName" "Fengus"
VIAddVersionKey "CompanyName" "PortalTeam Studios"
VIAddVersionKey "FileDescription" "Fengus setup"
VIAddVersionKey "FileVersion" "${VERSION}"
VIAddVersionKey "ProductVersion" "${VERSION}"

!include "MUI2.nsh"
!include "FileFunc.nsh"

!define MUI_ABORTWARNING
!define MUI_FINISHPAGE_RUN "$INSTDIR\game.exe"
!define MUI_FINISHPAGE_RUN_TEXT "Launch Fengus"
!define MUI_FINISHPAGE_LINK "PortalTeam Studios"
!define MUI_FINISHPAGE_LINK_LOCATION "https://github.com/PortalTeam-Studios"

!insertmacro MUI_PAGE_WELCOME
!insertmacro MUI_PAGE_LICENSE "Fengus\README.txt"
!insertmacro MUI_PAGE_DIRECTORY
!insertmacro MUI_PAGE_INSTFILES
!insertmacro MUI_PAGE_FINISH

!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES

!insertmacro MUI_LANGUAGE "English"


Function .onInit
    Call CheckFengusRunning
FunctionEnd

Function CheckFengusRunning
    nsExec::ExecToStack 'cmd /c tasklist /NH | findstr /I /C:"fengus-launcher.exe" /C:"fengus-host.exe" /C:"mcpelauncher-client.exe" /C:"game.exe" >nul'
    Pop $0
    Pop $1
    StrCmp $0 "0" 0 done
check:
    MessageBox MB_RETRYCANCEL|MB_ICONEXCLAMATION "Fengus is currently running. Close the game and launcher completely, then click Retry." IDRETRY recheck
    Abort
recheck:
    nsExec::ExecToStack 'cmd /c tasklist /NH | findstr /I /C:"fengus-launcher.exe" /C:"fengus-host.exe" /C:"mcpelauncher-client.exe" /C:"game.exe" >nul'
    Pop $0
    Pop $1
    StrCmp $0 "0" check
done:
FunctionEnd

Section "Fengus" SecMain
    SectionIn RO
    SetOutPath "$INSTDIR"
    File /r "Fengus\*.*"
    WriteUninstaller "$INSTDIR\uninstall.exe"
    WriteRegStr HKCU "Software\Fengus" "InstallDir" "$INSTDIR"
    CreateDirectory "$SMPROGRAMS\Fengus"
    CreateShortcut "$SMPROGRAMS\Fengus\Fengus.lnk" "$INSTDIR\game.exe" "" "$INSTDIR\game.exe" 0
    CreateShortcut "$SMPROGRAMS\Fengus\Uninstall.lnk" "$INSTDIR\uninstall.exe"
    CreateShortcut "$DESKTOP\Fengus.lnk" "$INSTDIR\game.exe" "" "$INSTDIR\game.exe" 0
SectionEnd

Section "Uninstall"
    Delete "$DESKTOP\Fengus.lnk"
    Delete "$SMPROGRAMS\Fengus\Fengus.lnk"
    Delete "$SMPROGRAMS\Fengus\Uninstall.lnk"
    RMDir "$SMPROGRAMS\Fengus"
    RMDir /r "$INSTDIR"
    DeleteRegKey HKCU "Software\Fengus"
    DeleteRegKey HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\Fengus"
SectionEnd

Function .onInstSuccess
    ${GetSize} "$INSTDIR" "/S=0K" $0 $1 $2
    WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\Fengus" "DisplayName" "Fengus"
    WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\Fengus" "DisplayVersion" "${VERSION}"
    WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\Fengus" "Publisher" "PortalTeam Studios"
    WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\Fengus" "DisplayIcon" "$INSTDIR\game.exe"
    WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\Fengus" "InstallLocation" "$INSTDIR"
    WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\Fengus" "UninstallString" '"$INSTDIR\uninstall.exe"'
    WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\Fengus" "QuietUninstallString" '"$INSTDIR\uninstall.exe" /S'
    WriteRegDWORD HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\Fengus" "NoModify" 1
    WriteRegDWORD HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\Fengus" "NoRepair" 1
    WriteRegDWORD HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\Fengus" "EstimatedSize" "$0"
FunctionEnd
