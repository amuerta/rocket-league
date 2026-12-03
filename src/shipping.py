def calculate_shipping(weight, destination, express=False):
    if weight <= 0:
        raise ValueError("Weight must be positive")

    if destination == "orbit":
        cost = 5 + weight * 2
    elif destination == "mars":
        if express:
            raise ValueError("International express is unavailable")
        cost = 15 + weight * 5
    else:
        raise ValueError("Invalid destination")

    if express:
        cost *= 1.5

    return round(cost, 2)
