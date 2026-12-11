from fastqr import i18n
from fastqr.shortcut import (GENERATE_DEFAULT, MOD_ALT, MOD_CONTROL, MOD_SHIFT, MOD_WIN, NEEDS_MODIFIERS,
                             ONLY_MODIFIER, SCAN_DEFAULT, RecordingProblem, Shortcut, from_keypress)


def test_labels():
    assert GENERATE_DEFAULT.label == "Ctrl+Alt+Q"
    assert SCAN_DEFAULT.label == "Ctrl+Alt+W"
    assert Shortcut(MOD_CONTROL | MOD_SHIFT, 0x20).label == "Ctrl+Shift+Space"
    assert Shortcut(0, 0x74).label == "F5"


def test_json_round_trip():
    s = Shortcut(MOD_CONTROL | MOD_ALT | MOD_SHIFT, ord("K"))
    assert Shortcut.from_json(s.to_json()) == s
    assert Shortcut.from_json({"mods": "x"}) is None
    assert Shortcut.from_json(None) is None


def test_recording_rules():
    assert from_keypress(0x11, MOD_CONTROL) is ONLY_MODIFIER
    assert from_keypress(ord("Q"), MOD_CONTROL) is NEEDS_MODIFIERS  # jeden modyfikator psuje pisanie
    assert from_keypress(ord("Q"), MOD_SHIFT) is NEEDS_MODIFIERS
    assert from_keypress(ord("K"), MOD_CONTROL | MOD_SHIFT) == Shortcut(MOD_CONTROL | MOD_SHIFT, ord("K"))
    assert from_keypress(0x77, 0) == Shortcut(0, 0x77)  # F8 może być sam


def test_polish_altgr_letters_are_refused():
    problem = from_keypress(ord("S"), MOD_CONTROL | MOD_ALT)
    assert isinstance(problem, RecordingProblem) and "ś" in problem and "Polish keyboard" in str(problem)
    assert isinstance(from_keypress(ord("A"), MOD_CONTROL | MOD_ALT | MOD_SHIFT), RecordingProblem)
    assert from_keypress(ord("S"), MOD_CONTROL | MOD_ALT | MOD_WIN) == Shortcut(MOD_CONTROL | MOD_ALT | MOD_WIN, ord("S"))
    assert isinstance(from_keypress(ord("Q"), MOD_CONTROL | MOD_ALT), Shortcut)
    # domyślne skróty nie mogą trafiać na polskie znaki
    for s in (GENERATE_DEFAULT, SCAN_DEFAULT):
        assert from_keypress(s.vk, s.mods) == s


def test_texts_follow_the_language():
    space = Shortcut(MOD_CONTROL | MOD_SHIFT, 0x20)
    assert str(NEEDS_MODIFIERS).startswith("Use at least two")
    assert not ONLY_MODIFIER and str(ONLY_MODIFIER) == ""
    i18n.set_language("pl")
    assert space.label == "Ctrl+Shift+Spacja"
    assert str(NEEDS_MODIFIERS).startswith("Użyj co najmniej dwóch")
    assert "na polskiej klawiaturze „ś”" in str(from_keypress(ord("S"), MOD_CONTROL | MOD_ALT))
