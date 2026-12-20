#!/usr/bin/env python3
"""Faux char BLE : reproduit le firmware (bugs compris) et envoie son état à index.html."""
import asyncio, json, struct, time
import websockets
from bless import BlessServer, GATTCharacteristicProperties as P, GATTAttributePermissions as A
import math

SVC = "19b10000-e8f2-537e-4f6c-d104768a1214"
CMD, BAT, SPD, TUR = (SVC.replace("19b10000", f"19b1000{i}") for i in range(1, 5))
# commande -> (gauche, droite) : 1 avant, -1 arrière, 0 stop (comme Tank::move)
MOVES = {1: (1, 1), 2: (-1, -1), 3: (0, 1), 4: (1, 0), 5: (1, -1), 6: (-1, 1), 7: (0, -1), 8: (-1, 0)}
NAMES = ["Stop", "Forward", "Backward", "TurnLeft", "TurnRight", "RotateLeft",
         "RotateRight", "TurnLeftBack", "TurnRightBack"]
JOY = SVC.replace("19b10000", "19b10005")
DEADZONE = 0.10
JOY_TIMEOUT = 500


ms = lambda: time.monotonic() * 1000
clients, logs = set(), []
last_joy_log = 0

def log(text):
    line = time.strftime("%H:%M:%S") + f".{int(time.time()*1000)%1000:03d}  {text}"
    print(line); logs.append(line)

class Motor:
    def __init__(self):
        self.state = self.target = self.pwm = self.goal = 0
        self.braking, self.last = False, 0
    def drive(self, d, speed):          # Motor::forward / backward
        self.target, self.goal = d, speed
        if self.state == -d and self.pwm > 0:
            self.braking = True; return
        self.braking, self.state, self.pwm = False, d, speed
    def stop(self):                     # comme l'original : targetState inchangé
        if self.braking: return
        if self.pwm > 0:
            self.braking, self.goal, self.last = True, 0, ms()
        else:
            self.state = 0
    def update(self):
        if not self.braking or ms() - self.last < 10: return
        self.last = ms()
        self.pwm = max(0, self.pwm - 5)
        if self.pwm == 0:
            if self.target: self.drive(self.target, self.goal)
            else: self.state, self.braking = 0, False
    def set_signed(self, v):            # v entre -255 et 255
        v = int(v)
        if v > 0: self.drive(1, v)
        elif v < 0: self.drive(-1, -v)
        else: self.stop()

class Tank:
    def __init__(self):
        self.l, self.r = Motor(), Motor()
        self.cur, self.speed = 0, 150   # 150 supposé : voir Tank.hpp
        self.volts, self.measured = 12.6, 12.6
        self.t_measure, self.t_low, self.low = 0, 0, False
        self.joy_t = 0
    def mov_stop(self):
        self.l.stop(); self.r.stop(); self.cur = 0
    def move(self, d, speed):
        if self.low: return self.mov_stop()
        if d == self.cur and speed == self.speed: return
        if d in MOVES:
            for motor, way in zip((self.l, self.r), MOVES[d]):
                motor.drive(way, speed) if way else motor.stop()
        else:
            self.mov_stop()
        self.cur, self.speed = d if d in MOVES else 0, speed
    def update(self):
        self.l.update(); self.r.update()
        now = ms()
        if now - self.t_measure >= 500:
            self.t_measure, self.measured = now, self.volts
        if 0 < self.measured < 10.5:
            self.t_low = self.t_low or now
            if now - self.t_low > 1500:
                if not self.low: log("Batterie critique : moteurs coupés")
                self.low = True; self.mov_stop()
        else:
            self.t_low = 0
        if self.joy_t and ms() - self.joy_t > JOY_TIMEOUT:
            self.joy_t = 0; self.mov_stop(); log("Joystick : plus de trame, arrêt")
    def joystick(self, x, y):
        self.joy_t = ms()
        if self.low: return self.mov_stop()
        x, y = max(-1, min(1, x)), max(-1, min(1, y))
        if math.hypot(x, y) < DEADZONE:
            l = r = 0.0
        else:
            l, r = y + x, y - x                  # mixage arcade
            m = max(1.0, abs(l), abs(r))         # on ramène dans [-1, 1]
            l, r = l / m, r / m
        self.cur = 0                             # les boutons restent utilisables
        self.l.set_signed(l * self.speed)        # échelle = curseur de vitesse
        self.r.set_signed(r * self.speed)
        return l, r
    
    def readValue(self, l, r):
        self.joy_t = ms()
        if self.low:
            self.mov_stop(); return None

        l*=2
        r*=2
        
        self.l.set_signed(l)
        self.r.set_signed(r)

        l = max(-255, min(255, l))      # norm peut dépasser 1 dans les coins
        r = max(-255, min(255, r))

        return l, r


    def joystick_perso(self, x, y):
        self.joy_t = ms()
        if self.low:
            self.mov_stop(); return None
        x, y = max(-1, min(1, x)), max(-1, min(1, y))
        alpha = -1 if y < 0 else 1

        norm = math.hypot(x, y)
        if norm < DEADZONE:
            l = r = 0.0
        elif x > 0:
            l, r = alpha * norm * 255, y * 255
        else:
            l, r = y * 255, alpha * norm * 255

        
        transition = max(0, min(1, 1 - abs(y) / 0.2))

        if x != 0:
            rotation_l = math.copysign(127.5, x)
            rotation_r = -math.copysign(127.5, x)

            l = (1 - transition) * l + transition * rotation_l
            r = (1 - transition) * r + transition * rotation_r


        l = max(-255, min(255, l))      # norm peut dépasser 1 dans les coins
        r = max(-255, min(255, r))
        self.cur = 0
        self.l.set_signed(l)
        self.r.set_signed(r)
        return l, r

