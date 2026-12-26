#ifndef SOC_H
#define SOC_H
typedef unsigned int u32;
_Static_assert(sizeof(u32)==4, "32-bit words required");
#define REG(a) (*(volatile u32 *)(a))
#define UART_DATA   REG(0x100u)
#define UART_STATUS REG(0x104u)
#define GPIO_PIN    REG(0x200u)
#define GPIO_OUT    REG(0x204u)
#define GPIO_DIR    REG(0x208u)
#define GPIO_TOGGLE REG(0x214u)
#define TIMER_CTRL  REG(0x300u)
#define TIMER_DIV   REG(0x304u)
#define TIMER_CMP   REG(0x308u)
#define TIMER_FLAG  REG(0x310u)
#define RESULT      REG(0x40u)
#define PIN_SAMPLE  REG(0x44u)
#define ELAPSED     REG(0x48u)
#endif
