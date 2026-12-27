// AsmUI_Svg.cs - Bilder und Oberflächen aus SVG für AsmUI 1.6.1, C# und andere .NET-Sprachen, Windows x64
//
// Erzeugt von tools\Build.ps1, zusammen mit AsmUI.cs übersetzen. Jede Funktion heißt wie in Referenz.md, statt
// AUISvg::Load() also AUISvg.Load(). asmui.dll und asmui_svg.dll gehören neben das Programm und müssen aus derselben
// Version stammen, sonst liefert hier alles 0 und AUI.LastError() AUI.ErrorCode_WrongVersion.

using System;
using System.Runtime.InteropServices;

public static class AUISvg
{
    // IntPtr steht für Handles
    public static IntPtr GuiControl(IntPtr gui, string name) { return Native.GuiControl(gui, name); }
    public static int GuiHeight(IntPtr gui) { return Native.GuiHeight(gui); }
    public static IntPtr GuiLoad(IntPtr view, string file) { return Native.GuiLoad(view, file); }
    public static IntPtr GuiParse(IntPtr view, string svg) { return Native.GuiParse(view, svg); }
    public static int GuiWidth(IntPtr gui) { return Native.GuiWidth(gui); }
    public static IntPtr Load(string file) { return Native.Load(file); }
    public static IntPtr Parse(string svg) { return Native.Parse(svg); }
    public static string Report() { return Text(Native.Report()); }

    // Der Text gehört AsmUI, .NET bekommt eine Kopie
    static string Text(IntPtr text)
    {
        return text == IntPtr.Zero ? "" : Marshal.PtrToStringUni(text);
    }

    static class Native
    {
        const string Dll = "asmui_svg.dll";

        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUISvg_GuiControl")]
        public static extern IntPtr GuiControl(IntPtr gui, string name);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUISvg_GuiHeight")]
        public static extern int GuiHeight(IntPtr gui);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUISvg_GuiLoad")]
        public static extern IntPtr GuiLoad(IntPtr view, string file);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUISvg_GuiParse")]
        public static extern IntPtr GuiParse(IntPtr view, string svg);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUISvg_GuiWidth")]
        public static extern int GuiWidth(IntPtr gui);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUISvg_Load")]
        public static extern IntPtr Load(string file);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUISvg_Parse")]
        public static extern IntPtr Parse(string svg);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUISvg_Report")]
        public static extern IntPtr Report();
    }
}
