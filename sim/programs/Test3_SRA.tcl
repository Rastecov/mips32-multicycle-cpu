#expected memory contents when the run stops : word 8 = 0x00000008     17 >> 1 arithmetic shift right = 8
 restart

add_wave {{/cpu_tb/U_1}}
add_wave {{/cpu_tb/U_0/U_datapath/U_Register_File}}

add_force {/cpu_tb/U_1/mw_U_0ram_table[0]} -radix hex {20070011}
add_force {/cpu_tb/U_1/mw_U_0ram_table[1]} -radix hex {200BFFFD}
add_force {/cpu_tb/U_1/mw_U_0ram_table[2]} -radix hex {00075843}
add_force {/cpu_tb/U_1/mw_U_0ram_table[3]} -radix hex {ACEB000F}

add_force clock 1 {0 5ns} -repeat_every 10ns
add_force reset 0
run 2500ps
add_force reset 1
run 5 ns
add_force reset 0
run 200 ns