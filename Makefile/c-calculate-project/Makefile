# Toolchain
CC        := gcc
TARGET    := app
SRC_DIR   := src
BUILD_DIR := build
MODE      ?= debug

SRCS      := $(shell find $(SRC_DIR) -name '*.c')
OBJS      := $(patsubst $(SRC_DIR)/%.c, $(BUILD_DIR)/%.o, $(SRCS))
DEPS      := $(OBJS:.o=.d)

# Cờ tiền xử lý & tự sinh file phụ thuộc (.d)
CPPFLAGS  := -I$(SRC_DIR) -I$(SRC_DIR)/calculate -MMD -MP

ifeq ($(MODE), release)
	CFLAGS := -O2 -Wall -Wextra
else
	CFLAGS := -O0 -g -Wall -Wextra
endif

.PHONY: all run clean

all: $(TARGET)
	@echo "Building $(TARGET) in $(MODE) mode..."

$(TARGET): $(OBJS)
	$(CC) $(CFLAGS) -o $@ $^

$(BUILD_DIR)/%.o: $(SRC_DIR)/%.c
	@mkdir -p $(dir $@)
	$(CC) $(CPPFLAGS) $(CFLAGS) -c $< -o $@

run: $(TARGET)
	./$(TARGET)

clean:
	-rm -rf $(BUILD_DIR) $(TARGET)

-include $(DEPS)