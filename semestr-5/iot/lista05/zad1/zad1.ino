#include <LiquidCrystal_I2C.h>

#define LED_RED 6
#define LED_BLUE 3

#define ENCODER1 A2
#define ENCODER2 A3

LiquidCrystal_I2C lcd(0x27, 16, 2);

void setup()
{
  lcd.init();
  lcd.clear();

  pinMode(LED_RED, OUTPUT);
  pinMode(LED_BLUE, OUTPUT);
  pinMode(ENCODER1, INPUT_PULLUP);
  pinMode(ENCODER2, INPUT_PULLUP);

  Serial.begin(2000000);
  while (!Serial)
    ;
}

void loop()
{
  int en1 = digitalRead(ENCODER1);
  int en2 = digitalRead(ENCODER2);

  digitalWrite(LED_RED, en1);
  digitalWrite(LED_BLUE, en2);

  Serial.print("encoder1:");
  Serial.print(en1);
  Serial.print(" encoder2:");
  Serial.println(en2 + 2);
  delay(1);
}
