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


bool Transmission::readOrder(byte order[]){
    bool received=false;
    while(serial.available()>=6){
        if(serial.peek() != HEADER_MESSAGE){
            serial.read();
            continue;
        }
        byte f[6];
        for(byte i=0; i<6; i++){
            f[i]=serial.read();
        }
        if((f[1]^f[2]^f[3]^f[4])==f[5]){
            memcpy(order, f+1, 4);
            received=true;
        }
    }
    return received;
}

bool Transmission::decodeOrder(byte order[]){
    
}