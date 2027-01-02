
# ==================================================
# 1. PROJECT INITIALIZATION
# ==================================================

cmake_minimum_required(VERSION 3.16)

project(MyProject
    VERSION 1.0
    LANGUAGES C
)

# ==================================================
# 2. LANGUAGE & COMPILER CONFIGURATION
# ==================================================

# Thiết lập chuẩn ngôn ngữ C
set(CMAKE_C_STANDARD 11)
set(CMAKE_C_STANDARD_REQUIRED ON)
set(CMAKE_C_EXTENSIONS OFF)

# ==================================================
# 3. TARGET MANAGEMENT
# ==================================================

# Tạo executable từ các file source
add_executable(MyProject
    src/main.c
    src/calculate/calculate.c
)

# ==================================================
# 4. TARGET CONFIGURATION
# ==================================================

# Khai báo thư mục chứa header
target_include_directories(MyProject
    PRIVATE
        ${PROJECT_SOURCE_DIR}/src/calculate
)

# Khai báo macro
target_compile_definitions(MyProject
    PRIVATE
        PROJECT_VERSION="${PROJECT_VERSION}"
)

# Cấu hình compiler options
target_compile_options(MyProject
    PRIVATE
        -Wall
        -Wextra
        -Wpedantic
)

# ==================================================
# 5. DEPENDENCY MANAGEMENT
# ==================================================

# Project hiện tại chưa sử dụng thư viện bên ngoài.
# Nếu cần liên kết thư viện, sử dụng:
#
# target_link_libraries(MyProject
#     PRIVATE
#         LibraryName
# )
