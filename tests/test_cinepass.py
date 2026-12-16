import unittest
from pathlib import Path
from html.parser import HTMLParser


# CinePass project root directory
BASE_DIR = Path(__file__).resolve().parent.parent


class CinePassHTMLParser(HTMLParser):

    def __init__(self):
        super().__init__()
        self.scripts = []
        self.styles = []
        self.buttons = 0

    def handle_starttag(self, tag, attrs):
        attrs = dict(attrs)

        if tag == "script" and attrs.get("src"):
            self.scripts.append(attrs["src"])

        if tag == "link":
            if attrs.get("rel") == "stylesheet":
                self.styles.append(attrs.get("href"))

        if tag == "button":
            self.buttons += 1


class TestCinePass(unittest.TestCase):

    @classmethod
    def setUpClass(cls):

        cls.index_file = BASE_DIR / "index.html"

        if not cls.index_file.exists():
            raise FileNotFoundError(
                "CinePass index.html file not found"
            )

        cls.html = cls.index_file.read_text(
            encoding="utf-8"
        )

        cls.parser = CinePassHTMLParser()
        cls.parser.feed(cls.html)

    # Test 1: Homepage
    def test_homepage_exists(self):

        self.assertTrue(
            self.index_file.exists()
        )

    # Test 2: HTML Structure
    def test_html_structure(self):

        self.assertIn(
            "<html",
            self.html.lower()
        )

        self.assertIn(
            "</html>",
            self.html.lower()
        )

    # Test 3: Website Title
    def test_website_title(self):

        self.assertIn(
            "<title",
            self.html.lower()
        )

    # Test 4: CSS and JavaScript Files
    def test_assets_exist(self):

        assets = (
            self.parser.scripts +
            self.parser.styles
        )

        for asset in assets:

            if not asset:
                continue

            if asset.startswith(
                ("http:", "https:", "//", "data:")
            ):
                continue

            asset = asset.split("?")[0]
            asset = asset.split("#")[0]
            asset = asset.lstrip("/")

            file_path = BASE_DIR / asset

            self.assertTrue(
                file_path.exists(),
                f"Missing file: {asset}"
            )

    # Test 5: Interactive Features
    def test_interactive_elements(self):

        has_script = (
            "<script" in self.html.lower()
        )

        has_button = (
            self.parser.buttons > 0
        )

        self.assertTrue(
            has_script or has_button,
            "No interactive elements found"
        )


if __name__ == "__main__":
    unittest.main()