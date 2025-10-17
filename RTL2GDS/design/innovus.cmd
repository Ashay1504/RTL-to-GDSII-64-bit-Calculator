#######################################################
#                                                     
#  Innovus Command Logging File                     
#  Created on Fri Oct 10 22:52:09 2025                
#                                                     
#######################################################

#@(#)CDS: Innovus v25.11-s102_1 (64bit) 08/27/2025 13:03 (Linux 4.18.0-305.el8.x86_64)
#@(#)CDS: NanoRoute 25.11-s102_1 NR250730-0928/25_11-UB (database version 18.20.674) {superthreading v2.20}
#@(#)CDS: AAE 25.11-s028 (64bit) 08/27/2025 (Linux 4.18.0-305.el8.x86_64)
#@(#)CDS: CTE 25.11-s034_1 () Aug 18 2025 08:55:47 ( )
#@(#)CDS: SYNTECH 25.11-s013_1 () Jul 30 2025 05:18:51 ( )
#@(#)CDS: CPE v25.11-s029
#@(#)CDS: IQuantus/TQuantus 24.1.0-s290 (64bit) Sun Jul 20 21:40:56 PDT 2025 (Linux 4.18.0-305.el8.x86_64)

pwd /nethome/user/Physical-Design-Onboarding-Project/RTL2GDS/design
read_db dbs/postroute.enc
gui_select -rect {638.86100 460.85300 702.94600 219.98000}
gui_select -rect {1909.52200 303.95400 2020.01500 659.73900}
gui_select -point {672.00900 642.06100}
gui_select -point {1600.14400 586.81400}
gui_select -point {1262.03700 494.00100}
gui_select -point {751.56300 524.93900}
gui_select -point {1465.34300 600.07300}
help place_instances
help *place*
help place_inst
create_placement_blockage
create_route_blockage
create_place_blockage
help @innovus 15> create_place_blockage
Usage: create_place_blockage [-help] [-pushdown] { { [ -polygon {{x1 y1} {x2 y2}...} | -rects {{lx1 ly1 ux1 uy1} {lx2 ly2 ux2 uy2}...} | -all_partitions | -all_macros ] [-inst <inst> | -hinst <hinst>] } [-name <string> | -use_prefix ] [{-type {hard soft partial macro_only}} [-density <integer>] [-exclude_flops ]] [-no_cut_by_core ] [-snap_to_site ] } [ {-inst <inst> | -hinst <hinst> | -all_partitions | -all_macros } [-cover ] [-inner_ring_by_side {<left> <bottom> <right> <top>} | -inner_ring_by_edge {<edge1> <edge2> ...}] [-outer_ring_by_side {<left> <bottom> <right> <top>} | -outer_ring_by_edge {<edge1> <edge2> ...}] ]
**ERROR: (IMPTCM-32):Wrong number of arguments specified for command "create_place_blockage".

@innovus 16> 
