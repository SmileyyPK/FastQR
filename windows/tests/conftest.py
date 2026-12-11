import pytest

from fastqr import i18n


@pytest.fixture(autouse=True)
def english():
    """Every test starts in English (the default) and leaves the language as it found it."""
    i18n.set_language("en")
    yield
    i18n.set_language("en")
