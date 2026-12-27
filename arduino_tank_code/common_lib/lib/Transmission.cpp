#include "Transmission.hpp"

Transmission::Transmission(Stream& serial) :
    serial(serial){}


void Transmission::begin(long speed){
}

void Transmission::sendOrder(int16_t rotation, int16_t elevation){
    byte order[6];
    order[0] = HEADER_MESSAGE;
    order[1] = (rotation>>8) & 0xFF;
    order[2] = rotation & 0xFF;
    order[3] = (elevation >> 8) & 0xFF;
    order[4] = elevation & 0xFF;
    order[5] = order[1]^order[2]^order[3]^order[4];
    serial.write(order, 6);
}


void Transmission::sendOneByteOrder(int8_t cmd){
    byte order[2];
    order[0] = HEADER_MESSAGE2;
    order[1] = cmd;
    order[2] = ~cmd;
    serial.write(order,3);
}


uint8_t Transmission::update(byte order[], int8_t &cmd){
    while (serial.available()>=3){
        byte header = serial.peek();

        if(header==HEADER_MESSAGE){
            if(serial.available()<6){
                return 0;
            }
            byte f[6];
            for(byte i=0; i<6; i++){
                f[i]=serial.read();
            }
            if((f[1]^f[2]^f[3]^f[4])==f[5]){
                memcpy(order, f+1, 4);
                return 1;
            }
        }else if(header==HEADER_MESSAGE2){
            serial.read();
            cmd = (int8_t)serial.read();
            if(serial.read()==(byte)~cmd){
                return 2;
            }else return 0;
        } else {
            serial.read();
        }
    }
    return 0;
}
