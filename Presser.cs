using Godot;
using System;
using System.Runtime.InteropServices;

public partial class Presser : Node
{
	[DllImport("user32.dll", SetLastError = true)]
	public static extern void keybd_event(byte bVk, byte bScan, uint dwFlags, UIntPtr dwExtraInfo);
	
	[DllImport("user32.dll", SetLastError = true)]
	public static extern void mouse_event(uint dwFlags, int dx, int dy, uint dwData, UIntPtr dwExtraInfo);
	
	public void pressKey(byte keyCode, uint flags)
	{
		keybd_event(keyCode, 0, flags, UIntPtr.Zero); 
	}
	public void pressMouse(uint flags)
	{
		mouse_event(flags, 0, 0, 0, UIntPtr.Zero);
	}

}
