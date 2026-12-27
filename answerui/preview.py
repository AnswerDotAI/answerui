"""Live previews for AnswerUI's HTML foundation notebooks."""

from fasthtml.jupyter import Preview
from . import assets

def preview(
    markup,        # HTML to render
    *,
    css=None,      # Replacement stylesheet; None uses the distributed AnswerUI CSS
    js='',         # Inline module for a live example
    width='100%',  # Frame width as a CSS length
    height=None,   # Fixed height as a CSS length; None fits the content
):
    "Show an isolated, replayable HTML example. Store its markup in the notebook."
    if css is None: css = (assets / 'styles.css').read_text(encoding='utf-8')
    script = f'<script type="module">{js}</script>' if js else ''
    doc = (f'<!doctype html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width">'
        f'<style>{css} body {{ min-block-size: auto; }}</style></head><body ui>{markup}{script}</body></html>')
    return Preview(markup, doc, height=height, width=width)
