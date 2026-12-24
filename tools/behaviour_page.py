"""The test pages of check-behaviour.py: the built stylesheet and scripts, served as from the site."""
from pathlib import Path

from playwright.sync_api import Error as PlaywrightError, TimeoutError as PlaywrightTimeout

KANTE = Path(__file__).resolve().parent.parent
HOST = "https://shrippen.github.io/"
TEST_PAGE = HOST + "test.html"
WAIT_MS = 3000          # for one result to show; the slowest, the copy tick going, takes 1.5 s
FONT_FAMILIES = {"Rajdhani", "JetBrains Mono", "Spectral"}  # what v1/fonts.css declares
# A face is fetched only once some text uses it, and check() or ready say nothing about one that none
# does yet: ask for every face
LOAD_FONTS = """() => Promise.all([...document.fonts].map(face => face.load()))
  .then(faces => faces.map(face => face.family.replace(/["']/g, '')))"""
PHONE = {"width": 390, "height": 700}
DESKTOP = {"width": 900, "height": 700}


class Miss(Exception):
    """A result the user should see and does not."""


def serve(route):
    """The checkout's own files, nothing from anywhere else."""
    url = route.request.url
    path = KANTE / url.removeprefix(HOST).replace("v1/", "docs/v1/", 1)
    if url.startswith(HOST) and path.is_file():
        route.fulfill(path=path)
    else:
        route.abort()


def show(page, js, body):
    """A page with the body and the script."""
    page.set_content(f"<!doctype html><html><body>{body}<script>{js}</script></body></html>")


def open_page(page, js, body, stubs=()):
    """A styled page at the site's address (clipboard and reload need one). A callable body is
    asked again on every load, as a server renders its state; stubs are (address, handler) routes."""
    css = (KANTE / "docs/v1/shrippen.css").read_text()

    def render(route):
        text = body() if callable(body) else body
        route.fulfill(content_type="text/html; charset=utf-8", body=(
            f'<!doctype html><html lang="en"><head><meta charset="utf-8">'
            f'<meta name="viewport" content="width=device-width, initial-scale=1"><style>{css}</style>'
            f"<script>{js}</script></head><body>{text}</body></html>"))

    page.route("**/*", serve)
    for address, handler in (*stubs, (TEST_PAGE, render)):
        page.route(address, handler)
    page.goto(TEST_PAGE)


def expect(page, condition, what, arg=None, timeout=WAIT_MS):
    """Wait until the JavaScript condition holds, else miss with `what`."""
    try:
        page.wait_for_function(condition, arg=arg, timeout=timeout)
    except PlaywrightTimeout:
        raise Miss(what) from None


def load_fonts(page):
    """All of Kante's faces, loaded before anything is measured; the page has to link v1/fonts.css."""
    try:
        loaded = set(page.evaluate(LOAD_FONTS))
    except PlaywrightError as error:
        raise Miss(f"a font did not load: {error.message.splitlines()[0]}") from None
    if missing := FONT_FAMILIES - loaded:
        raise Miss(f"fonts not loaded: {', '.join(sorted(missing))}")
