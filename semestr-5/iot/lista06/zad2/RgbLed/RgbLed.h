#ifndef RGBLED_H_
#define RGBLED_H_

#include "Arduino.h"

enum RgbColor
{
  RED,
  GREEN,
  BLUE,
  YELLOW,
  CYAN,
  MAGENTA,
  BLACK,
  WHITE
};

class RgbLed
{
public:
  void init(byte redPin, byte greenPin, byte bluePin);
  void setColor(byte red, byte green, byte blue);
  void setColor(RgbColor color);

private:
  byte redPin_;
  byte greenPin_;
  byte bluePin_;
};

#endif
