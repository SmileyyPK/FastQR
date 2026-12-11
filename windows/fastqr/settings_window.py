"""Okno Ustawień – ciemne, w stylu strony smileyy. (jak SettingsView.swift)."""

from __future__ import annotations

from typing import TYPE_CHECKING, Callable, Optional

import customtkinter as ctk

from . import __version__, i18n, winsys
from .i18n import t
from .qr import CORRECTIONS
from .settings import ACTIONS, action_title
from .shortcut import RecordingProblem, Shortcut, from_keypress
from .theme import (BG, BG_2, DIM, ERROR_TEXT, LINE, LINE_2, MUTED, PANEL, PANEL_2, RED, RED_HOVER, TEXT,
                    app_icon, font, ghost_button, mono_font, set_window_icon)

if TYPE_CHECKING:
    from .app import FastQRApp


class SettingsWindow(ctk.CTkToplevel):
    WIDTH, HEIGHT = 560, 700

    def __init__(self, app: "FastQRApp", on_close: Callable[[], None]) -> None:
        super().__init__(app.root, fg_color=BG)
        self.app = app
        self._on_close = on_close
        self.recording: Optional[str] = None
        self.recorders: dict[str, ctk.CTkButton] = {}
        self.clear_buttons: dict[str, ctk.CTkButton] = {}
        self.hint_labels: dict[str, ctk.CTkLabel] = {}
        self.hints: dict[str, str] = {}

        self.title(t("settings.window_title"))
        x, y = self.winfo_pointerxy()
        left, top, right, bottom = winsys.work_area_at(x, y) or (
            0, 0, self.winfo_screenwidth(), self.winfo_screenheight())
        px = left + max(0, (right - left - self.WIDTH) // 2)
        py = top + max(0, (bottom - top - self.HEIGHT) // 3)
        self.geometry(f"{self.WIDTH}x{self.HEIGHT}+{px}+{py}")
        self.resizable(False, True)
        self.minsize(self.WIDTH, 480)
        set_window_icon(self)
        self.protocol("WM_DELETE_WINDOW", self.close)
        self.bind("<KeyPress>", self._key, add="+")

        scroll = ctk.CTkScrollableFrame(self, fg_color=BG, scrollbar_button_color=LINE_2,
                                        scrollbar_button_hover_color=DIM)
        scroll.pack(fill="both", expand=True)
        page = ctk.CTkFrame(scroll, fg_color=BG)
        page.pack(fill="both", expand=True, padx=28, pady=(14, 32))

        self._brand(page)
        ctk.CTkLabel(page, text=t("settings.title"), text_color=TEXT, font=font(34, bold=True), anchor="w").pack(fill="x")
        ctk.CTkLabel(page, text=t("settings.subtitle"), text_color=MUTED, font=font(13),
                     anchor="w").pack(fill="x", pady=(2, 26))

        card = self._section(page, "01", t("settings.shortcuts"))
        for i, action in enumerate(ACTIONS):
            if i:
                self._divider(card)
            self._shortcut_row(card, action)
        self._divider(card)
        row = ctk.CTkFrame(card, fg_color=PANEL)
        row.pack(fill="x")
        self._note(row, t("settings.shortcuts_note")).pack(side="left", fill="x", expand=True)
        ghost_button(row, t("settings.defaults"), self._defaults, compact=True, width=90).pack(side="right", padx=(12, 0))

        card = self._section(page, "02", t("settings.creating"))
        row = self._row(card, t("settings.correction"))
        labels = {v[0]: k for k, v in CORRECTIONS.items()}
        segmented = ctk.CTkSegmentedButton(
            row, values=list(labels), command=lambda label: self._set_correction(labels[label]),
            font=mono_font(11), fg_color=PANEL_2, selected_color=RED, selected_hover_color=RED_HOVER,
            unselected_color=PANEL_2, unselected_hover_color="#1d1d21", text_color=TEXT, corner_radius=14, height=28)
        segmented.set(CORRECTIONS[app.settings.correction][0])
        segmented.pack(side="right")
        self._divider(card)
        self._note(card, t("settings.correction_note")).pack(fill="x")

        card = self._section(page, "03", t("settings.scanning"))
        self.copy_switch = self._switch(card, t("settings.copy_result"), app.settings.copy_scan_result,
                                        self._set_copy)
        self._divider(card)
        self._note(card, t("settings.scanning_note")).pack(fill="x")

        card = self._section(page, "04", t("settings.system"))
        row = self._row(card, t("settings.language"))
        names = {name: code for code, name in i18n.LANGUAGES.items()}
        self.language_buttons = ctk.CTkSegmentedButton(
            row, values=list(names), # po chwili: zmiana języka buduje to okno od nowa, więc nie niszczymy go w trakcie kliknięcia
            command=lambda name: self.app.root.after(1, lambda: self.app.set_language(names[name])),
            font=mono_font(11), fg_color=PANEL_2, selected_color=RED, selected_hover_color=RED_HOVER,
            unselected_color=PANEL_2, unselected_hover_color="#1d1d21", text_color=TEXT, corner_radius=14, height=28)
        self.language_buttons.set(i18n.LANGUAGES[app.settings.language])
        self.language_buttons.pack(side="right")
        self._divider(card)
        available = winsys.autostart_available()
        self.autostart_switch = self._switch(card, t("settings.autostart"),
                                             winsys.autostart_enabled(), self._set_autostart)
        if not available:
            self.autostart_switch.configure(state="disabled")
            self._note(card, t("settings.autostart_exe_only")).pack(fill="x", pady=(8, 0))
        self.autostart_error = self._note(card, "", color=ERROR_TEXT)

        footer = ctk.CTkFrame(self, fg_color=BG_2, height=40, corner_radius=0, border_width=0)
        footer.pack(fill="x", side="bottom")
        ctk.CTkFrame(footer, fg_color=RED, width=6, height=6, corner_radius=3).pack(side="left", padx=(28, 8))
        ctk.CTkLabel(footer, text=t("settings.saved_instantly"), text_color=DIM, font=mono_font(11)).pack(side="left")
        ctk.CTkLabel(footer, text=t("settings.esc_close"), text_color=DIM, font=mono_font(11)).pack(side="right", padx=28)

        self._refresh_shortcuts()
        self.after(50, lambda: winsys.bring_to_front(self))

    # ---------- budulce ----------

    def _brand(self, master) -> None:
        bar = ctk.CTkFrame(master, fg_color=BG)
        bar.pack(fill="x", pady=(0, 22))
        icon = app_icon(26)
        if icon:
            ctk.CTkLabel(bar, text="", image=icon, width=26).pack(side="left", padx=(0, 10))
        ctk.CTkLabel(bar, text="FastQR", text_color=TEXT, font=font(16, bold=True)).pack(side="left")
        ctk.CTkLabel(bar, text=".", text_color=RED, font=font(16, bold=True)).pack(side="left")
        ctk.CTkLabel(bar, text=f"V{__version__} · WINDOWS", text_color=DIM, font=mono_font(11)).pack(side="right")

    def _section(self, master, number: str, title: str) -> ctk.CTkFrame:
        head = ctk.CTkFrame(master, fg_color=BG)
        head.pack(fill="x", pady=(0, 10))
        ctk.CTkLabel(head, text=number, text_color=RED, font=mono_font(11)).pack(side="left", padx=(0, 10))
        ctk.CTkLabel(head, text=title, text_color=TEXT, font=font(17, bold=True)).pack(side="left")
        outer = ctk.CTkFrame(master, fg_color=PANEL, corner_radius=16, border_width=1, border_color=LINE)
        outer.pack(fill="x", pady=(0, 30))
        card = ctk.CTkFrame(outer, fg_color=PANEL)
        card.pack(fill="x", padx=16, pady=14)
        return card

    def _row(self, master, title: str) -> ctk.CTkFrame:
        row = ctk.CTkFrame(master, fg_color=PANEL)
        row.pack(fill="x")
        ctk.CTkLabel(row, text=title, text_color=TEXT, font=font(13.5)).pack(side="left", anchor="n", pady=4)
        return row

    def _divider(self, master) -> None:
        ctk.CTkFrame(master, fg_color=LINE, height=1).pack(fill="x", pady=12)

    def _note(self, master, text: str, color: str = DIM) -> ctk.CTkLabel:
        return ctk.CTkLabel(master, text=text, text_color=color, font=font(12), justify="left", anchor="w",
                            wraplength=360)

    def _switch(self, master, text: str, value: bool, command) -> ctk.CTkSwitch:
        switch = ctk.CTkSwitch(master, text=text, command=None, font=font(13.5), text_color=TEXT,
                               progress_color=RED, button_color=TEXT, button_hover_color="#ffffff",
                               fg_color=LINE_2, switch_width=40, switch_height=20)
        if value:
            switch.select()
        switch.configure(command=lambda: command(bool(switch.get())))
        switch.pack(fill="x", anchor="w")
        return switch

    # ---------- skróty ----------

    def _shortcut_row(self, master, action: str) -> None:
        row = self._row(master, action_title(action))
        right = ctk.CTkFrame(row, fg_color=PANEL)
        right.pack(side="right")
        line = ctk.CTkFrame(right, fg_color=PANEL)
        line.pack(anchor="e")
        clear = ghost_button(line, "✕", lambda: self.set_shortcut(action, None), compact=True, width=28)
        clear.pack(side="right", padx=(6, 0))
        recorder = ctk.CTkButton(line, text="", width=150, height=30, corner_radius=9, fg_color=PANEL_2,
                                 hover_color="#1d1d21", border_width=1, border_color=LINE_2, font=mono_font(12.5),
                                 command=lambda: self._toggle_recording(action))
        recorder.pack(side="right")
        hint = ctk.CTkLabel(right, text="", text_color=ERROR_TEXT, font=font(11.5), justify="right",
                            anchor="e", wraplength=260)
        self.recorders[action] = recorder
        self.clear_buttons[action] = clear
        self.hint_labels[action] = hint

    def _toggle_recording(self, action: str) -> None:
        if self.recording == action:
            self.stop_recording()
        else:
            self.start_recording(action)

    def start_recording(self, action: str) -> None:
        """Następne naciśnięcie klawisza staje się skrótem. Na ten czas stare skróty nie działają
        (inaczej nie dałoby się nagrać ponownie tego samego)."""
        self.stop_recording()
        self.hints.pop(action, None)
        self.recording = action
        self.app.pause_shortcuts()
        self.focus_force()
        self._refresh_shortcuts()

    def stop_recording(self) -> None:
        if self.recording is None:
            return
        self.recording = None
        self.app.apply_shortcuts()
        self._refresh_shortcuts()

    def _key(self, event) -> Optional[str]:
        action = self.recording
        if action is None:
            if event.keysym == "Escape":
                self.close()
                return "break"
            return None
        mods = winsys.pressed_modifiers(event.state)
        if event.keysym == "Escape" and not mods:
            self.stop_recording()
            return "break"
        vk = event.keycode if winsys.IS_WINDOWS else _vk_from_keysym(event.keysym)
        result = from_keypress(vk, mods)
        if isinstance(result, Shortcut):
            self.set_shortcut(action, result)
            self.stop_recording()
        elif isinstance(result, RecordingProblem) and result:
            self.hints[action] = str(result)
            self._refresh_shortcuts()
        return "break"

    def set_shortcut(self, action: str, shortcut: Optional[Shortcut]) -> None:
        self.hints.pop(action, None)
        if shortcut is not None:
            other = self.app.settings.conflict(shortcut, action)
            if other:
                self.hints[action] = t("shortcut.conflict", shortcut=shortcut.label, action=action_title(other))
                self._refresh_shortcuts()
                return
        self.app.settings.shortcuts[action] = shortcut
        self.app.settings.save()
        if self.recording is None:
            self.app.apply_shortcuts()
        self._refresh_shortcuts()

    def _defaults(self) -> None:
        from .settings import DEFAULTS
        self.stop_recording()
        self.hints.clear()
        self.app.settings.shortcuts.update(DEFAULTS)
        self.app.settings.save()
        self.app.apply_shortcuts()
        self._refresh_shortcuts()

    def _refresh_shortcuts(self) -> None:
        for action in ACTIONS:
            shortcut = self.app.settings.shortcuts.get(action)
            recording = self.recording == action
            recorder = self.recorders[action]
            recorder.configure(
                text=t("shortcut.press") if recording else (shortcut.label if shortcut else t("shortcut.none")),
                text_color=RED if recording else (TEXT if shortcut else DIM),
                border_color=RED if recording else LINE_2)
            clear = self.clear_buttons[action]
            if shortcut and not recording:
                clear.pack(side="right", padx=(6, 0))
            else:
                clear.pack_forget()
            message = self.hints.get(action) or self.app.shortcut_problems.get(action)
            hint = self.hint_labels[action]
            if message:
                hint.configure(text=message)
                hint.pack(anchor="e", pady=(6, 0))
            else:
                hint.pack_forget()

    def refresh(self) -> None:
        self._refresh_shortcuts()

    # ---------- pozostałe ----------

    def _set_correction(self, level: str) -> None:
        self.app.settings.correction = level
        self.app.settings.save()

    def _set_copy(self, value: bool) -> None:
        self.app.settings.copy_scan_result = value
        self.app.settings.save()

    def _set_autostart(self, enabled: bool) -> None:
        try:
            winsys.set_autostart(enabled)
            self.autostart_error.pack_forget()
        except OSError as error:
            self.autostart_error.configure(text=t("settings.autostart_failed", error=error))
            self.autostart_error.pack(fill="x", pady=(8, 0))
        if winsys.autostart_enabled():
            self.autostart_switch.select()
        else:
            self.autostart_switch.deselect()

    def close(self, notify: bool = True) -> None:
        """notify=False: okno budowane od nowa (zmiana języka) – aplikacja sama wie, że je zamknęła."""
        self.stop_recording()
        callback, self._on_close = self._on_close, None
        self.destroy()
        if callback and notify:
            callback()


def _vk_from_keysym(keysym: str) -> int:
    """Poza Windowsem Tk nie podaje kodów VK – wystarczy do sprawdzania okna na Macu."""
    if len(keysym) == 1 and keysym.isalnum():
        return ord(keysym.upper())
    if keysym.startswith("F") and keysym[1:].isdigit():
        return 0x6F + int(keysym[1:])
    if keysym in ("Shift_L", "Shift_R", "Control_L", "Control_R", "Alt_L", "Alt_R", "Meta_L", "Meta_R"):
        return 0x10
    return {"space": 0x20, "Return": 0x0D, "Tab": 0x09}.get(keysym, 0)
