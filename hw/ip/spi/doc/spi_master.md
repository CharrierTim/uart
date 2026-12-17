# SPI Master

VHDL Source:
[spi_master.vhd](https://github.com/CharrierTim/uart/blob/main/hw/ip/spi/rtl/spi_master.vhd)

## Description

______________________________________________________________________

## Generics

<div class="generics-table" markdown="1">

| Generic Name     | Type      | Default Value | Description                                    |
| ---------------- | --------- | ------------- | ---------------------------------------------- |
| `G_CLK_FREQ_HZ`  | positive  | 0d50_000_000  | Clock frequency in Hz of `CLK`                 |
| `G_SPI_FREQ_HZ`  | positive  | 0d500_000     | SPI clock frequency in Hz                      |
| `G_NB_DATA_BITS` | positive  | 0d8           | Number of data bits within the SPI transaction |
| `G_CLK_POLARITY` | std_logic | 0b0           | Generated SPI clock polarity                   |
| `G_CLK_PHASE`    | std_logic | 0b0           | Generated SPI clock phase                      |

</div>

______________________________________________________________________

## Inputs and Outputs

<div class="ports-table" markdown="1">

| Port Name         | Type                       | Direction | Default Value    | Description                                                                     |
| ----------------- | -------------------------- | :-------: | ---------------- | ------------------------------------------------------------------------------- |
| `CLK`             | std_logic                  |    in     | -                | Input clock                                                                     |
| `ARST_P`          | std_logic                  |    in     | -                | Input asynchronous reset, active high                                           |
| `O_SCLK`          | std_logic                  |    out    | `G_CLK_POLARITY` | Output SPI serial clock                                                         |
| `O_MOSI`          | std_logic                  |    out    | 0b0              | Output Master Out Slave In                                                      |
| `I_MISO`          | std_logic                  |    in     | -                | Input Master In Slave Out                                                       |
| `O_CS_N`          | std_logic                  |    out    | 0b1              | Output chip select, active low                                                  |
| `I_TX_DATA`       | vector[G_NB_DATA_BITS-1:0] |    in     | -                | Data to be sent                                                                 |
| `I_TX_DATA_VALID` | std_logic                  |    in     | -                | One-cycle pulse indicating that `I_TX_DATA` is valid and starting a transaction |
| `O_RX_DATA`       | vector[G_NB_DATA_BITS-1:0] |    out    | 0x00             | Data received from the slave                                                    |

</div>

______________________________________________________________________

## Architecture

<div data-drawio="gseI7vsbhLUP3XpTemW0" aria-label="SPI Master Architecture"></div>

### Configurations

The SPI master supports all four standard SPI modes, determined by the Clock Polarity (CPOL) and
Clock Phase (CPHA) settings:

#### Mode 0: CPOL=0, CPHA=0

<div data-drawio="aslzYhZLhhsEwL0yhZGO" aria-label="SPI timing diagram for CPOL=0, CPHA=0"></div>

In this mode:

* Clock idles low
* Data shifts on the falling edge of SCLK; the first bit is driven before the first rising edge
* Input data is sampled on the rising edge of SCLK

______________________________________________________________________

#### Mode 1: CPOL=0, CPHA=1

<div data-drawio="9ATvc_DJVvqFrUd-iWFJ" aria-label="SPI timing diagram for CPOL=0, CPHA=1"></div>

In this mode:

* Clock idles low
* Data shifts on the rising edge of SCLK
* Input data is sampled on the falling edge of SCLK

______________________________________________________________________

#### Mode 2: CPOL=1, CPHA=0

<div data-drawio="PQDPvQ8wG4isDDiot6Sx" aria-label="SPI timing diagram for CPOL=1, CPHA=0"></div>

In this mode:

* Clock idles high
* Data shifts on the rising edge of SCLK; the first bit is driven before the first falling edge
* Input data is sampled on the falling edge of SCLK

______________________________________________________________________

#### Mode 3: CPOL=1, CPHA=1

<div data-drawio="mI0wAH46Fs5BVAaaYX4c" aria-label="SPI timing diagram for CPOL=1, CPHA=1"></div>

In this mode:

* Clock idles high
* Data shifts on the falling edge of SCLK
* Input data is sampled on the rising edge of SCLK

______________________________________________________________________

!!! note

    The master shifts data onto MOSI and samples data from MISO.

______________________________________________________________________

### FSM

The SPI FSM handling is defined as:

<div data-drawio="yTfB6ffAKmMSHQiCB4Bl" aria-label="SPI Master FSM"></div>

Where the following transitions are defined:

| Transition | Condition(s)                                                                          |
| ---------- | ------------------------------------------------------------------------------------- |
| T0         | `I_TX_DATA_VALID = 1`                                                                 |
| T1         | `spi_enable_sampling = 1` (trailing edge)                                             |
| T2         | `spi_enable_shifting = 1` (leading edge)                                              |
| T3         | `bit_counter >= G_NB_DATA_BITS - 1` **AND** `spi_enable_shifting = 1` (all bits sent) |
| T4         | `spi_enable_sampling = 1` (trailing edge)                                             |
| T5         | Automatic                                                                             |
