/* asmui_svg.h - Bilder und Oberflächen aus SVG für AsmUI 1.6.1, C und C++, Windows x64

   Erzeugt von tools\Build.ps1. Jede Funktion heißt wie in Referenz.md, statt AUISvg::Load() also AUISvg_Load().

   Linken mit asmui.lib und asmui_svg.lib oder, bei MinGW, direkt mit den DLLs. asmui.dll und asmui_svg.dll müssen aus
   derselben Version stammen, sonst liefert hier alles 0 und AUI_LastError() AUI_ErrorCode_WrongVersion. */

#ifndef ASMUI_SVG_H
#define ASMUI_SVG_H

#include "asmui.h"

#ifdef __cplusplus
extern "C" {
#endif

/* Der Text von AUISvg_Report() gehört AsmUI und gilt bis zum nächsten Aufruf davon. Er ist nie NULL. */
__declspec(dllimport) intptr_t AUISvg_GuiControl(intptr_t gui, const wchar_t *name);
__declspec(dllimport) int32_t AUISvg_GuiHeight(intptr_t gui);
__declspec(dllimport) intptr_t AUISvg_GuiLoad(intptr_t view, const wchar_t *file);
__declspec(dllimport) intptr_t AUISvg_GuiParse(intptr_t view, const wchar_t *svg);
__declspec(dllimport) int32_t AUISvg_GuiWidth(intptr_t gui);
__declspec(dllimport) intptr_t AUISvg_Load(const wchar_t *file);
__declspec(dllimport) intptr_t AUISvg_Parse(const wchar_t *svg);
__declspec(dllimport) const wchar_t *AUISvg_Report(void);

#ifdef __cplusplus
}
#endif

#endif
