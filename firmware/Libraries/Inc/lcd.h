#ifndef INC_LCD_H_
#define INC_LCD_H_

#include "stm32f1xx_hal.h"

// --------- LCD Pin Configuration ---------
#define LCD_PORT         GPIOB
#define LCD_RS_PIN       GPIO_PIN_0
#define LCD_EN_PIN       GPIO_PIN_1
#define LCD_D4_PIN       GPIO_PIN_4
#define LCD_D5_PIN       GPIO_PIN_5
#define LCD_D6_PIN       GPIO_PIN_6
#define LCD_D7_PIN       GPIO_PIN_7

// --------- Function Prototypes -----------
void LCD_Init(void);
void LCD_Command(uint8_t cmd);
void LCD_Char(char data);
void LCD_String(char *str);
void LCD_SetCursor(uint8_t row, uint8_t col);
void LCD_Clear(void);

#endif /* INC_LCD_H_ */
