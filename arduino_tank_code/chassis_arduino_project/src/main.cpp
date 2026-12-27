#include <Arduino.h>
#include <ArduinoBLE.h>
#include "Motor.hpp"
#include "Battery.hpp"
#include "Tank.hpp"
#include "Transmission.hpp"



BLEService tankService("19B10000-E8F2-537E-4F6C-D104768A1214"); // Bluetooth® Low Energy LED Service
// Bluetooth® Low Energy LED Switch Characteristic - custom 128-bit UUID, read and writable by central
BLEByteCharacteristic switchCharacteristic("19B10001-E8F2-537E-4F6C-D104768A1214", BLERead | BLEWrite);
BLEFloatCharacteristic batteryVoltageChar("19B10002-E8F2-537E-4F6C-D104768A1214", BLERead | BLENotify);
BLEByteCharacteristic speedCharacteristic("19B10003-E8F2-537E-4F6C-D104768A1214", BLERead | BLEWrite);
BLECharacteristic turretCharacteristic("19B10004-E8F2-537E-4F6C-D104768A1214", BLERead | BLEWrite | BLEWriteWithoutResponse, 4, true);
BLECharacteristic joystickCharacteristic("19B10005-E8F2-537E-4F6C-D104768A1214", BLERead | BLEWrite | BLEWriteWithoutResponse, 2, true);
BLEByteCharacteristic laserCharacteristic("19B10006-E8F2-537E-4F6C-D104768A1214", BLERead | BLEWrite);


Motor leftMotor(10, 9, 4, 5);
Motor rightMotor(3, 11, 7, 8);
Battery battery(A0);
Transmission transmission(Serial1);


Tank tank = Tank(leftMotor, rightMotor, battery);

unsigned long lastBrakeTime=0;

void setup() {
	Serial.begin(115200);
	Serial1.begin(19200);
	tank.begin();

    if (!BLE.begin()) {
        Serial.println("starting Bluetooth® Low Energy module failed!");
    	while (1);
  	}

	// set advertised local name and service UUID:
	BLE.setLocalName("MOUHAHA");

	BLE.setAdvertisedService(tankService);

	// add the characteristic to the service
	tankService.addCharacteristic(switchCharacteristic);
	tankService.addCharacteristic(batteryVoltageChar);
	tankService.addCharacteristic(speedCharacteristic);
	tankService.addCharacteristic(turretCharacteristic);
	tankService.addCharacteristic(joystickCharacteristic);
	tankService.addCharacteristic(laserCharacteristic);


	// add service
	BLE.addService(tankService);

	// set the initial value for the characteristic:
	switchCharacteristic.writeValue(0);
	batteryVoltageChar.writeValue(12.6);
	speedCharacteristic.writeValue(150);
	laserCharacteristic.writeValue(0);

	// start advertising
	BLE.advertise();
}

void updateBatteryBLE(){
	if(millis()-lastBrakeTime >=2000){
		lastBrakeTime = millis();
		float voltage = battery.getVoltage();

		Serial.print("TEST main::updateBatteryBLE: voltage = ");
		Serial.println(voltage);

		batteryVoltageChar.writeValue(voltage);
	}
}


void loop() {
  	BLEDevice central = BLE.central();

	if(central){
		while(central.connected()){
			tank.update();
			updateBatteryBLE();
			if(switchCharacteristic.written()){
				uint8_t cmd_received = switchCharacteristic.value();
				Direction dir = tank.command(cmd_received); 
				tank.move(dir, tank.getSpeed());
			}
			if(joystickCharacteristic.written()){
				byte command[2];
				int received=joystickCharacteristic.readValue(command, sizeof(command));
				if(received==2){
					int8_t l=command[0];
					int8_t r=command[1];
					tank.joystickMove(l, r);
				}
			}
			if(speedCharacteristic.written()){
				uint8_t newSpeed = speedCharacteristic.value();
				tank.setSpeed(newSpeed);
			}
			if(turretCharacteristic.written()){
				Serial.println("BLE tourelle en attente");
				byte order[4];

				int received = turretCharacteristic.readValue(order, sizeof(order));

				if(received==4){
					int16_t rotation = ((int16_t)order[0]<<8)|order[1];
					int16_t elevation = ((int16_t)order[2]<<8)|order[3];
					transmission.sendOrder(rotation, elevation);
					Serial.print("ROTA : ");
					Serial.println(rotation);
					Serial.print("ELEV : ");
					Serial.println(elevation);
				}
			}
			if(laserCharacteristic.written()){
				Serial.println("ordre laser reçu");
				int order = laserCharacteristic.value();
				transmission.sendOneByteOrder(order);
			}
		}
	}
}
