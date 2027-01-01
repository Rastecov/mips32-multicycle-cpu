/*---------------------------------------------------------------------------
 * 32-bit multicycle MIPS CPU  --  C testbench for the ZYNQ PS
 *
 * Runs the same programs that were verified in simulation, this time on
 * real hardware, and checks the results automatically instead of making
 * you read hex by eye.
 *
 * Follows the structure of the provided C_template.c :
 *   assert reset -> load BRAM -> release reset -> read BRAM back
 *
 * One addition over the template. After the program has had time to run,
 * the CPU is put BACK into reset before the results are read. The CPU
 * never halts on its own : it runs off the end of the program, coasts
 * through the rest of the 8K BRAM executing 0x00000000 (which decodes as
 * SLL $0,$0,0, a harmless NOP), wraps around and starts over. Freezing
 * it first makes the readback deterministic. Reset does not disturb BRAM
 * contents, only the CPU.
 *
 * The addresses below must match the Address Editor in the block design.
 *-------------------------------------------------------------------------*/

#include "xparameters.h"
#include "xil_cache.h"
#include "xtime_l.h"
#include <stdio.h>
#include "sleep.h"

#define BRAM_DEPTH           16
#define BRAM_CONTROLLER_ADDR 0x41000000
#define LAB_CPU_ADDR         0x40000000

#define MAX_CHECKS           4

/* how long to let the CPU run before freezing it, in microseconds.
 * the longest program here is the multiplication test at ~55 clocks,
 * which is 0.55 us at 100 MHz. 1000 us is enormous margin.          */
#define RUN_TIME_US          1000

/*---------------------------------------------------------------------------
 * A test is a 16 word program plus the memory words it is expected to
 * leave behind.
 *-------------------------------------------------------------------------*/
typedef struct {
    int      index;        /* which BRAM word to inspect      */
    uint32_t expected;     /* what it should contain          */
} check_t;

typedef struct {
    const char *name;
    uint32_t    program[BRAM_DEPTH];
    int         n_checks;
    check_t     checks[MAX_CHECKS];
} test_t;

/*---------------------------------------------------------------------------
 * The programs.
 *
 * Tests 0 to 6 share the same preamble :
 *     addi $7,  $0, 17     $7  = 0x00000011
 *     addi $11, $0, -3     $11 = 0xFFFFFFFD
 * then apply one operation and store the answer with
 *     sw $11, 15($7)       address 17 + 15 = 32, which is word 8
 *-------------------------------------------------------------------------*/
