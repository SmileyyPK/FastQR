import pytest
from PIL import Image

from fastqr import qr
from fastqr.scanner import detect


def test_matrix_has_finder_patterns():
    m = qr.matrix("QR w sekundę", "M")
    assert m.size >= 21 and (m.size - 17) % 4 == 0
    for x, y in [(0, 0), (m.size - 1, 0), (0, m.size - 1)]:  # rogi „oczek” są zawsze ciemne
        assert m[x, y]


def test_empty_and_too_long():
    with pytest.raises(qr.EmptyText):
        qr.matrix("", "M")
    with pytest.raises(qr.TooLong) as info:
        qr.matrix("ą" * 700, "H")  # 1400 bajtów, a H mieści 1273
    assert (info.value.size, info.value.limit) == (1400, 1273)
    qr.matrix("a" * 2953, "L")  # dokładnie na granicy – mieści się


def test_higher_correction_makes_bigger_code():
    text = "https://smileyypk.github.io/" * 4
    assert qr.matrix(text, "H").size > qr.matrix(text, "L").size


def test_image_is_sharp_with_quiet_zone():
    m = qr.matrix("abc", "M")
    img = qr.image(m, 10)
    assert img.size == ((m.size + 8) * 10,) * 2
    assert {c for _, c in img.getcolors()} == {0, 255}  # tylko czerń i biel – bez rozmycia
    assert img.getpixel((39, 39)) == 255 and img.getpixel((40, 40)) == 0
    big = qr.image_for_side(m)
    assert 900 <= big.width <= 1024
    assert qr.png_bytes(img).startswith(b"\x89PNG")


@pytest.mark.parametrize("text", [
    "https://github.com/SmileyyPK/FastQR",
    "Zażółć gęślą jaźń 🙂",
    "WIFI:S:Dom;T:WPA;P:tajne;;",
])
def test_generated_code_is_readable(text):
    """Kod, który tworzymy, odczytuje nasz własny skaner – także polskie znaki i emoji."""
    img = qr.image(qr.matrix(text, "M"), 8)
    assert detect(img) == [text]


def test_detects_several_codes_on_one_screen():
    screen = Image.new("RGB", (1400, 700), (7, 7, 8))
    for i, text in enumerate(["pierwszy", "drugi", "pierwszy"]):
        screen.paste(qr.image(qr.matrix(text, "M"), 8).convert("RGB"), (40 + i * 460, 120))
    assert detect(screen) == ["pierwszy", "drugi"]  # bez powtórek


def test_nothing_on_empty_screen():
    assert detect(Image.new("RGB", (400, 300), (7, 7, 8))) == []
