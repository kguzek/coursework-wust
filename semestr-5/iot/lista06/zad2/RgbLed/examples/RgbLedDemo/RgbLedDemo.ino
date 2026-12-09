#include <RgbLed.h>
#include <LiquidCrystal_I2C.h>

#define LED_RED 6
#define LED_GREEN 5
#define LED_BLUE 3

RgbLed led;

LiquidCrystal_I2C lcd(0x27, 16, 2);

const RgbColor colors[] = {RED, GREEN, BLUE, YELLOW, CYAN, MAGENTA, WHITE, BLACK};

void setup()
{
  lcd.init();
  lcd.clear();
  led.init(LED_RED, LED_GREEN, LED_BLUE);
}

void loop()
{
  for (RgbColor color : colors)
  {
    led.setColor(color);
    delay(1000);
  }

  led.setColor(255, 100, 0);
  delay(1000);
  led.setColor(30, 0, 60);
  delay(1000);
}

