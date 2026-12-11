"""Każde okno da się otworzyć i zamknąć (wymaga ekranu – na serwerze bez ekranu testy są pomijane)."""

import os
import sys

import pytest

from fastqr.panels import GeneratorPanel, MessagePanel, ScanPanel
from fastqr.settings import Settings

# Bez tworzenia próbnego okna: na macOS drugie okno główne Tk w tym samym procesie potrafi wywrócić Pythona.
HAS_DISPLAY = sys.platform in ("win32", "darwin") or bool(os.environ.get("DISPLAY"))

pytestmark = pytest.mark.skipif(not HAS_DISPLAY, reason="brak ekranu")


@pytest.fixture(scope="module")
def app(tmp_path_factory):
    from fastqr.app import FastQRApp
    settings = Settings.load(tmp_path_factory.mktemp("settings"))
    settings.welcome_shown = True
    application = FastQRApp(settings)
    yield application
    application.root.destroy()


def pump(app):
    for _ in range(5):
        app.root.update()


def test_generator_follows_text(app):
    app._generator("https://smileyypk.github.io/", None)
    panel = app.panel
    assert isinstance(panel, GeneratorPanel)
    pump(app)
    assert panel.matrix is not None and "Link" in panel.status.cget("text")

    panel.field.delete("1.0", "end")
    panel._changed()
    pump(app)
    assert panel.matrix is None and panel.copy_button.cget("state") == "disabled"

    panel.field.insert("1.0", "ą" * 700)
    app.settings.correction = "H"
    panel.correction = "H"
    panel._regenerate()
    assert "Text too long" in panel.status.cget("text")
    panel.close()
    assert app.panel is None


def test_scan_results_and_auto_copy(app):
    copied = []
    app.clipboard.copy_text = copied.append
    app._scanning = True
    app._scan_done(["https://a.pl"])
    assert copied == ["https://a.pl"] and isinstance(app.panel, ScanPanel)
    assert app._scanning is False
    pump(app)

    app._scan_done(["jeden", "WIFI:S:Dom;T:WPA;P:x;;", "trzy"])  # kilka kodów: nic nie kopiujemy samo
    assert copied == ["https://a.pl"]
    app._scan_done([])
    pump(app)
    app.close_panel()


def test_only_one_panel_at_a_time(app):
    app.generate_from_typing()
    first = app.panel
    app.message("Test", "Tytuł", "Treść", [])
    assert isinstance(app.panel, MessagePanel) and not first.winfo_exists()
    app.close_panel()


def test_settings_window(app):
    app.show_settings()
    window = app.settings_window
    pump(app)
    window.set_shortcut("generate", app.settings.shortcuts["scan"])  # ten sam co „Skanuj ekran”
    assert "is already set for" in window.hints["generate"]
    window.set_shortcut("scan", None)
    assert app.settings.shortcuts["scan"] is None
    window._defaults()
    assert app.settings.shortcuts["scan"] is not None
    window.close()
    assert app.settings_window is None


def test_update_check_shows_panel_and_menu(app, monkeypatch):
    from fastqr import updates

    found = updates.Release("9.0.0", "https://p", "https://d")
    monkeypatch.setattr(updates, "check_in_background",
                        lambda repo, name, current, on_result, **kw: on_result(found, None))
    app.close_panel()
    app.check_updates(manual=True)
    while not app._tasks.empty():
        app._tasks.get_nowait()()
    pump(app)
    assert isinstance(app.panel, MessagePanel)
    assert app.update_menu_title() == "Download new version 9.0.0…"
    app.close_panel()


def test_language_switch_rebuilds_settings_and_persists(app):
    from fastqr import i18n
    assert app.settings.language == "en" and i18n.get_language() == "en"
    app.update_release = None
    app.show_settings()
    old = app.settings_window
    pump(app)
    assert old.title() == "FastQR – Settings"

    app.set_language("pl")
    pump(app)
    window = app.settings_window
    assert window is not None and window is not old and not old.winfo_exists()
    assert window.title() == "FastQR – Ustawienia"
    assert window.language_buttons.get() == "Polski"
    assert app.update_menu_title() == "Sprawdź aktualizacje…"
    assert Settings.load(app.settings.path.parent).language == "pl"  # saved right away

    app.set_language("en")
    pump(app)
    assert app.settings_window.title() == "FastQR – Settings"
    assert Settings.load(app.settings.path.parent).language == "en"
    app.settings_window.close()
    assert app.settings_window is None
