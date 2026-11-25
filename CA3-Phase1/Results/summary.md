| Test | Result | Register mismatches | Memory mismatches |
|---|---|---|---|
| T00_sample_program | PASS | - | - |
| T01_addi_addiu | PASS | - | - |
| T02_slti_sltiu | PASS | - | - |
| T03_andi_ori_xori | PASS | - | - |
| T04_lui | **FAIL** | $s0, $s1, $s2, $s3, $s5, $s6, $s7 | - |
| T05_add_sub | PASS | - | - |
| T06_logic | PASS | - | - |
| T07_slt_sltu | PASS | - | - |
| T08_sll_sra | PASS | - | - |
| T09_srl | **FAIL** | $t6, $t7, $s0, $s1, $s2, $s3, $s4, $s5, $s6, $s7, $t8 | - |
| T10_sllv_srav | PASS | - | - |
| T11_srlv | **FAIL** | $t6, $s0, $s1, $s2, $s3, $s4, $s5, $s6, $s7, $t8, $t9 | - |
| T12_lw_sw | PASS | - | - |
| T13_beq_bne | PASS | - | - |
| T14_j_jal_jr | PASS | - | - |
| T15_jalr | **FAIL** | $a1, $t5, $ra | - |
| T16_zero_register | PASS | - | - |
| T17_all_registers | PASS | - | - |
| T18_memory_sweep | PASS | - | - |
| T19_far_jumps | PASS | - | - |
| T20_walking_bits | PASS | - | - |
| T21_fwd_alu | PASS | - | - |
| T22_fwd_store | PASS | - | - |
| T23_fwd_zero | PASS | - | - |
| T24_load_use_rs | **FAIL** | $s1, $s4 | - |
| T25_load_use_rt | **FAIL** | $s1, $s4, $s7 | - |
| T26_load_use_store | **FAIL** | $s0, $s1, $s2 | - |
| T27_load_use_branch | **FAIL** | $s1, $s3 | - |
| T28_load_spaced | PASS | - | - |
| T29_load_zero_dep | **FAIL** | $s0, $s3 | - |
| T30_branch_fwd | PASS | - | - |
| T31_jr_fwd | PASS | - | - |
| T32_jal_link_fwd | PASS | - | - |
| T33_flush_arith | PASS | - | - |
| T34_flush_store_after_branch | **FAIL** | $s2 | M[0] |
| T35_flush_jump_after_branch | **FAIL** | $s0, $s1, $s2, $s4, $s5, $s6 | - |
| T36_flush_second_slot | PASS | - | - |
| T37_loop_then_halt | **FAIL** | $t0, $s0 | - |
| T38_loop_then_store | **FAIL** | $s2 | M[0] |
| T39_loop_then_nop | PASS | - | - |
| T40_sum_array | **FAIL** | $t0, $t2, $s0 | M[0], M[400] |
| T41_sum_array_spaced | PASS | - | - |
| T42_fibonacci | PASS | - | - |
| T43_function_call | PASS | - | - |
| T44_memcpy | **FAIL** | $t0, $t2 | M[604], M[608], M[612], M[616], M[620], M[624], M[628] |
| T45_call_jalr | **FAIL** | $s0, $s1, $ra | - |

30 passed, 16 failed, 46 total
