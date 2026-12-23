"""/privacy/ (NFR-14): public, in Arabic and in English."""

import re

import pytest
from django.utils import translation
from django.utils.translation import gettext

URL = "/privacy/"


def text_of(response) -> str:
    return response.content.decode()


def test_nfr14_renders_in_arabic_right_to_left(client):
    response = client.get(URL, {"lang": "ar"})

    assert response.status_code == 200
    assert response["Content-Type"].startswith("text/html")
    assert response["Content-Language"] == "ar"
    assert '<html lang="ar" dir="rtl">' in text_of(response)
    assert "<h1>سياسة الخصوصية</h1>" in text_of(response)


def test_nfr14_renders_in_english_left_to_right(client):
    response = client.get(URL, {"lang": "en"})

    assert response.status_code == 200
    assert response["Content-Language"] == "en"
    assert '<html lang="en" dir="ltr">' in text_of(response)
    assert "<h1>Privacy policy</h1>" in text_of(response)


def test_every_text_has_an_arabic_translation(client):
    english = text_of(client.get(URL, {"lang": "en"}))
    texts = re.findall(r"<(?:h1|h2|p|li)[^>]*>([^<]+)", english)

    assert len(texts) > 25
    with translation.override("ar"):
        assert [text for text in texts if gettext(text.strip()) == text.strip()] == []


@pytest.mark.parametrize(
    ("accept", "language"), [(None, "ar"), ("en", "en"), ("ar", "ar"), ("fr", "ar")]
)
def test_without_lang_the_page_follows_the_request_and_defaults_to_arabic(client, accept, language):
    headers = {"accept-language": accept} if accept else {}

    assert client.get(URL, headers=headers)["Content-Language"] == language


def test_an_unknown_lang_is_ignored(client):
    response = client.get(URL, {"lang": "<script>"})

    assert response.status_code == 200
    assert response["Content-Language"] == "ar"
    assert "<script>" not in text_of(response)


def test_links_to_both_languages(client):
    page = text_of(client.get(URL))

    assert 'href="?lang=ar"' in page
    assert 'href="?lang=en"' in page


def test_what_the_faculty_must_confirm_is_marked(client):
    page = text_of(client.get(URL, {"lang": "en"}))

    assert "The faculty has not confirmed this text yet." in page
    assert page.count("<strong>To be confirmed</strong>") == 2


def test_the_page_is_read_only(client):
    assert client.head(URL).status_code == 200
    assert client.post(URL).status_code == 405
