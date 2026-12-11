"""Translations: English is the default, Polish is complete, placeholders match."""

import json
import string

import pytest

from fastqr import i18n
from fastqr.i18n import STRINGS, t
from fastqr.panels import char_count
from fastqr.payload import classify
from fastqr.settings import Settings, action_title


def placeholders(text: str) -> set[str]:
    return {name for _, name, _, _ in string.Formatter().parse(text) if name}


def test_english_is_the_default():
    assert i18n.DEFAULT == "en"
    assert i18n.get_language() == "en"
    assert t("menu.quit") == "Quit"


def test_every_key_exists_in_both_languages():
    assert set(STRINGS) == set(i18n.LANGUAGES) == {"en", "pl"}
    assert set(STRINGS["en"]) == set(STRINGS["pl"])
    for language in STRINGS.values():
        assert all(isinstance(text, str) and text for text in language.values())


@pytest.mark.parametrize("key", sorted(STRINGS["en"]))
def test_placeholders_match(key):
    assert placeholders(STRINGS["en"][key]) == placeholders(STRINGS["pl"][key])


def test_switching_to_polish_changes_texts():
    assert action_title("generate") == "QR code from clipboard"
    assert classify("tel:123").label == "Phone"
    i18n.set_language("pl")
    assert i18n.get_language() == "pl"
    assert action_title("generate") == "Kod QR ze schowka"
    assert classify("tel:123").label == "Telefon"
    assert t("update.latest_text", version="1.3.0") == "FastQR 1.3.0 jest aktualny."


def test_unknown_language_falls_back_to_english():
    i18n.set_language("de")
    assert i18n.get_language() == "en"
    assert i18n.normalize(None) == "en"


def test_plural_forms():
    assert [char_count(n) for n in (1, 2, 5, 22)] == ["1 character", "2 characters", "5 characters", "22 characters"]
    i18n.set_language("pl")
    assert [char_count(n) for n in (1, 2, 5, 12, 22, 25)] == [
        "1 znak", "2 znaki", "5 znaków", "12 znaków", "22 znaki", "25 znaków"]


def test_language_setting_defaults_to_english_and_persists(tmp_path):
    assert Settings.load(tmp_path).language == "en"
    # older settings file without a "language" key -> English
    (tmp_path / "settings.json").write_text(json.dumps({"correction": "H"}), encoding="utf-8")
    assert Settings.load(tmp_path).language == "en"

    s = Settings.load(tmp_path)
    s.language = "pl"
    s.save()
    assert Settings.load(tmp_path).language == "pl"

    (tmp_path / "settings.json").write_text(json.dumps({"language": "xx"}), encoding="utf-8")
    assert Settings.load(tmp_path).language == "en"
