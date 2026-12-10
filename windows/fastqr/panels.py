"""Pływające okienka jak w wersji na Maca: kod QR, wynik skanowania i komunikaty.

Okienko pojawia się na środku monitora z kursorem, bez paska tytułu. Esc, ✕ albo klik
w inne okno je zamyka. Naraz jest tylko jedno (nowe zastępuje poprzednie).
"""

from __future__ import annotations

from dataclasses import dataclass
from typing import Callable, Optional

import customtkinter as ctk

from . import qr
from .payload import classify
from .theme import (BG, DIM, ERROR_TEXT, LINE, LINE_2, MUTED, PANEL, PANEL_2, RED, TEXT, Picture, app_icon,
                    font, ghost_button, mono_font, mono_label, primary_button)
from .winsys import bring_to_front, round_corners, work_area_at


class Panel(ctk.CTkToplevel):
    def __init__(self, master, title: str, width: int = 360, on_close: Optional[Callable[[], None]] = None) -> None:
        super().__init__(master, fg_color=BG)
        self.withdraw()
        self.overrideredirect(True)
        self.attributes("-topmost", True)
        self._on_close = on_close
        self._hold = 0  # > 0: utrata klawiatury nie zamyka okienka (np. okno „Zapisz”)
        self._closed = False

        border = ctk.CTkFrame(self, fg_color=BG, border_width=1, border_color=LINE_2, corner_radius=0)
        border.pack(fill="both", expand=True)
        self.body = ctk.CTkFrame(border, fg_color=BG, width=width - 36)
        self.body.pack(fill="both", expand=True, padx=18, pady=18)
        self.content_width = width - 36
        self._header(title)

        self.bind("<Escape>", lambda _e: self.close())
        self.bind("<FocusOut>", self._focus_out)

    # ---------- wygląd ----------

    def _header(self, title: str) -> None:
        row = ctk.CTkFrame(self.body, fg_color=BG, height=24)
        row.pack(fill="x", pady=(0, 14))
        icon = app_icon(22)
        if icon:
            ctk.CTkLabel(row, text="", image=icon, width=22).pack(side="left", padx=(0, 10))
        mono_label(row, title).pack(side="left")
        close = ctk.CTkButton(row, text="✕", width=24, height=24, corner_radius=12, fg_color=PANEL_2,
                              hover_color="#202024", text_color=MUTED, font=font(11, bold=True),
                              command=self.close)
        close.pack(side="right")
        # okienko nie ma paska tytułu – przesuwa się, ciągnąc za nagłówek
        for widget in (row,):
            widget.bind("<ButtonPress-1>", self._drag_start)
            widget.bind("<B1-Motion>", self._drag_move)

    def _drag_start(self, event) -> None:
        self._drag = (event.x_root - self.winfo_x(), event.y_root - self.winfo_y())

    def _drag_move(self, event) -> None:
        dx, dy = getattr(self, "_drag", (0, 0))
        self.geometry(f"+{event.x_root - dx}+{event.y_root - dy}")

    # ---------- pokazywanie i zamykanie ----------

    def present(self) -> None:
        """Na środku monitora z kursorem, trochę powyżej połowy wysokości (jak na Macu)."""
        self.update_idletasks()
        w, h = self.winfo_reqwidth(), self.winfo_reqheight()
        x, y = self.winfo_pointerxy()
        area = work_area_at(x, y)
        if area:
            left, top, right, bottom = area
        else:
            left, top, right, bottom = 0, 0, self.winfo_screenwidth(), self.winfo_screenheight()
        px = left + (right - left - w) // 2
        py = top + max(0, int((bottom - top - h) * 0.4))
        self.geometry(f"+{px}+{py}")
        self.deiconify()
        round_corners(self)
        self.after(30, lambda: bring_to_front(self))

    def hold(self) -> Callable[[], None]:
        """Na czas np. okna „Zapisz” okienko się nie zamyka. Zwraca funkcję „gotowe”."""
        self._hold += 1

        def done() -> None:
            self._hold = max(0, self._hold - 1)
            if not self._closed:
                bring_to_front(self)
        return done

    def _focus_out(self, _event) -> None:
        # Klawiatura mogła przejść do innego pola w tym samym okienku – sprawdzamy po chwili.
        self.after(120, self._maybe_close)

    def _maybe_close(self) -> None:
        if self._closed or self._hold:
            return
        try:
            focused = self.focus_get()
        except (KeyError, RuntimeError):
            focused = self
        if focused is None:
            self.close()

    def close(self) -> None:
        if self._closed:
            return
        self._closed = True
        callback, self._on_close = self._on_close, None
        try:
            self.destroy()
        finally:
            if callback:
                callback()

    # ---------- wspólne kawałki ----------

    def text(self, master, value: str, size: int = 13, color: str = MUTED, bold: bool = False,
             mono: bool = False) -> ctk.CTkLabel:
        return ctk.CTkLabel(master, text=value, text_color=color, justify="left", anchor="w",
                            wraplength=self.content_width - 30,
                            font=mono_font(size, bold) if mono else font(size, bold))


