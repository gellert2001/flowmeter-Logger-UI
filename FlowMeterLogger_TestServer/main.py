import asyncio
import json
import random
from websockets.asyncio.server import serve
from websockets.exceptions import ConnectionClosed
import sys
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

async def main(ip):
    # "0.0.0.0" -> elérhető helyi gépről, emulátorról és telefonról is
    async with serve(handler, ip, 8765):
        print(f"WebSocket szerver fut: ws://{ip}:8765")
        await asyncio.Future()  # örökké fut

if __name__ == "__main__":
    if len(sys.argv) != 2:
        print("Használat: python main.py <IP_CÍM>")
        sys.exit(1)
    try:
        asyncio.run(main(sys.argv[1]))
    except KeyboardInterrupt:
        print("\nSzerver leállítva.")