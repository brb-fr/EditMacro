using Godot;
using System;
using System.Runtime.InteropServices;

public partial class Tray : Node
{
    [DllImport("user32.dll")]
    private static extern bool ShowWindow(IntPtr hWnd, int nCmdShow); // 0 hide, 5 show

    bool hidden = false;

    PopupMenu menu;
    StatusIndicator trayIcon;

    public override void _Ready()
    {
        GetTree().AutoAcceptQuit = false;
        menu = GetNode<PopupMenu>("TrayMenu");
        trayIcon = GetNode<StatusIndicator>("StatusIndicator");
        menu.Connect("id_pressed", new Callable(this, "OnButtonPressed"));
        trayIcon.Connect("pressed", new Callable(this, "OnTrayIconPressed"));
    }
    public override void _Notification(int what)
    {
        if (what == 1006)
        {
            HideGodotWindow();
        }
    }

    private void OnTrayIconPressed(int mouse_button, Vector2 position)
    {
        ShowGodotWindow();
        DisplayServer.WindowMoveToForeground();
    }
    private void OnButtonPressed(int id) 
    {
        switch (id)
        {
            case 1:
                GetTree().Quit();
                break;
            case 0:
                if (hidden)
                {
                    ShowGodotWindow();
                    DisplayServer.WindowMoveToForeground();
                }
                else
                {
                    HideGodotWindow();
                }
                break;
        }
    }
    public void HideGodotWindow()
    {
        hidden = true;
        long window = DisplayServer.WindowGetNativeHandle(DisplayServer.HandleType.WindowHandle);
        if (new IntPtr(window) == IntPtr.Zero) return;
        ShowWindow(new IntPtr(window), 0);
    }
    public void ShowGodotWindow()
    {
        hidden = false;
        long window = DisplayServer.WindowGetNativeHandle(DisplayServer.HandleType.WindowHandle);
        if (new IntPtr(window) == IntPtr.Zero) return;
        ShowWindow(new IntPtr(window), 5);
    }
}