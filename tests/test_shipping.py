import pytest
from shipping import calculate_shipping


def test_orbit():
    assert calculate_shipping(2, "orbit") == 9


def test_mars():
    assert calculate_shipping(2, "mars") == 25


def test_express():
    assert calculate_shipping(2, "orbit", True) == 13.5


def test_zero_weight():
    with pytest.raises(ValueError):
        calculate_shipping(0, "orbit")


def test_negative_weight():
    with pytest.raises(ValueError):
        calculate_shipping(-1, "orbit")


def test_invalid_destination():
    with pytest.raises(ValueError):
        calculate_shipping(2, "unknown")


def test_mars_express():
    with pytest.raises(ValueError):
        calculate_shipping(2, "mars", True)
