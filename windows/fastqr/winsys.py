"""Integracja z Windowsem: skróty globalne, schowek, autostart, jedna kopia programu.

Wszystko przez WinAPI (ctypes) i pywin32. Poza Windowsem (np. przy pracy nad kodem na Macu)
skróty i autostart są niedostępne, a schowek działa przez Tk, tylko dla tekstu.
"""

from __future__ import annotations

import io
import sys
import threading
from typing import Callable, Optional

from .shortcut import Shortcut

IS_WINDOWS = sys.platform == "win32"

if IS_WINDOWS:
    import ctypes
    from ctypes import wintypes

    user32 = ctypes.WinDLL("user32", use_last_error=True)
    kernel32 = ctypes.WinDLL("kernel32", use_last_error=True)
    user32.RegisterHotKey.argtypes = [wintypes.HWND, ctypes.c_int, wintypes.UINT, wintypes.UINT]
    user32.UnregisterHotKey.argtypes = [wintypes.HWND, ctypes.c_int]
    user32.GetMessageW.argtypes = [ctypes.POINTER(wintypes.MSG), wintypes.HWND, wintypes.UINT, wintypes.UINT]
    user32.PostThreadMessageW.argtypes = [wintypes.DWORD, wintypes.UINT, wintypes.WPARAM, wintypes.LPARAM]
    user32.GetKeyState.argtypes = [ctypes.c_int]
    user32.GetKeyState.restype = ctypes.c_short
    user32.SetForegroundWindow.argtypes = [wintypes.HWND]
    user32.GetParent.argtypes = [wintypes.HWND]
    user32.GetParent.restype = wintypes.HWND
    kernel32.CreateMutexW.argtypes = [ctypes.c_void_p, wintypes.BOOL, wintypes.LPCWSTR]
    kernel32.CreateMutexW.restype = wintypes.HANDLE

MOD_NOREPEAT = 0x4000
WM_HOTKEY, WM_QUIT = 0x0312, 0x0012
ERROR_HOTKEY_ALREADY_REGISTERED = 1409
ERROR_ALREADY_EXISTS = 183


# ---------- skróty globalne ----------

class HotKeys:
    """Skróty działające w każdym programie (RegisterHotKey).

    Windows wiąże skrót z wątkiem, który go zarejestrował, i wrzuca WM_HOTKEY do jego kolejki.
    Dlatego skróty mają własny wątek z pętlą GetMessage. Zmiana skrótów = nowy wątek.
    """

    def __init__(self, on_action: Callable[[str], None]) -> None:
        self.on_action = on_action
        self._thread: Optional[threading.Thread] = None
        self._thread_id = 0

    def apply(self, shortcuts: dict[str, Optional[Shortcut]]) -> dict[str, str]:
        """Rejestruje skróty od nowa. Zwraca problemy: akcja -> opis (np. skrót zajęty)."""
        self.stop()
        wanted = {a: s for a, s in shortcuts.items() if s is not None}
        if not IS_WINDOWS or not wanted:
            return {}
        problems: dict[str, str] = {}
        ready = threading.Event()
        actions = list(wanted)

        def loop() -> None:
            self._thread_id = kernel32.GetCurrentThreadId()
            registered = []
            for number, action in enumerate(actions, start=1):
                s = wanted[action]
                if user32.RegisterHotKey(None, number, s.mods | MOD_NOREPEAT, s.vk):
                    registered.append(number)
                else:
                    code = ctypes.get_last_error()
                    problems[action] = (f"{s.label} jest już zajęty przez inny program. Wybierz inny skrót."
                                        if code == ERROR_HOTKEY_ALREADY_REGISTERED
                                        else f"Nie udało się ustawić {s.label} (błąd {code}).")
            ready.set()
            msg = wintypes.MSG()
            try:
                while user32.GetMessageW(ctypes.byref(msg), None, 0, 0) > 0:
                    if msg.message == WM_HOTKEY and 1 <= msg.wParam <= len(actions):
                        self.on_action(actions[msg.wParam - 1])
            finally:
                for number in registered:
                    user32.UnregisterHotKey(None, number)

        self._thread = threading.Thread(target=loop, name="hotkeys", daemon=True)
        self._thread.start()
        ready.wait(2)
        return problems

    def stop(self) -> None:
        if self._thread and self._thread.is_alive():
            user32.PostThreadMessageW(self._thread_id, WM_QUIT, 0, 0)
            self._thread.join(1)
        self._thread = None


def pressed_modifiers(fallback_state: int = 0) -> int:
    """Modyfikatory wciśnięte w tej chwili (MOD_*). Na Windowsie prosto z klawiatury."""
    from .shortcut import MOD_ALT, MOD_CONTROL, MOD_SHIFT, MOD_WIN
    if IS_WINDOWS:
        down = lambda vk: user32.GetKeyState(vk) < 0  # noqa: E731
        mods = 0
        if down(0x11):
            mods |= MOD_CONTROL
        if down(0x12):
            mods |= MOD_ALT
        if down(0x10):
            mods |= MOD_SHIFT
        if down(0x5B) or down(0x5C):
            mods |= MOD_WIN
        return mods
    # Tk poza Windowsem: Shift 0x1, Control 0x4, Option/Alt 0x10
    mods = 0
    if fallback_state & 0x4:
        mods |= MOD_CONTROL
    if fallback_state & 0x10:
        mods |= MOD_ALT
    if fallback_state & 0x1:
        mods |= MOD_SHIFT
    return mods


