"""The product page: what the shop sells. The prices come from prices.py."""
import prices

PRODUCTS = [
    {"id": "notebook",     "name": "Notebook",     "about": "200 pages, ruled",        "price": prices.NOTEBOOK},
    {"id": "pen",          "name": "Pen",          "about": "Blue, smooth writing",    "price": prices.PEN},
    {"id": "pencil",       "name": "Pencil",       "about": "HB, with an eraser",      "price": prices.PENCIL},
    {"id": "eraser",       "name": "Eraser",       "about": "Soft and clean",          "price": prices.ERASER},
    {"id": "ruler",        "name": "Ruler",        "about": "15 cm, clear marks",      "price": prices.RULER},
    {"id": "marker",       "name": "Marker",       "about": "Purple, for headings",    "price": prices.MARKER},
    {"id": "sticky_notes", "name": "Sticky notes", "about": "100 sheets, yellow",      "price": prices.STICKY_NOTES},
    {"id": "geometry_box", "name": "Geometry box", "about": "Compass, set squares",    "price": prices.GEOMETRY_BOX},
    {"id": "highlighter",  "name": "Highlighter",  "about": "Yellow, for what matters","price": prices.HIGHLIGHTER},
]
