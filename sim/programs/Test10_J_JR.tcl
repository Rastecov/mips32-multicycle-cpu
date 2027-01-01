#expected memory contents when the run stops : 
#word 12 = 0x00000000 8 was never written J skipped it
#word 13 = 0x00000000  10 was never written JR skipped it
#word 14 = 0x00000007  reached only through JR 
 
 restart

add_wave {{/cpu_tb/U_1}}
add_wave {{/cpu_tb/U_0/U_datapath/U_Register_File}}

add_force {/cpu_tb/U_1/mw_U_0ram_table[0]} -radix hex {20070030}
add_force {/cpu_tb/U_1/mw_U_0ram_table[1]} -radix hex {20090018}
add_force {/cpu_tb/U_1/mw_U_0ram_table[2]} -radix hex {08000004}
add_force {/cpu_tb/U_1/mw_U_0ram_table[3]} -radix hex {20080063}
add_force {/cpu_tb/U_1/mw_U_0ram_table[4]} -radix hex {01200008}
add_force {/cpu_tb/U_1/mw_U_0ram_table[5]} -radix hex {200A0058}
add_force {/cpu_tb/U_1/mw_U_0ram_table[6]} -radix hex {200B0007}
add_force {/cpu_tb/U_1/mw_U_0ram_table[7]} -radix hex {ACE80000}
add_force {/cpu_tb/U_1/mw_U_0ram_table[8]} -radix hex {ACEA0004}
add_force {/cpu_tb/U_1/mw_U_0ram_table[9]} -radix hex {ACEB0008}


add_force clock 1 {0 5ns} -repeat_every 10ns
add_force reset 0
run 2500ps
add_force reset 1
run 5 ns
add_force reset 0
run 330 ns