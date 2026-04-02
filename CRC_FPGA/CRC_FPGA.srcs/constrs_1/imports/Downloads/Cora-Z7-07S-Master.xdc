## XDC Constraints for crc16 module
## Target board: Cora Z7-07S Rev. B
##
## Pin mapping summary:
##   clk          <- PL System Clock      (H16)
##   rst_n        <- Pmod JA[0]           (Y18)
##   valid        <- Pmod JA[1]           (Y19)
##   data_in[0]   <- Pmod JA[2]           (Y16)
##   data_in[1]   <- Pmod JA[3]           (Y17)
##   data_in[2]   <- Pmod JA[4]           (U18)
##   data_in[3]   <- Pmod JA[5]           (U19)
##   data_in[4]   <- Pmod JA[6]           (W18)
##   data_in[5]   <- Pmod JA[7]           (W19)
##   data_in[6]   <- Pmod JB[0]           (W14)
##   data_in[7]   <- Pmod JB[1]           (Y14)
##   crc_out[0]   <- Pmod JB[2]           (T11)
##   crc_out[1]   <- Pmod JB[3]           (T10)
##   crc_out[2]   <- Pmod JB[4]           (V16)
##   crc_out[3]   <- Pmod JB[5]           (W16)
##   crc_out[4]   <- Pmod JB[6]           (V12)
##   crc_out[5]   <- Pmod JB[7]           (W13)
##   crc_out[6]   <- ChipKit ck_io0       (U14)
##   crc_out[7]   <- ChipKit ck_io1       (V13)
##   crc_out[8]   <- ChipKit ck_io2       (T14)
##   crc_out[9]   <- ChipKit ck_io3       (T15)
##   crc_out[10]  <- ChipKit ck_io4       (V17)
##   crc_out[11]  <- ChipKit ck_io5       (V18)
##   crc_out[12]  <- ChipKit ck_io6       (R17)
##   crc_out[13]  <- ChipKit ck_io7       (R14)
##   crc_out[14]  <- ChipKit ck_io8       (N18)
##   crc_out[15]  <- ChipKit ck_io9       (M18)

## ============================================================
## PL System Clock (125 MHz)
## ============================================================
set_property -dict { PACKAGE_PIN H16  IOSTANDARD LVCMOS33 } [get_ports { clk }];
create_clock -add -name sys_clk_pin -period 8.00 -waveform {0 4} [get_ports { clk }];

## ============================================================
## Pmod JA - rst_n, valid, data_in[0:5]
## ============================================================
set_property -dict { PACKAGE_PIN Y18  IOSTANDARD LVCMOS33 } [get_ports { rst_n }];        # JA[0]
set_property -dict { PACKAGE_PIN Y19  IOSTANDARD LVCMOS33 } [get_ports { valid }];         # JA[1]
set_property -dict { PACKAGE_PIN Y16  IOSTANDARD LVCMOS33 } [get_ports { data_in[0] }];   # JA[2]
set_property -dict { PACKAGE_PIN Y17  IOSTANDARD LVCMOS33 } [get_ports { data_in[1] }];   # JA[3]
set_property -dict { PACKAGE_PIN U18  IOSTANDARD LVCMOS33 } [get_ports { data_in[2] }];   # JA[4]
set_property -dict { PACKAGE_PIN U19  IOSTANDARD LVCMOS33 } [get_ports { data_in[3] }];   # JA[5]
set_property -dict { PACKAGE_PIN W18  IOSTANDARD LVCMOS33 } [get_ports { data_in[4] }];   # JA[6]
set_property -dict { PACKAGE_PIN W19  IOSTANDARD LVCMOS33 } [get_ports { data_in[5] }];   # JA[7]

## ============================================================
## Pmod JB - data_in[6:7], crc_out[0:5]
## ============================================================
set_property -dict { PACKAGE_PIN W14  IOSTANDARD LVCMOS33 } [get_ports { data_in[6] }];   # JB[0]
set_property -dict { PACKAGE_PIN Y14  IOSTANDARD LVCMOS33 } [get_ports { data_in[7] }];   # JB[1]
set_property -dict { PACKAGE_PIN T11  IOSTANDARD LVCMOS33 } [get_ports { crc_out[0] }];   # JB[2]
set_property -dict { PACKAGE_PIN T10  IOSTANDARD LVCMOS33 } [get_ports { crc_out[1] }];   # JB[3]
set_property -dict { PACKAGE_PIN V16  IOSTANDARD LVCMOS33 } [get_ports { crc_out[2] }];   # JB[4]
set_property -dict { PACKAGE_PIN W16  IOSTANDARD LVCMOS33 } [get_ports { crc_out[3] }];   # JB[5]
set_property -dict { PACKAGE_PIN V12  IOSTANDARD LVCMOS33 } [get_ports { crc_out[4] }];   # JB[6]
set_property -dict { PACKAGE_PIN W13  IOSTANDARD LVCMOS33 } [get_ports { crc_out[5] }];   # JB[7]

## ============================================================
## ChipKit Outer Digital - crc_out[6:15]
## (JA + JB only provide 16 pins; the 16-bit CRC output needs
##  this overflow onto the ChipKit header)
## ============================================================
set_property -dict { PACKAGE_PIN U14  IOSTANDARD LVCMOS33 } [get_ports { crc_out[6] }];   # ck_io0
set_property -dict { PACKAGE_PIN V13  IOSTANDARD LVCMOS33 } [get_ports { crc_out[7] }];   # ck_io1
set_property -dict { PACKAGE_PIN T14  IOSTANDARD LVCMOS33 } [get_ports { crc_out[8] }];   # ck_io2
set_property -dict { PACKAGE_PIN T15  IOSTANDARD LVCMOS33 } [get_ports { crc_out[9] }];   # ck_io3
set_property -dict { PACKAGE_PIN V17  IOSTANDARD LVCMOS33 } [get_ports { crc_out[10] }];  # ck_io4
set_property -dict { PACKAGE_PIN V18  IOSTANDARD LVCMOS33 } [get_ports { crc_out[11] }];  # ck_io5
set_property -dict { PACKAGE_PIN R17  IOSTANDARD LVCMOS33 } [get_ports { crc_out[12] }];  # ck_io6
set_property -dict { PACKAGE_PIN R14  IOSTANDARD LVCMOS33 } [get_ports { crc_out[13] }];  # ck_io7
set_property -dict { PACKAGE_PIN N18  IOSTANDARD LVCMOS33 } [get_ports { crc_out[14] }];  # ck_io8
set_property -dict { PACKAGE_PIN M18  IOSTANDARD LVCMOS33 } [get_ports { crc_out[15] }];  # ck_io9
                                                