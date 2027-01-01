import cart


def test_three_pens_cost_three_times_the_price():
    assert cart.total({"pen": 3}) == 3 * 10 + 20
