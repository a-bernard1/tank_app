#include <Arduino.h>
#include <AccelStepper.h>
#include <Transmission.hpp>
#include <SoftwareSerial.h>
#define LASER_PIN 2

AccelStepper stepper1(4,8,10,9,11);
AccelStepper stepper2(4,3,5,4,7);
SoftwareSerial serial(12, 13);
Transmission transmission(serial);


void setup() {
    Serial.begin(9600);
    serial.begin(19200); 

    stepper1.setMaxSpeed(500.0);
    stepper1.setAcceleration(300.0);
    stepper2.setMaxSpeed(500.0);
    stepper2.setAcceleration(300.0);

    pinMode(LASER_PIN, OUTPUT);

    Serial.println("READY");
}

void loop() {
    byte order[4];
    int8_t cmd;
    uint8_t type = transmission.update(order, cmd);

    if(type==1){

        int16_t rotation = 0;
        int16_t elevation = 0;

        rotation = 4*((int16_t)order[0]<<8 | order[1]);
        elevation = 4*((int16_t)order[2]<<8 | order[3]);

        stepper1.move(elevation);
        stepper2.move(rotation);
    } else if(type==2){
        if(cmd){
            digitalWrite(LASER_PIN, HIGH);
        } else if(cmd==0){
            digitalWrite(LASER_PIN, LOW);
        }
    }

    if(stepper1.distanceToGo()!=0){
        stepper1.run();
    } else {
        stepper1.disableOutputs();
    }

    if(stepper2.distanceToGo()!=0){
        stepper2.run();
    } else {
        stepper2.disableOutputs();
    }
}