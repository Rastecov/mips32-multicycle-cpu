restart
 log_wave -recursive /
 remove_forces -all

#expected memory contents when the run stops :
#   word 32  quotient  =   -14  = 0xFFFFFFF2
#   word 33  remainder =     2  = 0x00000002

add_force {/cpu_tb/U_1/mw_U_0ram_table[0]} -radix hex {20010064}; # addi $1, $0, 100    dividend = 100
add_force {/cpu_tb/U_1/mw_U_0ram_table[1]} -radix hex {2002FFF9}; # addi $2, $0, -7     divisor  = -7
add_force {/cpu_tb/U_1/mw_U_0ram_table[2]} -radix hex {00013FC3}; # sra  $7, $1, 31     $7 = 0 or -1, the sign of the dividend
add_force {/cpu_tb/U_1/mw_U_0ram_table[3]} -radix hex {000247C3}; # sra  $8, $2, 31     $8 = 0 or -1, the sign of the divisor
add_force {/cpu_tb/U_1/mw_U_0ram_table[4]} -radix hex {14E00001}; # bne  $7, $0, NEG_N  dividend negative? go negate it
add_force {/cpu_tb/U_1/mw_U_0ram_table[5]} -radix hex {08000007}; # j    ABS_N          otherwise skip the negate
add_force {/cpu_tb/U_1/mw_U_0ram_table[6]} -radix hex {00010822}; # sub  $1, $0, $1     NEG_N:  $1 = |dividend|
add_force {/cpu_tb/U_1/mw_U_0ram_table[7]} -radix hex {15000001}; # bne  $8, $0, NEG_D  ABS_N:  divisor negative? go negate it
add_force {/cpu_tb/U_1/mw_U_0ram_table[8]} -radix hex {0800000A}; # j    ABS_D          otherwise skip the negate
add_force {/cpu_tb/U_1/mw_U_0ram_table[9]} -radix hex {00021022}; # sub  $2, $0, $2     NEG_D:  $2 = |divisor|
add_force {/cpu_tb/U_1/mw_U_0ram_table[10]} -radix hex {00001821};# addu $3, $0, $0     ABS_D:  Q = 0, the running count
add_force {/cpu_tb/U_1/mw_U_0ram_table[11]} -radix hex {00202021};# addu $4, $1, $0     R = |dividend|, what is left to take from
add_force {/cpu_tb/U_1/mw_U_0ram_table[12]} -radix hex {00822822};# sub  $5, $4, $2     LOOP:   trial subtract, $5 = R - D
add_force {/cpu_tb/U_1/mw_U_0ram_table[13]} -radix hex {28A60000};# slti $6, $5, 0      $6 = 1 when R < D
add_force {/cpu_tb/U_1/mw_U_0ram_table[14]} -radix hex {14C00003};# bne  $6, $0, DONE   R smaller than D, nothing left to take
add_force {/cpu_tb/U_1/mw_U_0ram_table[15]} -radix hex {00A02021};# addu $4, $5, $0     it fits: keep it, R = R - D
add_force {/cpu_tb/U_1/mw_U_0ram_table[16]} -radix hex {20630001};# addi $3, $3, 1      count one more divisor
add_force {/cpu_tb/U_1/mw_U_0ram_table[17]} -radix hex {0800000C};# j    LOOP           go round again
add_force {/cpu_tb/U_1/mw_U_0ram_table[18]} -radix hex {00E84822};# sub  $9, $7, $8     DONE:   non zero when the two signs differ
add_force {/cpu_tb/U_1/mw_U_0ram_table[19]} -radix hex {15200001};# bne  $9, $0, NEG_Q  signs differ? go negate the quotient
add_force {/cpu_tb/U_1/mw_U_0ram_table[20]} -radix hex {08000016};# j    SIGN_R         otherwise skip the negate
add_force {/cpu_tb/U_1/mw_U_0ram_table[21]} -radix hex {00031822};# sub  $3, $0, $3     NEG_Q:  quotient is negative
add_force {/cpu_tb/U_1/mw_U_0ram_table[22]} -radix hex {14E00001};# bne  $7, $0, NEG_R  SIGN_R: remainder follows the DIVIDEND
add_force {/cpu_tb/U_1/mw_U_0ram_table[23]} -radix hex {08000019};# j    STORE          otherwise skip the negate
add_force {/cpu_tb/U_1/mw_U_0ram_table[24]} -radix hex {00042022};# sub  $4, $0, $4     NEG_R:  remainder is negative
add_force {/cpu_tb/U_1/mw_U_0ram_table[25]} -radix hex {200A0080};# addi $10, $0, 128   STORE:  byte 128 = word 32
add_force {/cpu_tb/U_1/mw_U_0ram_table[26]} -radix hex {AD430000};# sw   $3, 0($10)     quotient  -> word 32
add_force {/cpu_tb/U_1/mw_U_0ram_table[27]} -radix hex {AD440004};# sw   $4, 4($10)     remainder -> word 33
add_force {/cpu_tb/U_1/mw_U_0ram_table[28]} -radix hex {0800001C};# j    HALT           HALT:   jump to itself, stop here


add_force clock 1 {0 5ns} -repeat_every 10ns
add_force reset 0
run 2500ps
add_force reset 1
run 5 ns
add_force reset 0
run 10 us












