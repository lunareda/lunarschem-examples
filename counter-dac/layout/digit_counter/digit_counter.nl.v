module digit_counter (carry,
    clk,
    en,
    rst_n,
    up,
    digit,
    seg);
 output carry;
 input clk;
 input en;
 input rst_n;
 input up;
 output [3:0] digit;
 output [6:0] seg;

 wire _000_;
 wire _001_;
 wire _002_;
 wire _003_;
 wire _004_;
 wire _005_;
 wire _006_;
 wire _007_;
 wire _008_;
 wire _009_;
 wire _010_;
 wire _011_;
 wire _012_;
 wire _013_;
 wire _014_;
 wire _015_;
 wire _016_;
 wire _017_;
 wire _018_;
 wire _019_;
 wire _020_;
 wire _021_;
 wire _022_;
 wire _023_;
 wire _024_;
 wire _025_;
 wire _026_;
 wire _027_;
 wire _028_;
 wire _029_;
 wire _030_;
 wire _031_;
 wire _032_;
 wire _033_;
 wire _034_;
 wire _035_;
 wire _036_;
 wire _037_;
 wire _038_;
 wire _039_;
 wire _040_;
 wire _041_;
 wire _042_;
 wire _043_;
 wire _044_;
 wire _045_;
 wire net4;
 wire net5;
 wire net6;
 wire net7;
 wire net8;
 wire net1;
 wire net2;
 wire net9;
 wire net10;
 wire net11;
 wire net12;
 wire net13;
 wire net14;
 wire net15;
 wire net3;
 wire clknet_0_clk;
 wire clknet_1_0__leaf_clk;
 wire clknet_1_1__leaf_clk;

 sky130_fd_sc_hd__decap_3 FILLER_0_109 ();
 sky130_fd_sc_hd__decap_12 FILLER_0_113 ();
 sky130_fd_sc_hd__decap_12 FILLER_0_15 ();
 sky130_fd_sc_hd__fill_1 FILLER_0_27 ();
 sky130_fd_sc_hd__decap_8 FILLER_0_29 ();
 sky130_fd_sc_hd__decap_12 FILLER_0_3 ();
 sky130_fd_sc_hd__decap_4 FILLER_0_41 ();
 sky130_fd_sc_hd__decap_6 FILLER_0_49 ();
 sky130_fd_sc_hd__fill_1 FILLER_0_55 ();
 sky130_fd_sc_hd__decap_12 FILLER_0_57 ();
 sky130_fd_sc_hd__decap_12 FILLER_0_69 ();
 sky130_fd_sc_hd__decap_3 FILLER_0_81 ();
 sky130_fd_sc_hd__decap_12 FILLER_0_85 ();
 sky130_fd_sc_hd__decap_12 FILLER_0_97 ();
 sky130_fd_sc_hd__decap_12 FILLER_10_100 ();
 sky130_fd_sc_hd__decap_12 FILLER_10_112 ();
 sky130_fd_sc_hd__fill_1 FILLER_10_124 ();
 sky130_fd_sc_hd__decap_6 FILLER_10_21 ();
 sky130_fd_sc_hd__fill_1 FILLER_10_27 ();
 sky130_fd_sc_hd__decap_12 FILLER_10_29 ();
 sky130_fd_sc_hd__fill_2 FILLER_10_41 ();
 sky130_fd_sc_hd__decap_12 FILLER_10_47 ();
 sky130_fd_sc_hd__decap_6 FILLER_10_59 ();
 sky130_fd_sc_hd__fill_1 FILLER_10_65 ();
 sky130_fd_sc_hd__decap_12 FILLER_10_69 ();
 sky130_fd_sc_hd__decap_8 FILLER_10_7 ();
 sky130_fd_sc_hd__decap_3 FILLER_10_81 ();
 sky130_fd_sc_hd__decap_8 FILLER_11_103 ();
 sky130_fd_sc_hd__fill_1 FILLER_11_111 ();
 sky130_fd_sc_hd__decap_8 FILLER_11_113 ();
 sky130_fd_sc_hd__decap_8 FILLER_11_17 ();
 sky130_fd_sc_hd__fill_2 FILLER_11_25 ();
 sky130_fd_sc_hd__fill_2 FILLER_11_3 ();
 sky130_fd_sc_hd__decap_12 FILLER_11_30 ();
 sky130_fd_sc_hd__decap_12 FILLER_11_42 ();
 sky130_fd_sc_hd__fill_2 FILLER_11_54 ();
 sky130_fd_sc_hd__decap_4 FILLER_11_57 ();
 sky130_fd_sc_hd__decap_3 FILLER_11_68 ();
 sky130_fd_sc_hd__decap_12 FILLER_11_91 ();
 sky130_fd_sc_hd__decap_12 FILLER_12_109 ();
 sky130_fd_sc_hd__decap_8 FILLER_12_19 ();
 sky130_fd_sc_hd__fill_1 FILLER_12_27 ();
 sky130_fd_sc_hd__decap_4 FILLER_12_39 ();
 sky130_fd_sc_hd__fill_1 FILLER_12_43 ();
 sky130_fd_sc_hd__decap_8 FILLER_12_54 ();
 sky130_fd_sc_hd__decap_12 FILLER_12_7 ();
 sky130_fd_sc_hd__decap_12 FILLER_12_85 ();
 sky130_fd_sc_hd__decap_12 FILLER_12_97 ();
 sky130_fd_sc_hd__decap_4 FILLER_13_107 ();
 sky130_fd_sc_hd__fill_1 FILLER_13_111 ();
 sky130_fd_sc_hd__decap_12 FILLER_13_113 ();
 sky130_fd_sc_hd__decap_12 FILLER_13_15 ();
 sky130_fd_sc_hd__decap_12 FILLER_13_27 ();
 sky130_fd_sc_hd__decap_12 FILLER_13_3 ();
 sky130_fd_sc_hd__decap_6 FILLER_13_39 ();
 sky130_fd_sc_hd__decap_3 FILLER_13_53 ();
 sky130_fd_sc_hd__decap_4 FILLER_13_67 ();
 sky130_fd_sc_hd__decap_12 FILLER_13_83 ();
 sky130_fd_sc_hd__decap_12 FILLER_13_95 ();
 sky130_fd_sc_hd__decap_12 FILLER_14_109 ();
 sky130_fd_sc_hd__decap_4 FILLER_14_121 ();
 sky130_fd_sc_hd__decap_12 FILLER_14_15 ();
 sky130_fd_sc_hd__fill_1 FILLER_14_27 ();
 sky130_fd_sc_hd__decap_12 FILLER_14_29 ();
 sky130_fd_sc_hd__decap_12 FILLER_14_3 ();
 sky130_fd_sc_hd__decap_12 FILLER_14_41 ();
 sky130_fd_sc_hd__decap_12 FILLER_14_53 ();
 sky130_fd_sc_hd__decap_12 FILLER_14_65 ();
 sky130_fd_sc_hd__decap_6 FILLER_14_77 ();
 sky130_fd_sc_hd__fill_1 FILLER_14_83 ();
 sky130_fd_sc_hd__decap_12 FILLER_14_85 ();
 sky130_fd_sc_hd__decap_12 FILLER_14_97 ();
 sky130_fd_sc_hd__decap_6 FILLER_15_105 ();
 sky130_fd_sc_hd__fill_1 FILLER_15_111 ();
 sky130_fd_sc_hd__decap_12 FILLER_15_113 ();
 sky130_fd_sc_hd__decap_12 FILLER_15_15 ();
 sky130_fd_sc_hd__decap_12 FILLER_15_27 ();
 sky130_fd_sc_hd__decap_12 FILLER_15_3 ();
 sky130_fd_sc_hd__decap_12 FILLER_15_39 ();
 sky130_fd_sc_hd__decap_4 FILLER_15_51 ();
 sky130_fd_sc_hd__fill_1 FILLER_15_55 ();
 sky130_fd_sc_hd__decap_12 FILLER_15_57 ();
 sky130_fd_sc_hd__decap_12 FILLER_15_69 ();
 sky130_fd_sc_hd__decap_12 FILLER_15_81 ();
 sky130_fd_sc_hd__decap_12 FILLER_15_93 ();
 sky130_fd_sc_hd__decap_8 FILLER_16_101 ();
 sky130_fd_sc_hd__decap_3 FILLER_16_109 ();
 sky130_fd_sc_hd__decap_12 FILLER_16_113 ();
 sky130_fd_sc_hd__decap_12 FILLER_16_15 ();
 sky130_fd_sc_hd__fill_1 FILLER_16_27 ();
 sky130_fd_sc_hd__decap_12 FILLER_16_29 ();
 sky130_fd_sc_hd__decap_12 FILLER_16_3 ();
 sky130_fd_sc_hd__decap_8 FILLER_16_41 ();
 sky130_fd_sc_hd__fill_2 FILLER_16_49 ();
 sky130_fd_sc_hd__fill_1 FILLER_16_55 ();
 sky130_fd_sc_hd__fill_2 FILLER_16_57 ();
 sky130_fd_sc_hd__decap_12 FILLER_16_63 ();
 sky130_fd_sc_hd__fill_2 FILLER_16_75 ();
 sky130_fd_sc_hd__decap_3 FILLER_16_81 ();
 sky130_fd_sc_hd__decap_12 FILLER_16_89 ();
 sky130_fd_sc_hd__decap_6 FILLER_1_105 ();
 sky130_fd_sc_hd__fill_1 FILLER_1_111 ();
 sky130_fd_sc_hd__decap_12 FILLER_1_113 ();
 sky130_fd_sc_hd__decap_12 FILLER_1_15 ();
 sky130_fd_sc_hd__decap_12 FILLER_1_27 ();
 sky130_fd_sc_hd__decap_12 FILLER_1_3 ();
 sky130_fd_sc_hd__decap_12 FILLER_1_39 ();
 sky130_fd_sc_hd__decap_4 FILLER_1_51 ();
 sky130_fd_sc_hd__fill_1 FILLER_1_55 ();
 sky130_fd_sc_hd__decap_12 FILLER_1_57 ();
 sky130_fd_sc_hd__decap_12 FILLER_1_69 ();
 sky130_fd_sc_hd__decap_12 FILLER_1_81 ();
 sky130_fd_sc_hd__decap_12 FILLER_1_93 ();
 sky130_fd_sc_hd__decap_12 FILLER_2_109 ();
 sky130_fd_sc_hd__decap_4 FILLER_2_121 ();
 sky130_fd_sc_hd__decap_12 FILLER_2_15 ();
 sky130_fd_sc_hd__fill_1 FILLER_2_27 ();
 sky130_fd_sc_hd__decap_6 FILLER_2_29 ();
 sky130_fd_sc_hd__decap_12 FILLER_2_3 ();
 sky130_fd_sc_hd__decap_8 FILLER_2_75 ();
 sky130_fd_sc_hd__fill_1 FILLER_2_83 ();
 sky130_fd_sc_hd__decap_12 FILLER_2_85 ();
 sky130_fd_sc_hd__decap_12 FILLER_2_97 ();
 sky130_fd_sc_hd__decap_6 FILLER_3_105 ();
 sky130_fd_sc_hd__fill_1 FILLER_3_111 ();
 sky130_fd_sc_hd__decap_12 FILLER_3_113 ();
 sky130_fd_sc_hd__decap_12 FILLER_3_15 ();
 sky130_fd_sc_hd__decap_8 FILLER_3_27 ();
 sky130_fd_sc_hd__decap_12 FILLER_3_3 ();
 sky130_fd_sc_hd__fill_1 FILLER_3_35 ();
 sky130_fd_sc_hd__decap_12 FILLER_3_57 ();
 sky130_fd_sc_hd__decap_12 FILLER_3_69 ();
 sky130_fd_sc_hd__decap_12 FILLER_3_81 ();
 sky130_fd_sc_hd__decap_12 FILLER_3_93 ();
 sky130_fd_sc_hd__decap_12 FILLER_4_109 ();
 sky130_fd_sc_hd__decap_4 FILLER_4_121 ();
 sky130_fd_sc_hd__decap_12 FILLER_4_15 ();
 sky130_fd_sc_hd__fill_1 FILLER_4_27 ();
 sky130_fd_sc_hd__decap_8 FILLER_4_29 ();
 sky130_fd_sc_hd__decap_12 FILLER_4_3 ();
 sky130_fd_sc_hd__decap_12 FILLER_4_57 ();
 sky130_fd_sc_hd__decap_12 FILLER_4_69 ();
 sky130_fd_sc_hd__decap_3 FILLER_4_81 ();
 sky130_fd_sc_hd__decap_12 FILLER_4_85 ();
 sky130_fd_sc_hd__decap_12 FILLER_4_97 ();
 sky130_fd_sc_hd__decap_4 FILLER_5_108 ();
 sky130_fd_sc_hd__decap_4 FILLER_5_113 ();
 sky130_fd_sc_hd__decap_8 FILLER_5_15 ();
 sky130_fd_sc_hd__fill_2 FILLER_5_23 ();
 sky130_fd_sc_hd__decap_12 FILLER_5_3 ();
 sky130_fd_sc_hd__fill_2 FILLER_5_45 ();
 sky130_fd_sc_hd__decap_4 FILLER_5_51 ();
 sky130_fd_sc_hd__fill_1 FILLER_5_55 ();
 sky130_fd_sc_hd__decap_4 FILLER_5_57 ();
 sky130_fd_sc_hd__fill_1 FILLER_5_61 ();
 sky130_fd_sc_hd__decap_12 FILLER_5_84 ();
 sky130_fd_sc_hd__decap_12 FILLER_5_96 ();
 sky130_fd_sc_hd__decap_12 FILLER_6_109 ();
 sky130_fd_sc_hd__decap_4 FILLER_6_121 ();
 sky130_fd_sc_hd__decap_3 FILLER_6_15 ();
 sky130_fd_sc_hd__decap_3 FILLER_6_25 ();
 sky130_fd_sc_hd__decap_12 FILLER_6_3 ();
 sky130_fd_sc_hd__decap_12 FILLER_6_49 ();
 sky130_fd_sc_hd__fill_1 FILLER_6_83 ();
 sky130_fd_sc_hd__decap_12 FILLER_6_97 ();
 sky130_fd_sc_hd__decap_4 FILLER_7_107 ();
 sky130_fd_sc_hd__decap_3 FILLER_7_11 ();
 sky130_fd_sc_hd__fill_1 FILLER_7_111 ();
 sky130_fd_sc_hd__decap_12 FILLER_7_113 ();
 sky130_fd_sc_hd__decap_4 FILLER_7_18 ();
 sky130_fd_sc_hd__decap_8 FILLER_7_3 ();
 sky130_fd_sc_hd__decap_6 FILLER_7_50 ();
 sky130_fd_sc_hd__decap_6 FILLER_7_57 ();
 sky130_fd_sc_hd__fill_1 FILLER_7_63 ();
 sky130_fd_sc_hd__decap_4 FILLER_7_67 ();
 sky130_fd_sc_hd__decap_12 FILLER_7_95 ();
 sky130_fd_sc_hd__decap_12 FILLER_8_109 ();
 sky130_fd_sc_hd__decap_4 FILLER_8_15 ();
 sky130_fd_sc_hd__fill_1 FILLER_8_19 ();
 sky130_fd_sc_hd__fill_1 FILLER_8_36 ();
 sky130_fd_sc_hd__decap_6 FILLER_8_55 ();
 sky130_fd_sc_hd__fill_1 FILLER_8_65 ();
 sky130_fd_sc_hd__decap_4 FILLER_8_7 ();
 sky130_fd_sc_hd__decap_8 FILLER_8_76 ();
 sky130_fd_sc_hd__decap_12 FILLER_8_85 ();
 sky130_fd_sc_hd__decap_12 FILLER_8_97 ();
 sky130_fd_sc_hd__decap_6 FILLER_9_105 ();
 sky130_fd_sc_hd__fill_1 FILLER_9_111 ();
 sky130_fd_sc_hd__decap_12 FILLER_9_113 ();
 sky130_fd_sc_hd__fill_2 FILLER_9_15 ();
 sky130_fd_sc_hd__decap_4 FILLER_9_24 ();
 sky130_fd_sc_hd__fill_1 FILLER_9_28 ();
 sky130_fd_sc_hd__decap_8 FILLER_9_46 ();
 sky130_fd_sc_hd__fill_2 FILLER_9_54 ();
 sky130_fd_sc_hd__decap_8 FILLER_9_64 ();
 sky130_fd_sc_hd__decap_8 FILLER_9_7 ();
 sky130_fd_sc_hd__fill_1 FILLER_9_87 ();
 sky130_fd_sc_hd__decap_12 FILLER_9_93 ();
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_0_Left_17 ();
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_0_Right_0 ();
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_10_Left_27 ();
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_10_Right_10 ();
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_11_Left_28 ();
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_11_Right_11 ();
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_12_Left_29 ();
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_12_Right_12 ();
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_13_Left_30 ();
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_13_Right_13 ();
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_14_Left_31 ();
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_14_Right_14 ();
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_15_Left_32 ();
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_15_Right_15 ();
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_16_Left_33 ();
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_16_Right_16 ();
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_1_Left_18 ();
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_1_Right_1 ();
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_2_Left_19 ();
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_2_Right_2 ();
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_3_Left_20 ();
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_3_Right_3 ();
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_4_Left_21 ();
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_4_Right_4 ();
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_5_Left_22 ();
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_5_Right_5 ();
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_6_Left_23 ();
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_6_Right_6 ();
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_7_Left_24 ();
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_7_Right_7 ();
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_8_Left_25 ();
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_8_Right_8 ();
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_9_Left_26 ();
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_9_Right_9 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_0_34 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_0_35 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_0_36 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_0_37 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_10_56 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_10_57 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_11_58 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_11_59 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_12_60 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_12_61 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_13_62 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_13_63 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_14_64 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_14_65 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_15_66 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_15_67 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_16_68 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_16_69 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_16_70 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_16_71 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_1_38 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_1_39 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_2_40 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_2_41 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_3_42 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_3_43 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_4_44 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_4_45 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_5_46 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_5_47 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_6_48 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_6_49 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_7_50 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_7_51 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_8_52 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_8_53 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_9_54 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_9_55 ();
 sky130_fd_sc_hd__inv_1 _046_ (.A(net7),
    .Y(_004_));
 sky130_fd_sc_hd__buf_8 _047_ (.A(net6),
    .X(_005_));
 sky130_fd_sc_hd__inv_1 _048_ (.A(net1),
    .Y(_013_));
 sky130_fd_sc_hd__and2b_2 _049_ (.A_N(net5),
    .B(net8),
    .X(_014_));
 sky130_fd_sc_hd__and2b_2 _050_ (.A_N(net8),
    .B(net5),
    .X(_015_));
 sky130_fd_sc_hd__nor3_1 _051_ (.A(net7),
    .B(_014_),
    .C(_015_),
    .Y(_016_));
 sky130_fd_sc_hd__xor2_1 _052_ (.A(net5),
    .B(net3),
    .X(_017_));
 sky130_fd_sc_hd__o21ai_0 _053_ (.A1(_013_),
    .A2(_017_),
    .B1(_005_),
    .Y(_018_));
 sky130_fd_sc_hd__o41ai_4 _054_ (.A1(_013_),
    .A2(_005_),
    .A3(_016_),
    .A4(_017_),
    .B1(_018_),
    .Y(_002_));
 sky130_fd_sc_hd__xor2_1 _055_ (.A(net1),
    .B(_007_),
    .X(_001_));
 sky130_fd_sc_hd__buf_2 _056_ (.A(net8),
    .X(_019_));
 sky130_fd_sc_hd__inv_1 _057_ (.A(net3),
    .Y(_020_));
 sky130_fd_sc_hd__and3_2 _058_ (.A(_005_),
    .B(net5),
    .C(net3),
    .X(_006_));
 sky130_fd_sc_hd__and2_2 _059_ (.A(net6),
    .B(net5),
    .X(_021_));
 sky130_fd_sc_hd__o221ai_1 _060_ (.A1(_007_),
    .A2(_020_),
    .B1(_021_),
    .B2(_004_),
    .C1(net1),
    .Y(_022_));
 sky130_fd_sc_hd__inv_1 _061_ (.A(net6),
    .Y(_023_));
 sky130_fd_sc_hd__nor3_1 _062_ (.A(net5),
    .B(net8),
    .C(net3),
    .Y(_024_));
 sky130_fd_sc_hd__and2_1 _063_ (.A(net6),
    .B(net8),
    .X(_025_));
 sky130_fd_sc_hd__buf_2 _064_ (.A(_025_),
    .X(_026_));
 sky130_fd_sc_hd__a31o_1 _065_ (.A1(net1),
    .A2(_023_),
    .A3(_024_),
    .B1(_026_),
    .X(_027_));
 sky130_fd_sc_hd__nand2_1 _066_ (.A(_007_),
    .B(_019_),
    .Y(_028_));
 sky130_fd_sc_hd__nand2_1 _067_ (.A(net1),
    .B(_005_),
    .Y(_029_));
 sky130_fd_sc_hd__nand4b_1 _068_ (.A_N(net8),
    .B(net3),
    .C(net7),
    .D(_007_),
    .Y(_030_));
 sky130_fd_sc_hd__buf_8 _069_ (.A(net5),
    .X(_007_));
 sky130_fd_sc_hd__o22ai_1 _070_ (.A1(net3),
    .A2(_028_),
    .B1(_029_),
    .B2(_030_),
    .Y(_031_));
 sky130_fd_sc_hd__a221o_1 _071_ (.A1(_019_),
    .A2(_022_),
    .B1(_027_),
    .B2(_004_),
    .C1(_031_),
    .X(_032_));
 sky130_fd_sc_hd__buf_2 _072_ (.A(_032_),
    .X(_000_));
 sky130_fd_sc_hd__nor2_1 _073_ (.A(net7),
    .B(net6),
    .Y(_033_));
 sky130_fd_sc_hd__nor2_4 _074_ (.A(_005_),
    .B(_007_),
    .Y(_034_));
 sky130_fd_sc_hd__o21a_4 _075_ (.A1(_019_),
    .A2(_034_),
    .B1(_011_),
    .X(_035_));
 sky130_fd_sc_hd__a211oi_2 _076_ (.A1(_015_),
    .A2(_033_),
    .B1(_035_),
    .C1(_026_),
    .Y(net9));
 sky130_fd_sc_hd__nor2_1 _077_ (.A(_021_),
    .B(_034_),
    .Y(_036_));
 sky130_fd_sc_hd__o22ai_2 _078_ (.A1(_011_),
    .A2(_026_),
    .B1(_036_),
    .B2(_019_),
    .Y(net10));
 sky130_fd_sc_hd__nor2_1 _079_ (.A(_011_),
    .B(_007_),
    .Y(_037_));
 sky130_fd_sc_hd__nor4b_1 _080_ (.A(_005_),
    .B(_007_),
    .C(net3),
    .D_N(net8),
    .Y(_008_));
 sky130_fd_sc_hd__o22ai_2 _081_ (.A1(_011_),
    .A2(_005_),
    .B1(_019_),
    .B2(_037_),
    .Y(net11));
 sky130_fd_sc_hd__a21oi_1 _082_ (.A1(_011_),
    .A2(_007_),
    .B1(_019_),
    .Y(_038_));
 sky130_fd_sc_hd__nor2_1 _083_ (.A(_023_),
    .B(_038_),
    .Y(_039_));
 sky130_fd_sc_hd__a211oi_2 _084_ (.A1(_015_),
    .A2(_033_),
    .B1(_035_),
    .C1(_039_),
    .Y(net12));
 sky130_fd_sc_hd__a211oi_2 _085_ (.A1(_011_),
    .A2(_023_),
    .B1(_007_),
    .C1(_026_),
    .Y(net13));
 sky130_fd_sc_hd__nand2b_1 _086_ (.A_N(_015_),
    .B(_033_),
    .Y(_040_));
 sky130_fd_sc_hd__nand2b_1 _087_ (.A_N(_019_),
    .B(net7),
    .Y(_041_));
 sky130_fd_sc_hd__a21oi_2 _088_ (.A1(_040_),
    .A2(_041_),
    .B1(_021_),
    .Y(net14));
 sky130_fd_sc_hd__nor3_1 _089_ (.A(_011_),
    .B(_005_),
    .C(_019_),
    .Y(_042_));
 sky130_fd_sc_hd__o21a_1 _090_ (.A1(_019_),
    .A2(_021_),
    .B1(_011_),
    .X(_043_));
 sky130_fd_sc_hd__o21ai_0 _091_ (.A1(_006_),
    .A2(_008_),
    .B1(net1),
    .Y(_009_));
 sky130_fd_sc_hd__nor3_2 _092_ (.A(_026_),
    .B(_042_),
    .C(_043_),
    .Y(net15));
 sky130_fd_sc_hd__and2_2 _093_ (.A(net5),
    .B(net3),
    .X(_044_));
 sky130_fd_sc_hd__a21oi_1 _094_ (.A1(_019_),
    .A2(_044_),
    .B1(_024_),
    .Y(_045_));
 sky130_fd_sc_hd__nor4_4 _095_ (.A(_011_),
    .B(_013_),
    .C(_005_),
    .D(_045_),
    .Y(net4));
 sky130_fd_sc_hd__nor3_1 _096_ (.A(_005_),
    .B(_007_),
    .C(net3),
    .Y(_010_));
 sky130_fd_sc_hd__buf_2 _097_ (.A(net7),
    .X(_011_));
 sky130_fd_sc_hd__o211a_1 _098_ (.A1(_006_),
    .A2(_010_),
    .B1(_011_),
    .C1(net1),
    .X(_012_));
 sky130_fd_sc_hd__a21oi_2 _099_ (.A1(_004_),
    .A2(_009_),
    .B1(_012_),
    .Y(_003_));
 sky130_fd_sc_hd__dfrtp_1 _100_ (.CLK(clknet_1_1__leaf_clk),
    .D(_001_),
    .RESET_B(net2),
    .Q(net5));
 sky130_fd_sc_hd__dfrtp_1 _101_ (.CLK(clknet_1_0__leaf_clk),
    .D(_002_),
    .RESET_B(net2),
    .Q(net6));
 sky130_fd_sc_hd__dfrtp_1 _102_ (.CLK(clknet_1_1__leaf_clk),
    .D(_003_),
    .RESET_B(net2),
    .Q(net7));
 sky130_fd_sc_hd__dfrtp_1 _103_ (.CLK(clknet_1_0__leaf_clk),
    .D(_000_),
    .RESET_B(net2),
    .Q(net8));
 sky130_fd_sc_hd__clkbuf_16 clkbuf_0_clk (.A(clk),
    .X(clknet_0_clk));
 sky130_fd_sc_hd__clkbuf_16 clkbuf_1_0__f_clk (.A(clknet_0_clk),
    .X(clknet_1_0__leaf_clk));
 sky130_fd_sc_hd__clkbuf_16 clkbuf_1_1__f_clk (.A(clknet_0_clk),
    .X(clknet_1_1__leaf_clk));
 sky130_fd_sc_hd__buf_2 input1 (.A(en),
    .X(net1));
 sky130_fd_sc_hd__buf_2 input2 (.A(rst_n),
    .X(net2));
 sky130_fd_sc_hd__buf_2 input3 (.A(up),
    .X(net3));
 sky130_fd_sc_hd__buf_2 output10 (.A(net10),
    .X(seg[1]));
 sky130_fd_sc_hd__buf_2 output11 (.A(net11),
    .X(seg[2]));
 sky130_fd_sc_hd__buf_2 output12 (.A(net12),
    .X(seg[3]));
 sky130_fd_sc_hd__buf_2 output13 (.A(net13),
    .X(seg[4]));
 sky130_fd_sc_hd__buf_2 output14 (.A(net14),
    .X(seg[5]));
 sky130_fd_sc_hd__buf_2 output15 (.A(net15),
    .X(seg[6]));
 sky130_fd_sc_hd__buf_2 output4 (.A(net4),
    .X(carry));
 sky130_fd_sc_hd__buf_2 output5 (.A(net5),
    .X(digit[0]));
 sky130_fd_sc_hd__buf_2 output6 (.A(net6),
    .X(digit[1]));
 sky130_fd_sc_hd__buf_2 output7 (.A(net7),
    .X(digit[2]));
 sky130_fd_sc_hd__buf_2 output8 (.A(net8),
    .X(digit[3]));
 sky130_fd_sc_hd__buf_2 output9 (.A(net9),
    .X(seg[0]));
endmodule
