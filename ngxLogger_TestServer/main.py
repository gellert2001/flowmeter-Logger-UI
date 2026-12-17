import asyncio
import json
import random
from websockets.asyncio.server import serve
from websockets.exceptions import ConnectionClosed

def generate_random_data():
    data = {
        "value": round(random.uniform(20.0, 30.0), 2),
        
    }
    return json.dumps(data)

async def handler(websocket):
    print(f"Kliens csatlakozott: {websocket.remote_address}")
    try:
        while True:
            data = generate_random_data()
            await websocket.send(data)
            await asyncio.sleep(1)
    except ConnectionClosed:
        print(f"Kliens lecsatlakozott: {websocket.remote_address}")

async def main():
    # "0.0.0.0" -> elérhető helyi gépről, emulátorról és telefonról is
    async with serve(handler, "0.0.0.0", 8765):
        print("WebSocket szerver fut: ws://0.0.0.0:8765")
        await asyncio.Future()  # örökké fut

if __name__ == "__main__":
    try:
        asyncio.run(main())
    except KeyboardInterrupt:
        print("\nSzerver leállítva.")