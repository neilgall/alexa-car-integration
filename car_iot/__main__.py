import asyncio
import time

from car_iot.car_iot import enable_heater, get_heater_state
from car_iot.shadow import change_shadow_value, connect_iot


def callback(state: str):
    asyncio.run(enable_heater(state == "on"))


async def update():
    state = await get_heater_state()
    change_shadow_value("on" if state else "off")
    print(f"Updated shadow state: {state}")


def main():
    connect_iot(callback)

    while True:
        asyncio.run(update())
        time.sleep(1800)


if __name__ == "__main__":
    main()
