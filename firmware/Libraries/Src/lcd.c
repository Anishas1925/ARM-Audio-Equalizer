#include "lcd.h"
#include "stm32f1xx_hal.h"
#include "string.h"

// Internal helper function
static void LCD_Send4Bits(uint8_t data);
static void LCD_EnablePulse(void);

void LCD_Init(void)
{
    HAL_Delay(2);

    // Init in 4-bit Mode Sequence
    LCD_Command(0x02);  // 4-bit mode
    LCD_Command(0x28);  // 2 lines, 5x8 dots
    LCD_Command(0x0C);  // Display ON, Cursor OFF
    LCD_Command(0x06);  // Auto increment cursor
    LCD_Command(0x01);  // Clear display
    HAL_Delay(10);
}

void LCD_Command(uint8_t cmd)
{
    HAL_GPIO_WritePin(LCD_PORT, LCD_RS_PIN, GPIO_PIN_RESET); // RS = 0

    LCD_Send4Bits(cmd >> 4);  // Send High nibble
    LCD_Send4Bits(cmd & 0x0F); // Send Low nibble

    HAL_Delay(1);
}

void LCD_Char(char data)
{
    HAL_GPIO_WritePin(LCD_PORT, LCD_RS_PIN, GPIO_PIN_SET); // RS = 1

    LCD_Send4Bits(data >> 4);
    LCD_Send4Bits(data & 0x0F);

    HAL_Delay(1);
}

void LCD_String(char *str)
{
    while (*str)
        LCD_Char(*str++);
}

void LCD_SetCursor(uint8_t row, uint8_t col)
{
    uint8_t address;

    if (row == 0) address = 0x80 + col;     // 1st row
    else          address = 0xC0 + col;     // 2nd row

    LCD_Command(address);
}

void LCD_Clear(void)
{
    LCD_Command(0x01);
    HAL_Delay(1);
}

// ---------- Internal Functions ----------

static void LCD_Send4Bits(uint8_t data)
{
    HAL_GPIO_WritePin(LCD_PORT, LCD_D4_PIN, (data & 0x01) ? GPIO_PIN_SET : GPIO_PIN_RESET);
    HAL_GPIO_WritePin(LCD_PORT, LCD_D5_PIN, (data & 0x02) ? GPIO_PIN_SET : GPIO_PIN_RESET);
    HAL_GPIO_WritePin(LCD_PORT, LCD_D6_PIN, (data & 0x04) ? GPIO_PIN_SET : GPIO_PIN_RESET);
    HAL_GPIO_WritePin(LCD_PORT, LCD_D7_PIN, (data & 0x08) ? GPIO_PIN_SET : GPIO_PIN_RESET);

    LCD_EnablePulse();
}

static void LCD_EnablePulse(void)
{
    HAL_GPIO_WritePin(LCD_PORT, LCD_EN_PIN, GPIO_PIN_SET);
    for(volatile int i=0; i<500; i++);
    HAL_GPIO_WritePin(LCD_PORT, LCD_EN_PIN, GPIO_PIN_RESET);
    for(volatile int i=0; i<500; i++);
}
