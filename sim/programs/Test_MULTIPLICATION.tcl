#expected memory contents when the run stops : 
#word 13 = 0x00001234 HIGH of 0x12345678 x 0x00010000
#word 14 = 0x56780000  LOW of 0x12345678 x 0x00010000
#word 15 = 0x00000009  Low of the second multiply 3x3
 
 restart
 log_wave -recursive /
 remove_forces -all

add_wave {{/cpu_tb/U_1}}
add_wave {{/cpu_tb/U_0/U_datapath/U_Register_File}}

add_force {/cpu_tb/U_1/mw_U_0ram_table[0]} -radix hex {3C011234}
add_force {/cpu_tb/U_1/mw_U_0ram_table[1]} -radix hex {34215678}
add_force {/cpu_tb/U_1/mw_U_0ram_table[2]} -radix hex {3C020001}
add_force {/cpu_tb/U_1/mw_U_0ram_table[3]} -radix hex {00220019}
add_force {/cpu_tb/U_1/mw_U_0ram_table[4]} -radix hex {00001810}
add_force {/cpu_tb/U_1/mw_U_0ram_table[5]} -radix hex {00002012}
add_force {/cpu_tb/U_1/mw_U_0ram_table[6]} -radix hex {AC030034}
add_force {/cpu_tb/U_1/mw_U_0ram_table[7]} -radix hex {AC040038}
add_force {/cpu_tb/U_1/mw_U_0ram_table[8]} -radix hex {20060003}
add_force {/cpu_tb/U_1/mw_U_0ram_table[9]} -radix hex {00C60019}
add_force {/cpu_tb/U_1/mw_U_0ram_table[10]} -radix hex {00003812}
add_force {/cpu_tb/U_1/mw_U_0ram_table[11]} -radix hex {AC07003C}
add_force {/cpu_tb/U_1/mw_U_0ram_table[12]} -radix hex {0800000C}


add_force clock 1 {0 5ns} -repeat_every 10ns
add_force reset 0
run 2500ps
add_force reset 1
run 5 ns
add_force reset 0
run 10 us

