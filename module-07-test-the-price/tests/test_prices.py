import cart
import prices


def test_notebook_price():
    assert prices.NOTEBOOK == 65


def test_pencil_price():
    assert prices.PENCIL == 6


def test_cart_adds_products_and_delivery():
    assert cart.total({"notebook": 1, "pencil": 1}) == 65 + 6 + 20
