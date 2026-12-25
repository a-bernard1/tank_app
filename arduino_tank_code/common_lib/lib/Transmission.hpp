#ifndef DEF_TRANSMISSION
#define DEF_TRANSMISSION
#define HEADER_MESSAGE 0xAA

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
        bool readOrder(byte order[]);
        bool decodeOrder(byte order[]); 
};


#endif