static const test_t tests[] = {

    /*-- 0 : AND -----------------------------------------------------------*/
    { "Test 0  AND",
      { 0x20070011, 0x200BFFFD, 0x00EB5824, 0xACEB000F,
        0x00000000, 0x00000000, 0x00000000, 0x00000000,
        0x00000000, 0x00000000, 0x00000000, 0x00000000,
        0x00000000, 0x00000000, 0x00000000, 0x00000000 },
      1, { { 8, 0x00000011 } } },          /* 17 & -3 = 17 */

    /*-- 1 : SUB -----------------------------------------------------------*/
    { "Test 1  SUB",
      { 0x20070011, 0x200BFFFD, 0x00EB5822, 0xACEB000F,
        0x00000000, 0x00000000, 0x00000000, 0x00000000,
        0x00000000, 0x00000000, 0x00000000, 0x00000000,
        0x00000000, 0x00000000, 0x00000000, 0x00000000 },
      1, { { 8, 0x00000014 } } },          /* 17 - (-3) = 20 */

    /*-- 2 : ADDU ----------------------------------------------------------*/
    { "Test 2  ADDU",
      { 0x20070011, 0x200BFFFD, 0x00EB5821, 0xACEB000F,
        0x00000000, 0x00000000, 0x00000000, 0x00000000,
        0x00000000, 0x00000000, 0x00000000, 0x00000000,
        0x00000000, 0x00000000, 0x00000000, 0x00000000 },
      1, { { 8, 0x0000000E } } },          /* 17 + (-3) = 14 */

    /*-- 3 : SRA -----------------------------------------------------------*/
    { "Test 3  SRA",
      { 0x20070011, 0x200BFFFD, 0x00075843, 0xACEB000F,
        0x00000000, 0x00000000, 0x00000000, 0x00000000,
        0x00000000, 0x00000000, 0x00000000, 0x00000000,
        0x00000000, 0x00000000, 0x00000000, 0x00000000 },
      1, { { 8, 0x00000008 } } },          /* 17 >> 1 = 8 */

    /*-- 4 : SLLV ----------------------------------------------------------*/
    { "Test 4  SLLV",
      { 0x20070011, 0x200BFFFD, 0x00E75804, 0xACEB000F,
        0x00000000, 0x00000000, 0x00000000, 0x00000000,
        0x00000000, 0x00000000, 0x00000000, 0x00000000,
        0x00000000, 0x00000000, 0x00000000, 0x00000000 },
      1, { { 8, 0x00220000 } } },          /* 17 << 17 */

    /*-- 5 : SLTI ----------------------------------------------------------*/
    { "Test 5  SLTI",
      { 0x20070011, 0x200BFFFD, 0x28EB003F, 0xACEB000F,
        0x00000000, 0x00000000, 0x00000000, 0x00000000,
        0x00000000, 0x00000000, 0x00000000, 0x00000000,
        0x00000000, 0x00000000, 0x00000000, 0x00000000 },
      1, { { 8, 0x00000001 } } },          /* 17 < 63 */

    /*-- 6 : BNE -----------------------------------------------------------*
     *   bne $11, $7, +3   taken, because -3 != 17, so the CPU skips the
     *   addi at word 3 and lands on word 6. Word 8 reading 2 instead of 1
     *   would mean the branch did not happen.
     *---------------------------------------------------------------------*/
    { "Test 6  BNE",
      { 0x20070011, 0x200BFFFD, 0x15670003, 0x20010002,
        0x00000000, 0x00000000, 0x20010001, 0xACE1000F,
        0x00000000, 0x00000000, 0x00000000, 0x00000000,
        0x00000000, 0x00000000, 0x00000000, 0x00000000 },
      1, { { 8, 0x00000001 } } },

    /*-- 7 : LUI, ORI, SW, LH ----------------------------------------------*
     *   $13 = 0x10010020. The BRAM decodes only the low bits of the
     *   address, so 0x10010020 lands in word 8 and 0x10010030 in word 12.
     *   LH at offset 2 takes the lower halfword, 0x4567, and sign
     *   extends it. 0x4567 is positive, so the answer is 0x00004567.
     *---------------------------------------------------------------------*/
    { "Test 7  LUI ORI SW LH",
      { 0x3C011001, 0x342D0020, 0x3C010123, 0x34294567,
        0xADA90000, 0x85AB0002, 0xADAB0010, 0x00000000,
        0x00000000, 0x00000000, 0x00000000, 0x00000000,
        0x00000000, 0x00000000, 0x00000000, 0x00000000 },
      2, { {  8, 0x01234567 },
           { 12, 0x00004567 } } },

    /*-- 8 : CLO -----------------------------------------------------------*
     *   $9 = -45 = 0xFFFFFFD3, which starts with 26 ones.
     *---------------------------------------------------------------------*/
    { "Test 8  CLO",
      { 0x3C011001, 0x342D0020, 0x2009FFD3, 0x712A5021,
        0xADAA0000, 0x00000000, 0x00000000, 0x00000000,
        0x00000000, 0x00000000, 0x00000000, 0x00000000,
        0x00000000, 0x00000000, 0x00000000, 0x00000000 },
      1, { { 8, 0x0000001A } } },          /* 26 */

    /*-- 9 : LW and AND ----------------------------------------------------*
     *   Stores 0xFF0F, reads it back with LW, ANDs with 0xBBBB.
     *   This is the only test where a value makes a round trip through
     *   memory, so it checks SW and LW against each other.
     *---------------------------------------------------------------------*/
    { "Test 9  LW AND",
      { 0x3C011001, 0x3403FF0F, 0xAC230020, 0x3405BBBB,
        0x00000000, 0x8C220020, 0x00452024, 0xAC240024,
        0x00000000, 0x00000000, 0x00000000, 0x00000000,
        0x00000000, 0x00000000, 0x00000000, 0x00000000 },
      2, { { 8, 0x0000FF0F },
           { 9, 0x0000BB0B } } },          /* 0xFF0F & 0xBBBB */

    /*-- 10 : J and JR -----------------------------------------------------*
     *   j 0x10   jumps over the addi at word 3, so $8 stays 0
     *   jr $9    with $9 = 24 jumps to word 6, so $10 stays 0
     *   Words 12 and 13 must both be 0. If either is non zero the jump
     *   did not take and the CPU fell through.
     *---------------------------------------------------------------------*/
    { "Test 10 J and JR",
      { 0x20070030, 0x20090018, 0x08000004, 0x20080063,
        0x01200008, 0x200A0058, 0x200B0007, 0xACE80000,
        0xACEA0004, 0xACEB0008, 0x00000000, 0x00000000,
        0x00000000, 0x00000000, 0x00000000, 0x00000000 },
      3, { { 12, 0x00000000 },
           { 13, 0x00000000 },
           { 14, 0x00000007 } } },

    /*-- 11 : MULTU, MFHI, MFLO --------------------------------------------*
     *   0x12345678 * 0x00010000 = 0x0000123456780000, which fills both
     *   HI and LO, then 3 * 3 = 9, which fills only LO.
     *
     *   The second multiply is the real test. Multiplier_AM runs
     *   S0 -> S1 -> S2 with no path back to S0, so it holds its result
     *   until it is reset. If word 15 came back 0x56780000 instead of 9,
     *   the control unit is not pulsing Mult_rst per instruction and the
     *   second MULTU returned the first product.
     *
     *   Word 12 is j 12, a jump to itself, so the CPU halts here instead
     *   of running on through the rest of the BRAM.
     *---------------------------------------------------------------------*/
    { "Test 11 MULTU MFHI MFLO",
      { 0x3C011234, 0x34215678, 0x3C020001, 0x00220019,
        0x00001810, 0x00002012, 0xAC030034, 0xAC040038,
        0x20060003, 0x00C60019, 0x00003812, 0xAC07003C,
        0x0800000C, 0x00000000, 0x00000000, 0x00000000 },
      3, { { 13, 0x00001234 },             /* HI of the first multiply  */
           { 14, 0x56780000 },             /* LO of the first multiply  */
           { 15, 0x00000009 } } }          /* LO of 3 * 3               */
};

