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

from . import scanner, winsys
from .fonts import load_fonts
from .panels import Action, GeneratorPanel, MessagePanel, Panel, ScanPanel
from .settings import Settings
from .tray import Tray


class FastQRApp:
    def __init__(self, settings: Optional[Settings] = None) -> None:
        load_fonts()  # Space Grotesk + JetBrains Mono – przed pierwszym oknem
        ctk.set_appearance_mode("dark")
        self.root = ctk.CTk()
        self.root.withdraw()  # główne okno jest niewidoczne – są tylko okienka i Ustawienia
        self.settings = settings or Settings.load()
        self.clipboard = winsys.Clipboard(self.root)
        self.hotkeys = winsys.HotKeys(lambda action: self.call_soon(lambda: self.run_action(action)))
        self.tray = Tray(self)
        self.panel: Optional[Panel] = None
        self.settings_window = None
        self.shortcut_problems: dict[str, str] = {}
        self._tasks: "queue.Queue[Callable[[], None]]" = queue.Queue()
        self._scanning = False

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
            self._generator("", "W schowku nie ma tekstu. Wpisz go poniżej.")

    def generate_from_typing(self) -> None:
        self._generator("", None)

    def _generator(self, text: str, note: Optional[str]) -> None:
        self._show(lambda closed: GeneratorPanel(
            self.root, text, self.settings.correction, note,
            copy_image=self.clipboard.copy_image, save_png=self._save_png, on_close=closed))

    def _save_png(self, panel: Panel, png: bytes) -> None:
        done = panel.hold()
        try:
            path = filedialog.asksaveasfilename(parent=panel, title="Zapisz kod QR", initialfile="kod-qr.png",
                                                defaultextension=".png", filetypes=[("Obraz PNG", "*.png")])
            if path:
                try:
                    with open(path, "wb") as f:
                        f.write(png)
                except OSError as error:
                    messagebox.showerror("FastQR", f"Nie udało się zapisać pliku:\n{error}", parent=panel)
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
        self.message("Skanowanie ekranu", "Nie udało się zrobić zrzutu ekranu.", message,
                     [Action("Zamknij", self.close_panel, primary=True)])

    def _open(self, url: str) -> None:
        self.close_panel()
        if winsys.IS_WINDOWS:
            os.startfile(url)  # domyślna przeglądarka, poczta albo program do dzwonienia
        else:
            webbrowser.open(url)

    # ---------- ustawienia ----------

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
            "Witaj", "FastQR działa w zasobniku systemowym",
            f"{gen.label if gen else '—'} zamienia tekst lub link ze schowka w kod QR.\n"
            f"{scan.label if scan else '—'} szuka kodu QR na ekranie i go odczytuje.\n\n"
            "Ikona FastQR obok zegara (czasem schowana pod strzałką ^) ma te same akcje i Ustawienia, "
            "w których zmienisz skróty.",
            [Action("Gotowe", self.close_panel, primary=True), Action("Ustawienia", self.show_settings)])

    # ---------- start / koniec ----------

    def run(self) -> None:
        self.apply_shortcuts()
        if winsys.IS_WINDOWS:
            self.tray.start()
        self.root.after(40, self._pump)
        self.root.after(300, self._welcome)
        try:
            self.root.mainloop()
        finally:
            self.hotkeys.stop()
            self.tray.stop()

    def quit(self) -> None:
        self.close_panel()
        self.root.quit()


def run() -> None:
    if not winsys.single_instance():
        # FastQR już działa – druga kopia nie dostałaby skrótów; pokazujemy tylko podpowiedź.
        import ctypes
        ctypes.windll.user32.MessageBoxW(None, "FastQR już działa. Jego ikona jest w zasobniku obok zegara.",
                                         "FastQR", 0x40)
        return
    FastQRApp().run()
