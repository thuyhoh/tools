TARGET    := blink
BUILD_DIR := build

# Toolchain 
CC        := arm-none-eabi-gcc
OBJCOPY   := arm-none-eabi-objcopy
SIZE      := arm-none-eabi-size

# Cấu hình lõi (ví dụ Cortex-M3 / STM32F1)
CPU       := -mcpu=cortex-m3
MCU       := $(CPU) -mthumb

# Nguồn ứng dụng + startup C
SRCS := \
	src/main.c \
	src/led.c \
	startup/stm32_startup.c

LDSCRIPT  := stm32_ls.ld

OBJS := $(addprefix $(BUILD_DIR)/, $(SRCS:.c=.o))
DEPS := $(OBJS:.o=.d)

# Include & tự sinh phụ thuộc header (.d)
CPPFLAGS := -Iinc -MMD -MP
CFLAGS   := $(MCU) -O2 -Wall -Wextra -ffunction-sections -fdata-sections

LDFLAGS  := $(MCU) -T$(LDSCRIPT) --specs=nosys.specs -Wl,-Map=$(BUILD_DIR)/$(TARGET).map -Wl,--gc-sections

.PHONY: all clean size

all: $(BUILD_DIR)/$(TARGET).elf $(BUILD_DIR)/$(TARGET).hex $(BUILD_DIR)/$(TARGET).bin size

$(BUILD_DIR)/%.o: %.c
	@mkdir -p $(dir $@)
	$(CC) $(CPPFLAGS) $(CFLAGS) -c $< -o $@

$(BUILD_DIR)/$(TARGET).elf: $(OBJS)
	$(CC) $(OBJS) $(LDFLAGS) -o $@

$(BUILD_DIR)/%.hex: $(BUILD_DIR)/$(TARGET).elf
	$(OBJCOPY) -O ihex $< $@

$(BUILD_DIR)/%.bin: $(BUILD_DIR)/$(TARGET).elf
	$(OBJCOPY) -O binary -S $< $@

size: $(BUILD_DIR)/$(TARGET).elf
	$(SIZE) $<

clean:
	-rm -rf $(BUILD_DIR)

-include $(DEPS)