#define N_TESTS (int)(sizeof(tests) / sizeof(tests[0]))

/*-------------------------------------------------------------------------*/
static void print_memory(volatile uint32_t *bram)
{
    int i;
    for (i = 0; i < BRAM_DEPTH; ++i) {
        printf("%2d : 0x%08X   ", i, (unsigned int)bram[i]);
        if (i % 2 == 1) {
            printf("\n");
        }
    }
}

/*-------------------------------------------------------------------------*/
static int run_test(const test_t *t, int verbose)
{
    volatile uint32_t *bram = (volatile uint32_t *)BRAM_CONTROLLER_ADDR;
    volatile uint32_t *cpu  = (volatile uint32_t *)LAB_CPU_ADDR;
    int i;
    int pass = 1;

    printf("\n-------------------------------------\n");
    printf("%s\n", t->name);
    printf("-------------------------------------\n");

    /* hold the CPU in reset while the program is loaded */
    cpu[0] = 1;

    for (i = 0; i < BRAM_DEPTH; ++i) {
        bram[i] = t->program[i];
    }

    if (verbose) {
        printf("Memory contents (BEFORE)\n");
        print_memory(bram);
    }

    /* release the CPU, let it run, then freeze it so the readback
     * cannot catch the program part way through a repeat pass       */
    cpu[0] = 0;
    usleep(RUN_TIME_US);
    cpu[0] = 1;

    if (verbose) {
        printf("Memory contents (AFTER)\n");
        print_memory(bram);
    }

    for (i = 0; i < t->n_checks; ++i) {
        uint32_t got = bram[t->checks[i].index];
        uint32_t exp = t->checks[i].expected;
        int ok = (got == exp);

        printf("  word %2d : got 0x%08X   expected 0x%08X   %s\n",
               t->checks[i].index,
               (unsigned int)got,
               (unsigned int)exp,
               ok ? "PASS" : "FAIL");

        if (!ok) {
            pass = 0;
        }
    }

    printf("  ==> %s\n", pass ? "PASS" : "FAIL");
    return pass;
}

/*-------------------------------------------------------------------------*/
int main(void)
{
    int i;
    int passed = 0;

    printf("\n=====================================\n");
    printf("32-bit multicycle MIPS CPU\n");
    printf("Hardware test, %d programs\n", N_TESTS);
    printf("=====================================\n");

    for (i = 0; i < N_TESTS; ++i) {
        /* set the second argument to 1 to dump all 16 memory words
         * before and after, the way C_template.c does               */
        passed += run_test(&tests[i], 0);
    }

    printf("\n=====================================\n");
    printf("RESULT : %d of %d programs passed\n", passed, N_TESTS);
    printf("=====================================\n");

    /* leave the CPU held in reset */
    *(volatile uint32_t *)LAB_CPU_ADDR = 1;

    return 0;
}
