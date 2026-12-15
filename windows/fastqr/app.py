"""Wspólny stan aplikacji. Tu zaczynają się obie akcje (z menu w zasobniku i ze skrótów)."""

from __future__ import annotations

import os
import queue
import sys
import threading
import webbrowser
from tkinter import filedialog, messagebox
from typing import Callable, Optional

import customtkinter as ctk

from . import APP_NAME, REPO, __version__, i18n, scanner, selfupdate, updates, winsys
from .fonts import load_fonts
from .hub import HubArgs
from .hub import parse as parse_hub_args
from .i18n import t
from .panels import Action, GeneratorPanel, MessagePanel, Panel, ScanPanel
from .settings import Settings
from .tray import Tray

UPDATE_EVERY_MS = 24 * 60 * 60 * 1000  # FastQR działa w zasobniku całymi dniami — sprawdzamy raz na dobę


class FastQRApp:
    def __init__(self, settings: Optional[Settings] = None) -> None:
        load_fonts()  # Space Grotesk + JetBrains Mono – przed pierwszym oknem
        ctk.set_appearance_mode("dark")
        self.root = ctk.CTk()
        self.root.withdraw()  # główne okno jest niewidoczne – są tylko okienka i Ustawienia
        self.settings = settings or Settings.load()
        i18n.set_language(self.settings.language)
        selfupdate.language = i18n.get_language
        self._update_busy = ""
        self.clipboard = winsys.Clipboard(self.root)
        self.hotkeys = winsys.HotKeys(lambda action: self.call_soon(lambda: self.run_action(action)))
        self.tray = Tray(self)
        self.panel: Optional[Panel] = None
        self.settings_window = None
        self.shortcut_problems: dict[str, str] = {}
        self._tasks: "queue.Queue[Callable[[], None]]" = queue.Queue()
        self._scanning = False
        self.update_release: Optional[updates.Release] = None
        self._update_announced = ""

    # ---------- wątki ----------

    def call_soon(self, func: Callable[[], None]) -> None:
        """Skróty, zasobnik i wątek skanowania wrzucają tu zadania dla okien."""
        self._tasks.put(func)

    def _pump(self) -> None:
        while True:
            try:
                self._tasks.get_nowait()()
            except queue.Empty:
                break
            except Exception as error:  # błąd jednej akcji nie może wyłączyć programu
                print(f"FastQR: {type(error).__name__}: {error}", file=sys.stderr)
        self.root.after(40, self._pump)

    def run_action(self, action: str) -> None:
        if action == "generate":
            self.generate_from_clipboard()
        elif action == "scan":
            self.scan_screen()

    # ---------- skróty ----------

    def apply_shortcuts(self) -> None:
        self.shortcut_problems = self.hotkeys.apply(self.settings.shortcuts)
        self.tray.refresh()
        if self.settings_window is not None:
            self.settings_window.refresh()

    def pause_shortcuts(self) -> None:
        """Na czas nagrywania nowego skrótu."""
        self.hotkeys.stop()

    # ---------- okienka ----------

    def _show(self, make: Callable[[Callable[[], None]], Panel]) -> None:
        self.close_panel()
        holder: list[Panel] = []

        def closed() -> None:
            if holder and self.panel is holder[0]:
                self.panel = None
        panel = make(closed)
        holder.append(panel)
        self.panel = panel

    def close_panel(self) -> None:
        if self.panel is not None:
            panel, self.panel = self.panel, None
            panel.close()

    def message(self, header: str, title: str, text: str, actions: list[Action]) -> None:
        self._show(lambda closed: MessagePanel(self.root, header, title, text, actions, on_close=closed))

    # ---------- kod QR ze schowka ----------

    def generate_from_clipboard(self) -> None:
        text = self.clipboard.text()
        if text is not None:
            self._generator(text, None)
        else:
            self._generator("", t("generator.no_clipboard_text"))

    def generate_from_typing(self) -> None:
        self._generator("", None)

    def _generator(self, text: str, note: Optional[str]) -> None:
        self._show(lambda closed: GeneratorPanel(
            self.root, text, self.settings.correction, note,
            copy_image=self.clipboard.copy_image, save_png=self._save_png, on_close=closed))

    def _save_png(self, panel: Panel, png: bytes) -> None:
        done = panel.hold()
        try:
            path = filedialog.asksaveasfilename(parent=panel, title=t("save.title"), initialfile=t("save.file_name"),
                                                defaultextension=".png", filetypes=[(t("save.file_type"), "*.png")])
            if path:
                try:
                    with open(path, "wb") as f:
                        f.write(png)
                except OSError as error:
                    messagebox.showerror("FastQR", t("save.failed", error=error), parent=panel)
        finally:
            done()

    # ---------- skanowanie ekranu ----------

    def scan_screen(self) -> None:
        if self._scanning:
            return
        self._scanning = True
        self.close_panel()
        cursor = self.root.winfo_pointerxy()
        # chwila na zniknięcie okienka, żeby nie trafiło na zrzut
        self.root.after(180, lambda: threading.Thread(target=self._scan_worker, args=(cursor,), daemon=True).start())

    def _scan_worker(self, cursor) -> None:
        try:
            codes = scanner.scan(cursor)
        except Exception as error:
            message = f"{type(error).__name__}: {error}"
            self.call_soon(lambda: self._scan_failed(message))
        else:
            self.call_soon(lambda: self._scan_done(codes))

    def _scan_done(self, codes: list[str]) -> None:
        self._scanning = False
        auto_copy = self.settings.copy_scan_result and len(codes) == 1
        if auto_copy:
            self.clipboard.copy_text(codes[0])
        self._show(lambda closed: ScanPanel(self.root, codes, auto_copy, copy_text=self.clipboard.copy_text,
                                            open_url=self._open, rescan=self.scan_screen, on_close=closed))

    def _scan_failed(self, message: str) -> None:
        self._scanning = False
        self.message(t("scan.header"), t("scan.failed"), message,
                     [Action(t("common.close"), self.close_panel, primary=True)])

    def _open(self, url: str) -> None:
        self.close_panel()
        if winsys.IS_WINDOWS:
            os.startfile(url)  # domyślna przeglądarka, poczta albo program do dzwonienia
        else:
            webbrowser.open(url)

    # ---------- ustawienia ----------

    def set_language(self, language: str) -> None:
        """Zmienia język od razu: zapisuje wybór, odświeża menu w zasobniku i buduje okno Ustawień od nowa."""
        language = i18n.normalize(language)
        if language == self.settings.language and language == i18n.get_language():
            return
        self.settings.language = language
        self.settings.save()
        i18n.set_language(language)
        self.apply_shortcuts()  # opisy problemów ze skrótami w nowym języku (odświeża też zasobnik)
        if self.settings_window is not None:
            window, self.settings_window = self.settings_window, None
            window.close(notify=False)
            self.show_settings()

    def show_settings(self) -> None:
        from .settings_window import SettingsWindow
        self.close_panel()
        if self.settings_window is not None and self.settings_window.winfo_exists():
            self.settings_window.deiconify()
            winsys.bring_to_front(self.settings_window)
            return

        def closed() -> None:
            self.settings_window = None
        self.settings_window = SettingsWindow(self, on_close=closed)

    def _welcome(self) -> None:
        """Za pierwszym razem: krótko, gdzie jest aplikacja i jakie ma skróty."""
        if self.settings.welcome_shown:
            return
        self.settings.welcome_shown = True
        self.settings.save()
        gen = self.settings.shortcuts.get("generate")
        scan = self.settings.shortcuts.get("scan")
        self.message(
            t("welcome.header"), t("welcome.title"),
            t("welcome.text", generate=gen.label if gen else "—", scan=scan.label if scan else "—"),
            [Action(t("common.done"), self.close_panel, primary=True),
             Action(t("common.settings"), self.show_settings)])

    # ---------- aktualizacje ----------

    def update_menu_title(self) -> str:
        if self._update_busy:
            return self._update_busy
        if self.update_release:
            return selfupdate.t("install_version", version=self.update_release.version)
        return t("menu.check_updates")

    def update_clicked(self) -> None:
        if self.update_release:
            self.install_update(self.update_release)
        else:
            self.check_updates(manual=True)

    def install_update(self, release: updates.Release) -> None:
        """Pobiera nową wersję, podmienia aplikację i uruchamia ją ponownie (bez możliwości: przeglądarka)."""
        if selfupdate.update_or_open(
                release, self._open, lambda text: self.call_soon(lambda: self._self_update("status", text)),
                lambda: self.call_soon(self.quit),
                on_failed=lambda text: self.call_soon(lambda: self._self_update("failed", text))):
            self._self_update("status", selfupdate.t("downloading", percent=0))

    def _self_update(self, kind: str, text: str) -> None:
        self._update_busy = "" if kind == "failed" else text
        self.tray.refresh()
        if kind == "failed":
            self.message(t("update.header"), t("update.failed_title"), text,
                         [Action(t("common.done"), self.close_panel, primary=True)])

    def check_updates(self, manual: bool = False) -> None:
        updates.check_in_background(
            REPO, APP_NAME, __version__,
            lambda found, error: self.call_soon(lambda: self._update_checked(found, error, manual)))

    def _update_checked(self, found: Optional[updates.Release], error: Optional[str], manual: bool) -> None:
        if not manual:
            self.root.after(UPDATE_EVERY_MS, self.check_updates)
        if found:
            self.update_release = found
            self.tray.refresh()
        if self.panel is not None and not manual:
            return  # nie zasłaniamy kodu QR — nowa wersja i tak czeka w menu
        if found and (manual or found.version != self._update_announced):
            self._update_announced = found.version
            self.message(t("update.header"), t("update.new_title", version=found.version),
                         t("update.new_text"),
                         [Action(selfupdate.t("install"), lambda: (self.close_panel(), self.install_update(found)),
                                 primary=True),
                          Action(t("update.later"), self.close_panel)])
        elif manual:
            self.message(t("update.header"), t("update.failed_title") if error else t("update.latest_title"),
                         error or t("update.latest_text", version=__version__),
                         [Action(t("common.done"), self.close_panel, primary=True)])

    # ---------- start / koniec ----------

    def run(self, open_settings: bool = False) -> None:
        self.apply_shortcuts()
        if winsys.IS_WINDOWS:
            self.tray.start()
        self.root.after(40, self._pump)
        if open_settings:  # SmileyyHub „Open full settings”: od razu Ustawienia (powitanie przy następnym starcie)
            self.root.after(300, self.show_settings)
        else:
            self.root.after(300, self._welcome)
        if updates.auto_check_allowed():
            self.root.after(5000, self.check_updates)
        try:
            self.root.mainloop()
        finally:
            self.hotkeys.stop()
            self.tray.stop()

    def quit(self) -> None:
        self.close_panel()
        self.root.quit()


def apply_hub_args(args: list, settings: Settings) -> HubArgs:
    """SmileyyHub uruchamia moduły z --language en|pl (zapisujemy jak wybór w Ustawieniach) i --settings."""
    hub = parse_hub_args(args)
    if hub.language and settings.language != hub.language:
        settings.language = hub.language
        settings.save()
    return hub


def run() -> None:
    settings = Settings.load()
    hub = apply_hub_args(sys.argv[1:], settings)
    if not winsys.single_instance():
        # FastQR już działa – druga kopia nie dostałaby skrótów; pokazujemy tylko podpowiedź.
        import ctypes
        i18n.set_language(settings.language)
        ctypes.windll.user32.MessageBoxW(None, t("already_running"), "FastQR", 0x40)
        return
    FastQRApp(settings).run(open_settings=hub.settings)
