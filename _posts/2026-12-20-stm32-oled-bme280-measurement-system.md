---
title: "STM32: Measurement circuit with OLED and BME280 – setup"
description: "Measurement circuit with an STM32 microcontroller, OLED display and BME280 sensor."
date: 2026-12-20 23:00:00 +0100
categories: [Embedded systems, STM32]
tags: [stm32, i2c, bme280, oled]
---

This post shows how to build and set up a measurement circuit based on the NUCLEO-G431KB board. The circuit measures temperature, relative humidity and atmospheric pressure using the BME280 sensor and displays the results on the OLED display. Both modules are connected to the same I2C bus.

The circuit is built on a breadboard and powered by a battery. CubeMX and CubeIDE are used to configure and program the STM32, as in the [previous post on GPIO](/posts/stm32-led-button-gpio-blocking-mode/).

![Working measurement circuit](/assets/posts/stm32-oled-bme280-measurement-system/photos/framed/breadboard-01-prototype-closeup.webp)
*Working circuit with an STM32 microcontroller, OLED display and BME280 sensor.*

---

## Circuit design

The circuit consists of two parts:

- power supply: a Li-Po (lithium-polymer) battery, a TP4056 charging module and a Pololu S7V8F5 buck-boost DC/DC converter with a 5 V output,
- measurement and display: a NUCLEO-G431KB board, a BME280 sensor and an OLED display.

The converter supplies 5 V to the Nucleo board. The sensor and display are powered by 3.3 V from the Nucleo board. The microcontroller clock runs at 16 MHz (to reduce power consumption), and the I2C1 bus runs at 100 kHz (Standard Mode).

The converter output is connected to the 5V pin (not VIN). The 5V pin allows the Nucleo board to be powered directly by the regulated 5 V supplied by the converter. The VIN input requires a higher voltage because it is connected to the 5 V voltage regulator on the Nucleo board.

![Block diagram of the circuit](/assets/posts/stm32-oled-bme280-measurement-system/figs-tex/stm32-block-diagram.svg)
*Block diagram of the circuit.*

The breadboard also contains buttons and LEDs. Their software control is not covered at this stage.

---

## Bill of materials (BOM)

The BOM (Bill of Materials) lists the components prepared for building the prototype.

| No. | Component | Model / specification | Quantity |
| --: | --- | --- | --: |
| 1 | Microcontroller board | ST NUCLEO-G431KB | 1 |
| 2 | Temperature, humidity and pressure sensor | BME280, I2C/SPI, 3.3 V | 1 |
| 3 | OLED display | 1.3″, 128 × 64 px, I2C, 4-pin, probably SH1106 | 1 |
| 4 | Battery charging module with protection | TP4056 | 1 |
| 5 | Buck-boost DC/DC converter | Pololu S7V8F5, 5 V | 1 |
| 6 | Li-Po battery | Akyga LP475085, 3.7 V, 2500 mAh | 1 |
| 7 | Transparent breadboard | 800 pins | 1 |
| 8 | Momentary push buttons | Tact switch | 4 |
| 9 | Low ESR capacitors | 470 µF / 25 V | |
| 10 | I2C pull-up resistors | 10 kΩ | 2 |
| 11 | Screw terminal block | 2-pin | 1 |
| 12 | Jumper wires | Jumper wires | As needed |

The low ESR capacitors are not yet connected in the circuit shown in the photos.

The pin header of the BME280 module had to be soldered before placing the module on the breadboard.

<div style="display: flex; gap: 1%; align-items: flex-start;">
  <div style="width: 32.66%;">
    <img src="/assets/posts/stm32-oled-bme280-measurement-system/photos/framed/breadboard-03-bme280-preparation.webp" alt="Preparing the BME280 module for soldering" style="width: 100%; height: auto;">
  </div>
  <div style="width: 32.66%;">
    <img src="/assets/posts/stm32-oled-bme280-measurement-system/photos/framed/breadboard-04-bme280-before-soldering.webp" alt="BME280 pin header before soldering" style="width: 100%; height: auto;">
  </div>
  <div style="width: 32.66%;">
    <img src="/assets/posts/stm32-oled-bme280-measurement-system/photos/framed/breadboard-05-bme280-after-soldering.webp" alt="BME280 pin header after soldering" style="width: 100%; height: auto;">
  </div>