# ---------- okna ----------

def bring_to_front(widget) -> None:
    """Okienko po skrócie ma dostać klawiaturę (program w tle sam z siebie jej nie dostaje)."""
    try:
        widget.lift()
        widget.focus_force()
        if IS_WINDOWS:
            hwnd = user32.GetParent(widget.winfo_id()) or widget.winfo_id()
            user32.SetForegroundWindow(hwnd)
    except Exception:
        pass


def round_corners(widget) -> None:
    """Windows 11: zaokrąglone rogi okienka (na Windows 10 nic się nie zmienia)."""
    if not IS_WINDOWS:
        return
    try:
        hwnd = user32.GetParent(widget.winfo_id()) or widget.winfo_id()
        preference = ctypes.c_int(2)  # DWMWCP_ROUND
        ctypes.windll.dwmapi.DwmSetWindowAttribute(hwnd, 33, ctypes.byref(preference), ctypes.sizeof(preference))
    except Exception:
        pass


def work_area_at(x: int, y: int) -> Optional[tuple[int, int, int, int]]:
    """Obszar roboczy (bez paska zadań) monitora, na którym jest punkt: (lewo, góra, prawo, dół)."""
    if not IS_WINDOWS:
        return None
    try:
        import win32api
        monitor = win32api.MonitorFromPoint((x, y), 2)  # MONITOR_DEFAULTTONEAREST
        return tuple(win32api.GetMonitorInfo(monitor)["Work"])
    except Exception:
        return None


def single_instance() -> bool:
    """False, gdy FastQR już działa (druga kopia nie mogłaby zarejestrować tych samych skrótów)."""
    if not IS_WINDOWS:
        return True
    global _mutex
    _mutex = kernel32.CreateMutexW(None, False, "Local\\FastQR-SmileyyPK")
    return ctypes.get_last_error() != ERROR_ALREADY_EXISTS


_mutex = None


# ---------- schowek ----------

class Clipboard:
    def __init__(self, tk_root) -> None:
        self.root = tk_root

    def text(self) -> Optional[str]:
        """Tekst ze schowka albo None, gdy go nie ma (np. skopiowany obrazek albo same spacje)."""
        value: Optional[str] = None
        if IS_WINDOWS:
            import win32clipboard as wc
            try:
                wc.OpenClipboard()
                try:
                    if wc.IsClipboardFormatAvailable(wc.CF_UNICODETEXT):
                        value = wc.GetClipboardData(wc.CF_UNICODETEXT)
                finally:
                    wc.CloseClipboard()
            except Exception:
                value = None
        else:
            try:
                value = self.root.clipboard_get()
            except Exception:
                value = None
        if value is None:
            return None
        value = value.replace("\r\n", "\n").rstrip("\x00")
        return value if value.strip() else None

    def copy_text(self, text: str) -> None:
        if IS_WINDOWS:
            import win32clipboard as wc
            try:
                wc.OpenClipboard()
                try:
                    wc.EmptyClipboard()
                    wc.SetClipboardData(wc.CF_UNICODETEXT, text)
                finally:
                    wc.CloseClipboard()
                return
            except Exception:
                pass
        self.root.clipboard_clear()
        self.root.clipboard_append(text)

    def copy_image(self, image, png: bytes) -> bool:
        """Obrazek do wklejenia: jako bitmapa (Paint, Word, komunikatory) i jako PNG (przeglądarki)."""
        if not IS_WINDOWS:
            return False
        import win32clipboard as wc
        bmp = io.BytesIO()
        image.convert("RGB").save(bmp, format="BMP")
        dib = bmp.getvalue()[14:]  # CF_DIB = plik BMP bez 14-bajtowego nagłówka
        try:
            wc.OpenClipboard()
            try:
                wc.EmptyClipboard()
                wc.SetClipboardData(wc.CF_DIB, dib)
                wc.SetClipboardData(wc.RegisterClipboardFormat("PNG"), png)
            finally:
                wc.CloseClipboard()
            return True
        except Exception:
            return False


# ---------- autostart ----------

RUN_KEY = r"Software\Microsoft\Windows\CurrentVersion\Run"
RUN_VALUE = "FastQR"


def autostart_available() -> bool:
    """Tylko wersja .exe (z Pythona nie ma czego wpisać do autostartu)."""
    return IS_WINDOWS and bool(getattr(sys, "frozen", False))


def autostart_enabled() -> bool:
    if not IS_WINDOWS:
        return False
    import winreg
    try:
        with winreg.OpenKey(winreg.HKEY_CURRENT_USER, RUN_KEY) as key:
            value, _ = winreg.QueryValueEx(key, RUN_VALUE)
            return bool(value)
    except OSError:
        return False


def set_autostart(enabled: bool) -> None:
    import winreg
    with winreg.OpenKey(winreg.HKEY_CURRENT_USER, RUN_KEY, 0, winreg.KEY_SET_VALUE) as key:
        if enabled:
            winreg.SetValueEx(key, RUN_VALUE, 0, winreg.REG_SZ, f'"{sys.executable}"')
        else:
            try:
                winreg.DeleteValue(key, RUN_VALUE)
            except FileNotFoundError:
                pass
