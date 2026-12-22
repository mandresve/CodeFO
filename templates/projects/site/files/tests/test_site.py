import unittest
from html.parser import HTMLParser
from pathlib import Path
from urllib.parse import unquote, urlsplit

PUBLIC = Path(__file__).resolve().parent.parent / "public"


class Page(HTMLParser):
    """What the tests need to know about one page."""

    def __init__(self, path):
        super().__init__()
        self.path = path
        self.name = str(path.relative_to(PUBLIC))
        self.tags = []
        self.title = ""
        self._in_title = False
        self.feed(path.read_text(encoding="utf-8"))

    def handle_starttag(self, tag, attrs):
        self.tags.append((tag, dict(attrs)))
        self._in_title = tag == "title"

    def handle_endtag(self, tag):
        self._in_title = False

    def handle_data(self, data):
        if self._in_title:
            self.title += data

    def all(self, tag):
        return [attrs for name, attrs in self.tags if name == tag]

    def ids(self):
        return [attrs["id"] for _, attrs in self.tags if "id" in attrs]


def pages():
    return [Page(path) for path in sorted(PUBLIC.rglob("*.html"))]


class SiteTest(unittest.TestCase):
    def test_every_page_has_title_language_and_description(self):
        self.assertTrue(pages(), "there are no pages in public/")
        for page in pages():
            self.assertTrue(page.title.strip(), page.name + ": no title")
            self.assertTrue(page.all("html")[0].get("lang"), page.name + ": no lang")
            texts = [meta.get("content") for meta in page.all("meta") if meta.get("name") == "description"]
            self.assertTrue(texts and texts[0], page.name + ": no description")

    def test_every_page_has_one_h1(self):
        for page in pages():
            self.assertEqual(len(page.all("h1")), 1, page.name + ": it needs exactly one h1")

    def test_local_links_and_files_exist(self):
        for page in pages():
            for _, attrs in page.tags:
                for link in (attrs.get("href"), attrs.get("src")):
                    if link:
                        self.check_link(page, link)

    def check_link(self, page, link):
        parts = urlsplit(link)
        if parts.scheme in ("http", "https", "mailto", "tel") or parts.netloc:
            return
        self.assertFalse(parts.path.startswith("/"), page.name + ": " + link + " breaks in a subfolder, make it relative")
        target = page.path.parent / unquote(parts.path) if parts.path else page.path
        if target.is_dir():
            target = target / "index.html"
        self.assertTrue(target.is_file(), page.name + ": " + link + " does not exist")
        if parts.fragment and target.suffix == ".html":
            self.assertIn(parts.fragment, Page(target).ids(), page.name + ": " + link + " has no such id")

    def test_every_image_has_alt(self):
        for page in pages():
            for image in page.all("img"):
                self.assertIn("alt", image, page.name + ": an image without alt: " + str(image.get("src")))

    def test_ids_are_unique(self):
        for page in pages():
            ids = page.ids()
            self.assertEqual(len(ids), len(set(ids)), page.name + ": a repeated id")


if __name__ == "__main__":
    unittest.main()
