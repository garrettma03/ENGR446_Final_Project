#include <stdio.h>
#include <stdint.h>
#include <string.h>
#include <stdbool.h>

#define CRC16 0xA001

#include "xil_types.h"

// Enable the PMU cycle counter
void init_pmu() {
	// Move to register from Coprocessor 15, opcode 1, %r = read register designated by "r" value, P15 register, P15 register's operational register, opcode 2
    asm volatile("MCR p15, 0, %0, c9, c14, 0" :: "r"(1));
    asm volatile("MCR p15, 0, %0, c9, c14, 2" :: "r"(0x8000000f));
    asm volatile("MCR p15, 0, %0, c9, c12, 0" :: "r"(7));
    asm volatile("MCR p15, 0, %0, c9, c12, 1" :: "r"(0x80000000));
}

// https://developer.arm.com/documentation/ddi0388/c/the-system-control-coprocessor/system-control-coprocessor-register-descriptions/cycle-count-register
// Read the cycle counter
uint32_t read_cycle_counter() {
    uint32_t val;
    // Move the value of PMCCNTR into the val register and return the current clock cycle
    asm volatile("MRC p15, 0, %0, c9, c13, 0" : "=r"(val));
    return val;
}

// CRC algorithm as described in the introduction
uint16_t crc16_byte(uint16_t crc, uint8_t byte) {
    crc ^= byte;
    for (int j = 0; j < 8; j++) {
        if (crc & 1)
            crc = (crc >> 1) ^ CRC16;
        else
            crc >>= 1;
    }
    return crc;
}

void print_crc_trace(uint16_t *trace, int len) {
    for (int i = 0; i < len; i++)
        // INDEX -> ASCII CHAR -> HEX OUTPUT
        xil_printf("  [%d] '%c' -> 0x%04X\r\n", i, ('1' + i), trace[i]);
}

int main() {
    init_pmu();

    // "123456789" as the test vector, known good CRC-16/MODBUS result is 0x4B37
    uint8_t data[] = {'1','2','3','4','5','6','7','8','9'};
    int len = sizeof(data);
    uint16_t trace[9];
    uint16_t crc;

    printf("\n--- STARTING CRC-16/MODBUS TEST (data: \"123456789\") ---\n");

    // Test 1: Clean back to back no errors
    printf("--- Test 1: Back-to-back (valid every cycle) ---\n");
    crc = 0xFFFF;
    uint32_t t1_start = read_cycle_counter();
    for (int i = 0; i < len; i++) {
        crc = crc16_byte(crc, data[i]);
        trace[i] = crc;
    }
    uint32_t t1_end = read_cycle_counter();

    print_crc_trace(trace, len);
    xil_printf("Final CRC: 0x%04X Expected: 0x4B37\n", crc);
    if (crc == 0x4B37){
        xil_printf("PASS\n");
    } else {
        xil_printf("FAIL\n");
    }
    xil_printf("Cycles: %u\r\n", t1_end - t1_start);

    // Test 2: Only send packet on each even index
    printf("--- Test 2: Idle gap between each byte ---\n");
    crc = 0xFFFF;
    int i = 0, cycle = 0;
    uint32_t t2_start = read_cycle_counter();
    while (i < len) {
        if (cycle % 2 == 0) {
            crc = crc16_byte(crc, data[i]);
            trace[i] = crc;
            i++;
        }
        // if cycle is odd, increment and skip it
        cycle++;
    }
    uint32_t t2_end = read_cycle_counter();

    print_crc_trace(trace, len);
    xil_printf("Final CRC: 0x%04X Expected: 0x4B37\n", crc);
    if (crc == 0x4B37){
        xil_printf("PASS\n");
    } else {
        xil_printf("FAIL\n");
    }
    xil_printf("Cycles: %u\r\n", t2_end - t2_start);

    // TEST 3: Partial feed, detect mismatch, retransmit
    printf("--- Test 3: Partial feed, bad CRC detected, retransmit ---\n");

    crc = 0xFFFF;
    uint32_t t3_start = read_cycle_counter();
    for (int i = 0; i < 4; i++) {
        crc = crc16_byte(crc, data[i]);
        trace[i] = crc;
    }
    uint32_t t3_end = read_cycle_counter();

    printf("CRC after partial feed ('1234' only):\n");
    for (int i = 0; i < 4; i++)
        xil_printf("[%d] '%c' -> 0x%04X\r\n", i, ('1' + i), trace[i]);
    xil_printf("Partial CRC: 0x%04X Expected: 0x4B37\n", crc);
    if (crc == 0x4B37){
        xil_printf("PASS\n");
    } else {
        xil_printf("RETRANSMITTING\n");
    }
    xil_printf("Cycles (partial): %u\r\n", t3_end - t3_start);

    // error detected, reset and retransmit
    crc = 0xFFFF;
    printf("Retransmitting full packet...\n");
    uint32_t t3r_start = read_cycle_counter();
    for (int i = 0; i < len; i++) {
        crc = crc16_byte(crc, data[i]);
        trace[i] = crc;
    }
    uint32_t t3r_end = read_cycle_counter();

    printf("CRC after full retransmit ('123456789'):\n");
    print_crc_trace(trace, len);
    xil_printf("Final CRC: 0x%04X Expected: 0x4B37\n", crc);
    xil_printf("Cycles (retransmit): %u\r\n", t3r_end - t3r_start);

    // Test 4: Wrong data '123456788' instead of '123456789'
    // Sender computes CRC over the correct data and appends 0x4B37
    // Receiver gets corrupted data, recomputes, gets a different CRC -> mismatch -> error
    printf("--- Test 4: Corrupted data ('123456788' instead of '123456789') ---\n");

    uint8_t bad_packet[] = {'1','2','3','4','5','6','7','8','8'};  // last byte wrong
    uint16_t trace_bad[9];

    // Receiver recomputes CRC over what it actually received
    crc = 0xFFFF;
    uint32_t t4_start = read_cycle_counter();
    for (int i = 0; i < len; i++) {
        crc = crc16_byte(crc, bad_packet[i]);
        trace_bad[i] = crc;
    }
    uint32_t t4_end = read_cycle_counter();

    print_crc_trace(trace_bad, len);
    xil_printf("CRC of received data : 0x%04X\r\n", crc);
    xil_printf("CRC sender appended: 0x4B37\r\n");
    if (crc == 0x4B37){
        xil_printf("PASS\n");
    } else {
        xil_printf("FAIL\n");
    }
    xil_printf("Cycles: %u\r\n", t4_end - t4_start);

    return 0;
}
