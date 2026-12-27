#ifndef DEF_TRANSMISSION
#define DEF_TRANSMISSION
#define HEADER_MESSAGE 0xAA
#define HEADER_MESSAGE2 0xFF

//#include <cstdint>
#include <Arduino.h>
#include <SoftwareSerial.h>

class Transmission{
    private:
        Stream& serial;

    public: 
        explicit Transmission(Stream& serial);

        void begin(long speed);

        void sendOrder(int16_t rotation, int16_t elevation);
        void sendOneByteOrder(int8_t cmd);
        uint8_t update(byte order[], int8_t &cmd);
};


#endif