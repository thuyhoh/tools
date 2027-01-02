cmake_minimum_required(VERSION 3.22)

project(stm32-blink VERSION 1.0.0 LANGUAGES C ASM)

set(CMAKE_C_STANDARD 11)
set(CMAKE_C_STANDARD_REQUIRED ON)
set(CMAKE_C_EXTENSIONS OFF)

# Tạo target executable (.elf)
add_executable(${PROJECT_NAME}.elf
    src/main.c
    src/led.c
    startup/stm32_startup.c
)

# Header paths
target_include_directories(${PROJECT_NAME}.elf PRIVATE
    ${CMAKE_CURRENT_SOURCE_DIR}/inc
)

# Cờ biên dịch & tối ưu theo build type
target_compile_options(${PROJECT_NAME}.elf PRIVATE
    -Wall
    -Wextra
    -ffunction-sections
    -fdata-sections
    $<$<CONFIG:Debug>:-O0 -g3>
    $<$<CONFIG:Release>:-O2 -g0>
)

# Linker script & cờ link
set(LINKER_SCRIPT ${CMAKE_CURRENT_SOURCE_DIR}/stm32_ls.ld)

target_link_options(${PROJECT_NAME}.elf PRIVATE
    -T${LINKER_SCRIPT}
    -Wl,-Map=${CMAKE_CURRENT_BINARY_DIR}/${PROJECT_NAME}.map
    -Wl,--gc-sections
    --specs=nano.specs
    --specs=nosys.specs
)

# Đảm bảo rebuild .elf nếu sửa linker script
set_target_properties(${PROJECT_NAME}.elf PROPERTIES
    LINK_DEPENDS ${LINKER_SCRIPT}
)

# Post-build: xuất .hex, .bin, disassembly (tùy chọn) và in size
add_custom_command(TARGET ${PROJECT_NAME}.elf POST_BUILD
    COMMAND ${CMAKE_OBJCOPY} -O ihex $<TARGET_FILE:${PROJECT_NAME}.elf> ${CMAKE_CURRENT_BINARY_DIR}/${PROJECT_NAME}.hex
    COMMAND ${CMAKE_OBJCOPY} -O binary $<TARGET_FILE:${PROJECT_NAME}.elf> ${CMAKE_CURRENT_BINARY_DIR}/${PROJECT_NAME}.bin
    COMMAND ${CMAKE_SIZE} --format=berkeley $<TARGET_FILE:${PROJECT_NAME}.elf>
    COMMENT "Generating .hex, .bin and printing memory usage"
)