def flash(button: ctk.CTkButton, text: str, normal: str) -> None:
    """Na 1,5 s zmienia napis przycisku, np. „Skopiowano ✓”."""
    button.configure(text=text)
    button.after(1500, lambda: button.winfo_exists() and button.configure(text=normal))


def polish_count(n: int) -> str:
    if n == 1:
        return "1 znak"
    if 2 <= n % 10 <= 4 and not 12 <= n % 100 <= 14:
        return f"{n} znaki"
    return f"{n} znaków"


# ---------- kod QR ze schowka ----------

class GeneratorPanel(Panel):
    TILE = 236

    def __init__(self, master, text: str, correction: str, note: Optional[str],
                 copy_image: Callable[[object, bytes], bool], save_png: Callable[["GeneratorPanel", bytes], None],
                 on_close=None) -> None:
        super().__init__(master, "Kod QR", on_close=on_close)
        self.correction = correction
        self.copy_image = copy_image
        self.save_png = save_png
        self.matrix: Optional[qr.Matrix] = None

        self.tile = ctk.CTkFrame(self.body, width=self.TILE, height=self.TILE, corner_radius=16,
                                 fg_color=PANEL, border_width=1, border_color=LINE)
        self.tile.pack(pady=(0, 14))
        self.tile.pack_propagate(False)
        # osobno obrazek kodu i pusty stan – podmiana obrazka na „brak” w jednej etykiecie gubi go w Tk
        self.code = ctk.CTkLabel(self.tile, text="")
        self.placeholder = ctk.CTkLabel(self.tile, text="▦", text_color=DIM, font=font(52))
        self._picture: Optional[Picture] = None

        if note:
            self.text(self.body, note, size=12).pack(fill="x", pady=(0, 6))

        self.field = ctk.CTkTextbox(self.body, height=64, corner_radius=12, fg_color=PANEL_2, border_width=1,
                                    border_color=LINE_2, text_color=TEXT, font=font(14), wrap="word",
                                    activate_scrollbars=False)
        self.field.pack(fill="x")
        self.field.insert("1.0", text)
        inner = self.field._textbox  # zwykły tk.Text pod spodem
        inner.edit_modified(False)
        inner.bind("<<Modified>>", self._changed)
        inner.bind("<FocusIn>", lambda _e: self.field.configure(border_color=RED))
        inner.bind("<FocusOut>", lambda _e: self.field.configure(border_color=LINE_2), add="+")
        inner.bind("<Escape>", lambda _e: (self.close(), "break")[1])
        self.field.bind("<FocusOut>", self._focus_out, add="+")

        self.status = self.text(self.body, "", size=11, color=DIM, mono=True)
        self.status.pack(fill="x", pady=(6, 14))

        buttons = ctk.CTkFrame(self.body, fg_color=BG)
        buttons.pack(fill="x")
        self.copy_button = primary_button(buttons, "Kopiuj obraz", self._copy, width=130)
        self.copy_button.pack(side="left")
        self.save_button = ghost_button(buttons, "Zapisz PNG…", self._save, width=130)
        self.save_button.pack(side="left", padx=(10, 0))

        self._regenerate()
        self.present()
        if not text:
            self.after(80, lambda: inner.focus_set())

    def current_text(self) -> str:
        return self.field.get("1.0", "end-1c")

    def _changed(self, _event=None) -> None:
        inner = self.field._textbox
        if inner.edit_modified():
            inner.edit_modified(False)
            self._regenerate()

    def _regenerate(self) -> None:
        text = self.current_text()
        try:
            self.matrix = qr.matrix(text, self.correction)
        except qr.TooLong as error:
            self.matrix = None
            self._show_status(f"Za długi tekst: {error.size} z {error.limit} bajtów. Skróć go albo wybierz "
                              "niższą korekcję w Ustawieniach.", ERROR_TEXT)
        except qr.EmptyText:
            self.matrix = None
            self._show_status("Wpisz tekst albo link, a kod pojawi się od razu.", DIM)
        else:
            label = classify(text).label
            self._show_status(f"{label} · {polish_count(len(text))} · korekcja {self.correction}", DIM)

        if self.matrix:
            m = self.matrix
            side = self.TILE - 12

            def render(w: int, h: int):
                # całkowita liczba pikseli na moduł, a resztę dopełnia biały margines – ostre krawędzie
                modules = m.size + 2 * qr.QUIET_ZONE
                img = qr.image(m, max(1, min(w, h) // modules)).convert("RGB")
                from PIL import Image
                canvas = Image.new("RGB", (w, h), "white")
                canvas.paste(img, ((w - img.width) // 2, (h - img.height) // 2))
                return canvas

            self._picture = Picture(None, (side, side), render=render)  # referencja: Tk nie trzyma obrazka sam
            self.tile.configure(fg_color="white", border_color="white")
            self.code.configure(image=self._picture)
            self.placeholder.place_forget()
            self.code.place(relx=0.5, rely=0.5, anchor="center")
        else:
            self.tile.configure(fg_color=PANEL, border_color=LINE)
            self.code.place_forget()
            self.placeholder.place(relx=0.5, rely=0.5, anchor="center")
        state = "normal" if self.matrix else "disabled"
        self.copy_button.configure(state=state)
        self.save_button.configure(state=state)

    def _show_status(self, text: str, color: str) -> None:
        self.status.configure(text=text, text_color=color)

    def full_image(self):
        return qr.image_for_side(self.matrix) if self.matrix else None

    def _copy(self) -> None:
        img = self.full_image()
        if img is None:
            return
        if self.copy_image(img, qr.png_bytes(img)):
            flash(self.copy_button, "Skopiowano ✓", "Kopiuj obraz")
        else:
            flash(self.copy_button, "Nie udało się", "Kopiuj obraz")

    def _save(self) -> None:
        img = self.full_image()
        if img is not None:
            self.save_png(self, qr.png_bytes(img))


# ---------- wynik skanowania ----------

class ScanPanel(Panel):
    def __init__(self, master, codes: list[str], auto_copied: bool, copy_text: Callable[[str], None],
                 open_url: Callable[[str], None], rescan: Callable[[], None], on_close=None) -> None:
        n = len(codes)
        if n == 0:
            title = "Skanowanie ekranu"
        elif n == 1:
            title = "Znaleziono kod QR"
        elif 2 <= n % 10 <= 4 and not 12 <= n % 100 <= 14:
            title = f"Znaleziono {n} kody QR"
        else:
            title = f"Znaleziono {n} kodów QR"
        super().__init__(master, title, width=420, on_close=on_close)
        self.copy_text = copy_text
        self.open_url = open_url
        self._copied_labels: list[ctk.CTkLabel] = []

        if not codes:
            self.text(self.body, "Nie widzę kodu QR na ekranie.", size=17, color=TEXT, bold=True).pack(fill="x")
            self.text(self.body, "Sprawdź, czy kod jest cały widoczny i niczym nie zasłonięty. Jeśli jest "
                                 "bardzo mały, powiększ go (Ctrl +) i spróbuj jeszcze raz.").pack(fill="x", pady=(8, 14))
            primary_button(self.body, "Skanuj ponownie", rescan).pack(anchor="w")
        else:
            holder = self.body
            if n > 2:
                holder = ctk.CTkScrollableFrame(self.body, fg_color=BG, height=440, width=self.content_width - 20,
                                                scrollbar_button_color=LINE_2)
                holder.pack(fill="both", expand=True)
            for code in codes:
                self._card(holder, code, copied=auto_copied and n == 1)
        self.present()

    def _card(self, master, code: str, copied: bool) -> None:
        payload = classify(code)
        card = ctk.CTkFrame(master, fg_color=PANEL, corner_radius=16, border_width=1, border_color=LINE)
        card.pack(fill="x", pady=(0, 10))
        inner = ctk.CTkFrame(card, fg_color=PANEL)
        inner.pack(fill="x", padx=14, pady=14)

        top = ctk.CTkFrame(inner, fg_color=PANEL)
        top.pack(fill="x")
        mono_label(top, payload.label, color=RED).pack(side="left")
        copied_label = mono_label(top, "Skopiowano do schowka ✓" if copied else "", color=MUTED)
        copied_label.pack(side="right")
        self._copied_labels.append(copied_label)

        if payload.wifi:
            w = payload.wifi
            rows = [("Sieć", w.ssid), ("Hasło", w.password or "brak (sieć otwarta)")]
            if w.security:
                rows.append(("Zabezpieczenia", w.security))
            if w.hidden:
                rows.append(("Ukryta", "tak"))
            for name, value in rows:
                row = ctk.CTkFrame(inner, fg_color=PANEL)
                row.pack(fill="x", pady=(6, 0))
                ctk.CTkLabel(row, text=name, width=110, anchor="w", text_color=DIM, font=font(12)).pack(side="left")
                ctk.CTkLabel(row, text=value, anchor="w", justify="left", text_color=TEXT, font=mono_font(13),
                             wraplength=self.content_width - 160).pack(side="left", fill="x")
        else:
            shown = code if len(code) <= 600 else code[:600] + "…"
            ctk.CTkLabel(inner, text=shown, anchor="w", justify="left", text_color=TEXT,
                         wraplength=self.content_width - 40,
                         font=font(14) if payload.kind == "text" else mono_font(13)).pack(fill="x", pady=(8, 0))

        buttons = ctk.CTkFrame(inner, fg_color=PANEL)
        buttons.pack(fill="x", pady=(12, 0))
        url = payload.openable_url
        if url:
            title = {"email": "Napisz e-mail", "phone": "Zadzwoń"}.get(payload.kind, "Otwórz link")
            primary_button(buttons, title, lambda: self.open_url(url), width=120).pack(side="left", padx=(0, 8))
        if payload.wifi and payload.wifi.password:
            password = payload.wifi.password
            pw_button = primary_button(buttons, "Kopiuj hasło", None, width=120)

            def copy_password() -> None:
                self.copy_text(password)
                self._clear_copied()
                flash(pw_button, "Skopiowano ✓", "Kopiuj hasło")
            pw_button.configure(command=copy_password)
            pw_button.pack(side="left", padx=(0, 8))

        def copy_all() -> None:
            self.copy_text(code)
            self._clear_copied()
            copied_label.configure(text="SKOPIOWANO DO SCHOWKA ✓")
        ghost_button(buttons, "Kopiuj całość" if payload.wifi else "Kopiuj", copy_all, width=100).pack(side="left")

    def _clear_copied(self) -> None:
        for label in self._copied_labels:
            label.configure(text="")


# ---------- komunikat ----------

@dataclass
class Action:
    title: str
    run: Callable[[], None]
    primary: bool = False


class MessagePanel(Panel):
    def __init__(self, master, header: str, title: str, message: str, actions: list[Action], on_close=None) -> None:
        super().__init__(master, header, width=420, on_close=on_close)
        self.text(self.body, title, size=17, color=TEXT, bold=True).pack(fill="x")
        self.text(self.body, message).pack(fill="x", pady=(8, 0))
        if actions:
            row = ctk.CTkFrame(self.body, fg_color=BG)
            row.pack(fill="x", pady=(16, 0))
            for action in actions:
                make = primary_button if action.primary else ghost_button
                make(row, action.title, action.run).pack(side="left", padx=(0, 10))
        self.present()
