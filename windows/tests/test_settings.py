import json

from fastqr.settings import DEFAULTS, Settings
from fastqr.shortcut import MOD_CONTROL, MOD_SHIFT, Shortcut


def test_defaults_when_no_file(tmp_path):
    s = Settings.load(tmp_path)
    assert s.correction == "M" and s.copy_scan_result and not s.welcome_shown
    assert s.shortcuts == DEFAULTS


def test_round_trip_and_disabled_shortcut(tmp_path):
    s = Settings.load(tmp_path)
    s.correction = "H"
    s.copy_scan_result = False
    s.shortcuts["generate"] = Shortcut(MOD_CONTROL | MOD_SHIFT, ord("K"))
    s.shortcuts["scan"] = None  # wyłączony
    s.save()
    again = Settings.load(tmp_path)
    assert again.correction == "H" and not again.copy_scan_result
    assert again.shortcuts == {"generate": Shortcut(MOD_CONTROL | MOD_SHIFT, ord("K")), "scan": None}


def test_broken_file_falls_back_to_defaults(tmp_path):
    (tmp_path / "settings.json").write_text("{nie json", encoding="utf-8")
    assert Settings.load(tmp_path).shortcuts == DEFAULTS
    (tmp_path / "settings.json").write_text(json.dumps({"correction": "X", "shortcuts": {"scan": {"a": 1}}}))
    s = Settings.load(tmp_path)
    assert s.correction == "M" and s.shortcuts["scan"] == DEFAULTS["scan"]


def test_conflict():
    s = Settings(path=None)
    assert s.conflict(DEFAULTS["scan"], "generate") == "scan"
    assert s.conflict(Shortcut(MOD_CONTROL | MOD_SHIFT, 1), "generate") is None
