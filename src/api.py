from typing import Literal

from fastapi import FastAPI, HTTPException
from pydantic import BaseModel, Field

from shipping import calculate_shipping

app = FastAPI()


class ShippingRequest(BaseModel):
    weight: float = Field(gt=0, le=50)
    destination: Literal["orbit", "mars"]
    express: bool = False


@app.get("/health")
def health():
    return {"status": "ok"}


@app.post("/shipping")
def shipping(request: ShippingRequest):
    try:
        cost = calculate_shipping(
            request.weight,
            request.destination,
            request.express
        )
        return {"shipping_cost": cost}
    except ValueError as e:
        raise HTTPException(status_code=400, detail=str(e))