tank = Tank()

def on_write(char, value, **kwargs):
    uuid, data = str(char.uuid).lower(), bytes(value)
    char.value = bytearray(data)
    hexa = data.hex(" ")
    if not data: return
    if uuid == CMD:
        c = data[0]
        log(f"commande [{hexa}] {NAMES[c] if c < 9 else 'inconnue'}")
        tank.move(c if c in MOVES else 0, tank.speed)
    elif uuid == SPD:
        log(f"vitesse  [{hexa}] {data[0]}")
        tank.move(tank.cur, data[0])
    elif uuid == JOY:
        joy_t = ms()
        if len(data) != 2:
            return log(f"joystick [{hexa}] ignoré : 2 octets attendus")
        x, y = struct.unpack("<bb", data)
        res = tank.readValue(x, y) #tank.joystick_perso(x, y)
        global last_joy_log
        if res and ms() - last_joy_log > 50:   # sinon 20 lignes/s
            last_joy_log = ms()
            log(f"joystick x={x:+.2f} y={y:+.2f} -> G={res[0]:+.2f} D={res[1]:+.2f}")
    elif uuid == TUR:
        if len(data) != 4:
            return log(f"tourelle [{hexa}] ignorée : 4 octets attendus")
        wanted = struct.unpack(">h", data[2:4])[0]
        actual = struct.unpack(">h", data[1:3])[0]
        log(f"tourelle [{hexa}] ordre={data[1]} step voulu={wanted}, lu par main.cpp={actual}")


def on_read(char, **kwargs):
    return char.value

async def ws_handler(ws):
    clients.add(ws)
    try:
        async for raw in ws:
            msg = json.loads(raw)
            if "volts" in msg: tank.volts = float(msg["volts"])
            if "reset" in msg:
                tank.__init__(); log("Redémarrage de la carte simulée")
    finally:
        clients.discard(ws)

async def main():
    server = BlessServer(name="MOUHAHA", loop=asyncio.get_running_loop())
    server.read_request_func, server.write_request_func = on_read, on_write
    started = False
    try:  
        await server.add_new_service(SVC)
        rw = P.read | P.write
        perm = A.readable | A.writeable
        for uuid, props, init in [(CMD, rw, b"\x00"), (BAT, P.read | P.notify, struct.pack("<f", 12.6)),
                                (SPD, rw, b"\x96"), (TUR, rw | P.write_without_response, bytes(4)),
                                (JOY, P.write | P.write_without_response, bytes(8)),]:
            await server.add_new_characteristic(SVC, uuid, props, bytearray(init), perm)
        await server.start()
        started = True
        log("MOUHAHA annoncé en BLE")
        linked, t_bat, t_ui = False, 0, 0
        async with websockets.serve(ws_handler, "localhost", 8765):
            while True:
                now_linked = await server.is_connected()
                if now_linked != linked:
                    linked = now_linked
                    log("App abonnée" if linked else "App déconnectée")
                # comme main.cpp : tank.update() ne tourne que si l'app est connectée
                if linked:
                    tank.update()
                    if ms() - t_bat >= 2000:
                        t_bat = ms()
                        server.get_characteristic(BAT).value = bytearray(struct.pack("<f", tank.measured))
                        server.update_value(SVC, BAT)
                if ms() - t_ui >= 50:
                    t_ui = ms()
                    state = json.dumps({"l": tank.l.state * tank.l.pwm, "r": tank.r.state * tank.r.pwm,
                                        "linked": linked, "low": tank.low, "speed": tank.speed, "logs": logs[:]})
                    logs.clear()
                    websockets.broadcast(clients, state)
                await asyncio.sleep(0.005)
    finally:
        if started:
            try:
                await server.stop()
                log("Serveur BLE arrêté")
            except Exception as e:
                log(f"Arrêt du serveur BLE impossible : {e}")

if __name__ == "__main__":
    try:
        asyncio.run(main())
    except KeyboardInterrupt:
        pass
