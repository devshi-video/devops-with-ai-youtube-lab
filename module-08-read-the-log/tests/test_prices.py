import pytest

import cart
import prices
import product_page


@pytest.mark.parametrize("pieces", range(1, 141))
@pytest.mark.parametrize("product", product_page.PRODUCTS, ids=lambda product: product["id"])
def test_total_has_no_error(product, pieces):
    assert cart.total({product["id"]: pieces}) == product["price"] * pieces + prices.DELIVERY


def test_prices_that_meera_wants():
    assert (prices.NOTEBOOK, prices.PENCIL, prices.HIGHLIGHTER) == (65, 6, 30)
