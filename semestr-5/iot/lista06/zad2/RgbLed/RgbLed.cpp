#include "RgbLed.h"

void RgbLed::init(byte redPin, byte greenPin, byte bluePin)
{
  redPin_ = redPin;
  greenPin_ = greenPin;
  bluePin_ = bluePin;
  pinMode(redPin_, OUTPUT);
  pinMode(greenPin_, OUTPUT);
  pinMode(bluePin_, OUTPUT);
  setColor(BLACK);
}

void RgbLed::setColor(byte red, byte green, byte blue)
{
  analogWrite(redPin_, red);
  analogWrite(greenPin_, green);
  analogWrite(bluePin_, blue);
}

void RgbLed::setColor(RgbColor color)
{
  switch (color)
  {
  case RED:
    setColor(255, 0, 0);
    break;
  case GREEN:
    setColor(0, 255, 0);
    break;
  case BLUE:
    setColor(0, 0, 255);
    break;
  case YELLOW:
    setColor(255, 255, 0);
    break;
  case CYAN:
    setColor(0, 255, 255);
    break;
  case MAGENTA:
    setColor(255, 0, 255);
    break;
  case WHITE:
    setColor(255, 255, 255);
    break;
  default:
    setColor(0, 0, 0);
    break;
  }
}
