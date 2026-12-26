#include "soc.h"

// The simulation harness connects TX to RX. Check each returned byte.
static __attribute__((noinline)) u32 exchange(u32 byte)
{
    while (!(UART_STATUS & 1u)) {}
    UART_DATA = byte;
    while (!(UART_STATUS & 2u)) {}
    return UART_DATA ^ byte;
}

int main(void)
{
    GPIO_OUT = 0x55;
    GPIO_DIR = 0xff;
    GPIO_TOGGLE = 0xff;

    TIMER_DIV = 24;  // 25 clocks per tick at 25 MHz
    TIMER_CMP = 1000;
    TIMER_CTRL = 5;  // one-shot, IRQ enabled, poll pending flag
    PIN_SAMPLE = GPIO_PIN;

    u32 errors = exchange('R');
    errors |= exchange('V');
    errors |= exchange('3');
    errors |= exchange('2');
    errors |= exchange('I');
    while (!(UART_STATUS & 1u)) {}
    errors |= UART_STATUS & 12u;

    while (!(TIMER_FLAG & 1u)) {}
    ELAPSED = TIMER_FLAG;
    TIMER_FLAG = 1;
    RESULT = errors;
    return (int)errors;
}