</div>
*Preparing the BME280 module, before and after soldering the pins.*

---

## Circuit diagram

The circuit diagram includes the power supply, Nucleo board, OLED and BME280.

![Circuit diagram](/assets/posts/stm32-oled-bme280-measurement-system/figs-tex/stm32-circuit-diagram.svg)
*Circuit diagram.*

### 1. Power supply

The Li-Po battery is connected to the B+ and B− terminals of the TP4056 charging module. The module includes a battery charging circuit and protection against overcharging, overdischarging, overcurrent and short circuits. The OUT+ and OUT− terminals are connected to the VIN and GND pins of the Pololu S7V8F5 converter.

Before connecting the Nucleo board, it is worth checking whether the converter output voltage is 5 V. This voltage is connected to the upper power rail of the breadboard and then to the 5V pin of the Nucleo board (connector CN3, pin 4). This is not the VIN pin, which is used for a higher supply voltage (reduced and regulated to 5 V on the board).

The 3V3 pin of the Nucleo board (connector CN3, pin 14) is connected to the lower power rail of the breadboard. The ground (GND) rails are connected together. The B− terminal of the TP4056 module must not be connected directly to OUT−, as this bypasses the battery protection circuit.

Switch S1 between the TP4056 module and the converter allows the circuit to be switched off while charging the battery.

The following operating modes are possible:

- battery power supply – S1 closed,
- battery charging via the USB-C port of the TP4056 module – S1 open,
- power supply and programming via the USB port of the Nucleo board – converter output disconnected from the 5V rail.

Powering the circuit and charging the battery at the same time is not recommended because the TP4056 module has no circuit to separate the charging current from the load current (power path).

The TP4056 module heats up during charging. A heat sink can be used to reduce its temperature. The charging current can also be reduced by replacing the RPROG resistor with a resistor of higher resistance (e.g. 2.4 kΩ instead of 1.2 kΩ, which reduces the charging current from 1000 mA to 500 mA).

### 2. I2C bus

A single I2C1 bus is used with two devices (OLED and BME280). The addresses are given in 7-bit format.

| Signal | NUCLEO-G431KB | OLED | BME280 |
| --- | --- | --- | --- |
| SCL | PA15 (CN4, pin 8) | SCL | SCL |
| SDA | PB7 (CN4, pin 7) | SDA | SDA |
| +3V3 | CN3, pin 14 | VCC | VCC |
| GND | CN3, pin 2 | GND | GND |
| I2C address | – | `0x3C` | `0x76` |

The SDA (data) and SCL (clock) lines are pulled up to +3V3 using two 10 kΩ pull-up resistors, one for each line. These resistors are needed because the I2C lines operate in open-drain mode.

The BME280 has two additional pins used to select the I2C interface and the address `0x76`: CSB should be connected to +3V3 and SDO to GND. In the prototype, the sensor worked with four connections (VCC, GND, SCL, SDA). The circuit diagram also shows the CSB and SDO connections according to the sensor documentation.

![Circuit on the breadboard](/assets/posts/stm32-oled-bme280-measurement-system/photos/framed/breadboard-02-prototype-overview.webp)

---

## Project configuration in CubeMX

