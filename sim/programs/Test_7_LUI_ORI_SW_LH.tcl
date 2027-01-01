#expected memory contents when the run stops : 
#the full word that SW stored  word 8 = 0x01234567   
#LH at offset 2 sign extented Word 12 =0x00004567
 
 
 restart

add_wave {{/cpu_tb/U_1}}
add_wave {{/cpu_tb/U_0/U_datapath/U_Register_File}}

add_force {/cpu_tb/U_1/mw_U_0ram_table[0]} -radix hex {3C011001}
add_force {/cpu_tb/U_1/mw_U_0ram_table[1]} -radix hex {342D0020}
add_force {/cpu_tb/U_1/mw_U_0ram_table[2]} -radix hex {3C010123}
add_force {/cpu_tb/U_1/mw_U_0ram_table[3]} -radix hex {34294567}
add_force {/cpu_tb/U_1/mw_U_0ram_table[4]} -radix hex {ADA90000}
add_force {/cpu_tb/U_1/mw_U_0ram_table[5]} -radix hex {85AB0002}
add_force {/cpu_tb/U_1/mw_U_0ram_table[6]} -radix hex {ADAB0010}


add_force clock 1 {0 5ns} -repeat_every 10ns
add_force reset 0
run 2500ps
add_force reset 1
run 5 ns
add_force reset 0
run 300 ns