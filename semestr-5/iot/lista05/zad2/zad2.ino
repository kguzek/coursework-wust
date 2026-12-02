#include <util/atomic.h>
#include <LiquidCrystal_I2C.h>

#define LED_RED 6
#define LED_GREEN 5
#define LED_BLUE 3

#define GREEN_BUTTON 4

#define ENCODER1 A2
#define ENCODER2 A3

#define ENCODER_DEBOUNCE_PERIOD 10UL
#define BUTTON_DEBOUNCE_PERIOD 10UL

#define LEVEL_STEP 15
#define MENU_ITEMS 7
#define LEVEL_ITEM 3
#define ALL_OFF_ITEM 6

LiquidCrystal_I2C lcd(0x27, 16, 2);

const int leds[] = {LED_RED, LED_GREEN, LED_BLUE};
const char *const ledNames[] = {"Red", "Green", "Blue"};
bool ledOn[] = {false, false, false};
int ledLevel[] = {255, 255, 255};

int selected = 0;
int topItem = 0;
bool editing = false;

volatile int encoderSteps = 0;

int debounced_button_state = HIGH;
int previous_reading = HIGH;
unsigned long last_change_time = 0UL;

ISR(PCINT1_vect)
{
  static int lastEn1 = HIGH;
  static unsigned long lastEdgeTimestamp = 0UL;

  int en1 = digitalRead(ENCODER1);
  unsigned long timestamp = millis();

  if (en1 == LOW && lastEn1 == HIGH && timestamp - lastEdgeTimestamp > ENCODER_DEBOUNCE_PERIOD)
  {
    if (digitalRead(ENCODER2) == HIGH)
      encoderSteps++;
    else
      encoderSteps--;
  }

  if (en1 != lastEn1)
  {
    lastEn1 = en1;
    lastEdgeTimestamp = timestamp;
  }
}

bool isButtonPressed()
{
  bool isPressed = false;
  int current_reading = digitalRead(GREEN_BUTTON);

  if (previous_reading != current_reading)
    last_change_time = millis();

  if (millis() - last_change_time > BUTTON_DEBOUNCE_PERIOD)
  {
    if (current_reading != debounced_button_state)
    {
      if (debounced_button_state == HIGH && current_reading == LOW)
        isPressed = true;

      debounced_button_state = current_reading;
    }
  }

  previous_reading = current_reading;

  return isPressed;
}

void applyLeds()
{
  for (int i = 0; i < 3; i++)
    analogWrite(leds[i], ledOn[i] ? ledLevel[i] : 0);
}

void printItem(int row, int item)
{
  char label[12];
  char value[8] = "";
  char buffer[17];

  if (item < LEVEL_ITEM)
  {
    sprintf(label, "%s", ledNames[item]);
    sprintf(value, "%s", ledOn[item] ? "ON" : "OFF");
  }
  else if (item < ALL_OFF_ITEM)
  {
    sprintf(label, "%s lvl", ledNames[item - LEVEL_ITEM]);
    sprintf(value, "%d", ledLevel[item - LEVEL_ITEM]);
  }
  else
  {
    sprintf(label, "All off");
  }

  char marker = ' ';
  if (item == selected)
    marker = editing ? '*' : '>';

  sprintf(buffer, "%c%-10s%5s", marker, label, value);
  lcd.setCursor(0, row);
  lcd.print(buffer);
}

void showMenu()
{
  if (selected < topItem)
    topItem = selected;
  if (selected > topItem + 1)
    topItem = selected - 1;

  printItem(0, topItem);
  printItem(1, topItem + 1);
}

void rotate(int steps)
{
  if (editing)
  {
    int i = selected - LEVEL_ITEM;
    ledLevel[i] = constrain(ledLevel[i] + steps * LEVEL_STEP, 0, 255);
    applyLeds();
  }
  else
  {
    selected = constrain(selected + steps, 0, MENU_ITEMS - 1);
  }
}

void select()
{
  if (selected < LEVEL_ITEM)
  {
    ledOn[selected] = !ledOn[selected];
  }
  else if (selected < ALL_OFF_ITEM)
  {
    editing = !editing;
    if (editing)
      ledOn[selected - LEVEL_ITEM] = true;
  }
  else
  {
    for (int i = 0; i < 3; i++)
      ledOn[i] = false;
  }

  applyLeds();
}

void setup()
{
  lcd.init();
  lcd.clear();
  lcd.backlight();

  for (int led : leds)
  {
    pinMode(led, OUTPUT);
    analogWrite(led, 0);
  }

  pinMode(GREEN_BUTTON, INPUT_PULLUP);
  pinMode(ENCODER1, INPUT_PULLUP);
  pinMode(ENCODER2, INPUT_PULLUP);

  showMenu();

  PCICR |= (1 << PCIE1);
  PCMSK1 |= (1 << PCINT10);
}

void loop()
{
  int steps;

  ATOMIC_BLOCK(ATOMIC_RESTORESTATE)
  {
    steps = encoderSteps;
    encoderSteps = 0;
  }

  if (steps != 0)
  {
    rotate(steps);
    showMenu();
  }

  if (isButtonPressed())
  {
    select();
    showMenu();
  }
}
