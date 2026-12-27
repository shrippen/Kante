"""What forced colours would take away: the rail of a slider and the mark of a table row. Part of
check-behaviour.py. Each check takes (page, js) and returns what it missed, empty when all is well."""
import base64

from behaviour_page import DESKTOP, open_page

RANGE = ('<div class="range" style="width:300px"><div class="range-row">'
         '<input type="range" value="0" aria-label="At"></div></div>')
ROW = "<tr{}><td>A</td><td>B</td></tr>"
TABLE = ('<table class="table"><tbody>' + ROW.format(' aria-selected="true"') + ROW.format(' aria-current="true"')
         + ROW.format("") + "</tbody></table>")
# How many colours stand in the pixel column right of the middle, far from the thumb.
COLOURS = """src => new Promise(done => { const image = new Image()
  image.onload = () => { const canvas = document.createElement('canvas')
    canvas.width = image.width; canvas.height = image.height
    const context = canvas.getContext('2d'); context.drawImage(image, 0, 0)
    const data = context.getImageData(Math.floor(image.width * .8), 0, 1, image.height).data
    const seen = new Set()
    for (let i = 0; i < data.length; i += 4) { seen.add(data.slice(i, i + 3).join()) }
    done(seen.size) }
  image.src = src })"""


def opened(page, body):
    own = page.context.browser.new_page(viewport=DESKTOP, forced_colors="active")
    open_page(own, "", body)
    return own


def rail(page, _js):
    own = opened(page, RANGE)
    shot = base64.b64encode(own.locator("input").screenshot()).decode()
    colours = own.evaluate(COLOURS, f"data:image/png;base64,{shot}")
    own.close()
    return "" if colours > 1 else "the slider has no rail"


def marked_row(page, _js):
    own = opened(page, TABLE)
    found = own.evaluate("() => [...document.querySelectorAll('tr')].map((r) => getComputedStyle(r).outlineStyle)")
    own.close()
    return "" if found == ["solid", "solid", "none"] else f"outlines of selected, running and other row: {found}"


CHECKS = {"slider rail forced": rail, "marked row forced": marked_row}
