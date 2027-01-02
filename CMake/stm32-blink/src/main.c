#include "main.h"
#include "led.h"


int main(void)
{
	led_init_all();
	while(1)
	{
		led_on(LED_GREEN);
		delay(DELAY_COUNT_500MS);
		led_off(LED_GREEN);
		delay(DELAY_COUNT_500MS);
	}
	// return 0;
}