[STM32CubeMX](https://www.st.com/en/development-tools/stm32cubemx.html) is used for configuration, and [STM32CubeIDE](https://www.st.com/en/development-tools/stm32cubeide.html) for building and programming.

### 1. Creating a project

In CubeMX, select `New Project` → `Board Selector` and then the NUCLEO-G431KB board (STM32G431KBT6).

![Board selection in CubeMX](/assets/posts/stm32-oled-bme280-measurement-system/screenshots/stm32-01-cubemx-board-selector.webp)

In the `Board Project Options` window, leave the LD2 LED and Virtual Com Port enabled. The `Generate demonstration code` option is disabled.

![Nucleo board project options](/assets/posts/stm32-oled-bme280-measurement-system/screenshots/stm32-02-cubemx-board-project-options.webp)

### 2. I2C1 configuration

In the `Pinout & Configuration` tab, enable `Connectivity` → `I2C1` → `I2C`.

In `Parameter Settings`, keep the default settings: Standard Mode (100 kHz), 7-bit addressing, analog filter enabled and digital filter set to 0.

![I2C1 configuration in CubeMX](/assets/posts/stm32-oled-bme280-measurement-system/screenshots/stm32-03-cubemx-i2c-configuration.webp)

In `GPIO Settings`, configure the pins as follows:

- PA15 → I2C1_SCL,
- PB7 → I2C1_SDA,
- GPIO mode → Alternate Function Open Drain,
- GPIO Pull-up/Pull-down → No pull-up and no pull-down,
- Maximum output speed → Low.

External pull-up resistors are used on the breadboard.

![I2C1 GPIO configuration](/assets/posts/stm32-oled-bme280-measurement-system/screenshots/stm32-04-cubemx-i2c-gpio-settings.webp)

### 3. Clock configuration

In the `Clock Configuration` tab, select HSI (High-Speed Internal), 16 MHz, instead of PLLCLK (170 MHz) as the system clock source (System Clock Mux).

![Microcontroller clock configuration](/assets/posts/stm32-oled-bme280-measurement-system/screenshots/stm32-05-cubemx-clock-configuration.webp)

The clock frequency is reduced to lower current consumption.

After changing the clock frequency, CubeMX automatically updates the I2C1 `Timing` parameter. The SCL frequency remains at 100 kHz.

### 4. Code generation

In the `Project Manager` tab, set the following options:

- Project Name → OLED_BME280,
- Toolchain / IDE → STM32CubeIDE,
- Application Structure → Advanced,
- Generate Under Root.

![Project settings in CubeMX](/assets/posts/stm32-oled-bme280-measurement-system/screenshots/stm32-06-cubemx-project-settings.webp)

In `Code Generator`, leave the *Keep User Code when re-generating* option enabled. Then select `Generate Code`. The configuration is saved in the `OLED_BME280.ioc` file. After generating the code, select `Open Project` to open the project in STM32CubeIDE.

---

## STM32CubeIDE configuration

Open the generated OLED_BME280 project in CubeIDE. The application source files are located in `Core/Src` and the header files in `Core/Inc`.

![OLED_BME280 project in CubeIDE](/assets/posts/stm32-oled-bme280-measurement-system/screenshots/stm32-07-cubeide-project-open.webp)

The `snprintf` function is used to display measurement values with decimal places. Floating-point support for the printf family of functions must be enabled in the project settings:

`Properties` → `C/C++ Build` → `Settings` → `Tool Settings` → `MCU/MPU Settings` → `Use float with printf from newlib-nano (-u _printf_float)`.

![Enabling floating-point support in printf](/assets/posts/stm32-oled-bme280-measurement-system/screenshots/stm32-08-cubeide-printf-float.webp)

Use *Build Project* (Ctrl+B) to build the project. Building the project does not upload the program to the microcontroller. To upload and run the program, use *Run* (the green triangle on the toolbar). This uses the built-in ST-LINK (STM32 programmer and debugger).

Place your own code in the `main.c` file between the appropriate `USER CODE BEGIN` and `USER CODE END` markers (code between these markers is kept when CubeMX regenerates the code).

---

## OLED library integration and display setup

The [stm32-ssd1306](https://github.com/afiskon/stm32-ssd1306) library is used. It also supports some controllers compatible with SSD1306.

Copy the following files from the `ssd1306` directory of the library:

- to `Core/Inc`: `ssd1306.h`, `ssd1306_fonts.h`, `ssd1306_conf_template.h` (rename it to `ssd1306_conf.h`),
- to `Core/Src`: `ssd1306.c`, `ssd1306_fonts.c`.

In the `ssd1306_conf.h` file, set the microcontroller family, interface, address and display orientation. The main settings are shown below.

``` c
#define STM32G4
#define SSD1306_USE_I2C
#define SSD1306_I2C_PORT        hi2c1
#define SSD1306_I2C_ADDR        (0x3C << 1)
#define SSD1306_MIRROR_VERT
#define SSD1306_MIRROR_HORIZ
#define SSD1306_INCLUDE_FONT_7x10
#define SSD1306_X_OFFSET 2
```

The default display resolution in the library is 128 × 64 px. The MIRROR definitions flip the image along both axes (180° rotation), and X_OFFSET shifts the image by two columns. The I2C address is shifted one bit to the left according to the address format used by STM32 HAL.

Add the following to the `USER CODE BEGIN Includes` section of the `main.c` file:

``` c
#include "ssd1306.h"
#include "ssd1306_fonts.h"
```

First, test the display alone. In the `USER CODE BEGIN 2` section (after I2C1 initialization), add the code to display a test message:

``` c
ssd1306_Init();
ssd1306_Fill(Black);
ssd1306_SetCursor(0, 0);
ssd1306_WriteString("BME Hello STM32", Font_7x10, White);
ssd1306_UpdateScreen();
```

The `ssd1306_UpdateScreen` function sends the contents of the display buffer to the display. Build and upload the program, then check the displayed text.

---

## BME280 library integration and sensor setup

The [BME280 SensorAPI library from Bosch](https://github.com/boschsensortec/BME280_SensorAPI) is used to communicate with the sensor.

Copy the `bme280.h` and `bme280_defs.h` files to `Core/Inc` and the `bme280.c` file to `Core/Src`.

![Project structure after adding the OLED and BME280 libraries](/assets/posts/stm32-oled-bme280-measurement-system/screenshots/stm32-09-cubeide-project-structure.webp)

### 1. Variables and communication functions

Add the following to the `USER CODE BEGIN Includes` section:

``` c
#include "bme280.h"
```

Define the variables in the `USER CODE BEGIN PV` section:

``` c
struct bme280_dev bme;
struct bme280_data bme_data;
uint8_t bme_address = BME280_I2C_ADDR_PRIM;

struct bme280_settings bme_settings;
char text[32];
```

The `BME280_I2C_ADDR_PRIM` constant corresponds to the address `0x76`.

The Bosch library requires read, write and delay functions for the hardware platform used. Add the following to the `USER CODE BEGIN 0` section:

``` c
static int8_t bme_i2c_read(uint8_t reg_addr, uint8_t *reg_data, uint32_t len, void *intf_ptr)
{
    uint8_t addr = *(uint8_t *)intf_ptr;

    return HAL_I2C_Mem_Read(&hi2c1, addr << 1, reg_addr, I2C_MEMADD_SIZE_8BIT, reg_data, len, 100) == HAL_OK ? 0 : -1;
}

static int8_t bme_i2c_write(uint8_t reg_addr, const uint8_t *reg_data, uint32_t len, void *intf_ptr)
{
    uint8_t addr = *(uint8_t *)intf_ptr;

    return HAL_I2C_Mem_Write(&hi2c1, addr << 1, reg_addr, I2C_MEMADD_SIZE_8BIT, (uint8_t *)reg_data, len, 100) == HAL_OK ? 0 : -1;
}

static void bme_delay_us(uint32_t period, void *intf_ptr)
{
    (void)intf_ptr;
    HAL_Delay((period + 999) / 1000);
}
```

The `HAL_I2C_Mem_Read` and `HAL_I2C_Mem_Write` functions read from and write to the sensor registers. The `bme_delay_us` function converts the required delay from microseconds to milliseconds, rounding up.

### 2. Sensor initialization

In the `USER CODE BEGIN 2` section, after OLED initialization, add the library interface configuration, BME280 initialization and code to display the test result:

``` c
bme.intf = BME280_I2C_INTF;
bme.intf_ptr = &bme_address;
bme.read = bme_i2c_read;
bme.write = bme_i2c_write;
bme.delay_us = bme_delay_us;

int8_t result = bme280_init(&bme);

ssd1306_Fill(Black);
ssd1306_SetCursor(0, 0);

if (result == BME280_OK)
{
    ssd1306_WriteString("BME280 OK", Font_7x10, White);
}
else
{
    ssd1306_WriteString("BME280 ERROR", Font_7x10, White);
}

ssd1306_UpdateScreen();
```

The `BME280 OK` message means that the sensor was initialized successfully. If an error occurs, the `BME280 ERROR` message is displayed.

### 3. Measurement configuration

Add the following code to the same section (after the initialization test):

``` c
bme_settings.osr_t = BME280_OVERSAMPLING_1X;
bme_settings.osr_p = BME280_OVERSAMPLING_1X;
bme_settings.osr_h = BME280_OVERSAMPLING_1X;
bme_settings.filter = BME280_FILTER_COEFF_OFF;
bme_settings.standby_time = BME280_STANDBY_TIME_1000_MS;

if (result == BME280_OK)
{
    result = bme280_set_sensor_settings(BME280_SEL_ALL_SETTINGS, &bme_settings, &bme);

    if (result == BME280_OK)
    {
        result = bme280_set_sensor_mode(BME280_POWERMODE_NORMAL, &bme);
    }
}
```

Temperature, pressure and humidity are measured with 1× oversampling. The IIR filter is disabled. The sensor operates in normal mode, with a standby time of 1000 ms between measurement cycles.

---

## Measurement application

The sensor readings and display updates are handled in the main `while (1)` loop, in the `USER CODE BEGIN 3` section. Blocking mode is used at this stage. The application code is shown below.

``` c
if (result == BME280_OK && bme280_get_sensor_data(BME280_ALL, &bme_data, &bme) == BME280_OK)
{
    ssd1306_Fill(Black);

    ssd1306_SetCursor(4, 4);
    snprintf(text, sizeof(text), "T: %.1f ", bme_data.temperature);
    ssd1306_WriteString(text, Font_7x10, White);

    uint8_t x = 4 + strlen(text) * 7;

    ssd1306_DrawCircle(x + 3, 6, 2, White);
    ssd1306_SetCursor(x + 7, 4);
    ssd1306_WriteString("C", Font_7x10, White);

    ssd1306_SetCursor(4, 24);
    snprintf(text, sizeof(text), "H: %.1f %%", bme_data.humidity);
    ssd1306_WriteString(text, Font_7x10, White);

    ssd1306_SetCursor(4, 44);
    snprintf(text, sizeof(text), "P: %.1f hPa", bme_data.pressure / 100.0);
    ssd1306_WriteString(text, Font_7x10, White);

    ssd1306_UpdateScreen();
}

HAL_Delay(1000);
```

The `snprintf` function is used to format the text, and `strlen` to calculate its length. These functions require the `<stdio.h>` and `<string.h>` header files in the `USER CODE BEGIN Includes` section.

Temperature is given in °C, relative humidity in % and pressure in hPa (the value returned by the library in Pa is divided by 100). All values are displayed with one decimal place.

The degree symbol is drawn as a circle using `ssd1306_DrawCircle`. Its position depends on the length of the temperature text. The font used is 7 px wide.

The display is updated after a successful sensor reading. The loop contains a `HAL_Delay(1000)` delay (blocking mode), so readings are taken approximately once per second.

---

## Prototype testing

The following tests were performed:

- checking the 5 V converter output before connecting the Nucleo board,
- building the project and uploading the program to the STM32,
- displaying the `Hello STM32` test message,
- initializing the BME280 sensor and displaying the `BME280 OK` message,
- reading the three measured values and updating the OLED display periodically.

Example readings shown in the photo at the beginning of the post: temperature 23.3 °C, relative humidity 44.7% and atmospheric pressure 989.0 hPa. The test confirms that the sensor readings and display updates work. It does not verify measurement accuracy.

---

## Summary

The measurement circuit is now working.

The next stages may include organizing the code, using buttons to change the information shown on the OLED display, moving from blocking mode to event handling using interrupts and hardware timers, reducing power consumption, measuring current consumption and measuring battery life.

## Documentation

- [STMicroelectronics – NUCLEO-G431KB, UM2397 user manual](https://www.st.com/resource/en/user_manual/dm00493601-stm32g4-nucleo-32-board-mb1430-stmicroelectronics.pdf)
- [Bosch Sensortec – BME280 datasheet](https://www.bosch-sensortec.com/media/boschsensortec/downloads/datasheets/bst-bme280-ds002.pdf)
- [Pololu – S7V8F5](https://www.pololu.com/product/2123)
- [Top Power – TP4056](https://www.toppwr.com/eproduct/view.php?id=478)
