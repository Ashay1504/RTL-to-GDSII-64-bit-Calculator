# Minimum site dimensions: 0.46 units in X direction, 4.14 units in Y direction
set sitesx 0.46  ;# Set the site width (X dimension) to 0.46
set sitesy 4.14  ;# Set the site height (Y dimension) to 4.14

# Print a message indicating the start of the floorplan script
puts "RUNNING FLOORPLAN.TCL"

# Set the snapping of the floorplan to align with block grid instances
set_db floorplan_snap_block_grid inst

# Create the core area of the floorplan
create_floorplan -core_size [expr {$sitesx*2100}] [expr {$sitesy*300}] 30 30 30 30

# Initialize core rows for placement within the floorplan
init_core_rows

# Retrieve and store the design's bounding box dimensions (dx and dy)
set dx [get_db designs .bbox.dx]  ;# Get the design's X dimension (width)
set dy [get_db designs .bbox.dy]  ;# Get the design's Y dimension (height)


# REQUIRED: Macro Placement
### START of FINAL COORDINATE PLACEMENT ###
# Final adjustment to sram_B's vertical position to provide more routing
# headroom at the top of the core, resolving final congestion DRCs.

# Place sram_A at the specified location.
place_inst top_lvl/sram_A {220.0 20.0} R0 -fixed

# Place sram_B, lowered by 30um to alleviate routing congestion at the top.
place_inst top_lvl/sram_B {220.0 650.416} R0 -fixed

# --- CRITICAL FIX ---
# Snap the manually placed macros to the nearest legal grid point.
# This must be done immediately after placement to resolve grid alignment errors.
snap_floorplan -all
### END of FINAL COORDINATE PLACEMENT ###


# REQUIRED: Macro Protection
### START of CORRECTED BLOCKAGE CODE ###
# Get a collection of all macro instances in the design.
set sram_insts [get_db insts -if {.base_cell.is_macro == true}]

# Use a standard 5um halo. This is large enough to prevent DRCs
# without being overly restrictive on the placer.
set HALO_SIZE 5.0 

foreach_in_collection sram $sram_insts {
    puts "Creating blockages for macro: [get_db $sram .name]"
    
    # Get the bounding box of the current macro.
    set bbox [get_db $sram .bbox]
    
    # Create a new, larger bounding box for the placement blockage by adding the halo.
    set halo_bbox [list [expr {[lindex $bbox 0] - $HALO_SIZE}] \
                        [expr {[lindex $bbox 1] - $HALO_SIZE}] \
                        [expr {[lindex $bbox 2] + $HALO_SIZE}] \
                        [expr {[lindex $bbox 3] + $HALO_SIZE}]]

    # Create a placement blockage to prevent standard cells from being placed too close.
    create_place_blockage -bbox $halo_bbox

    # Create a routing blockage over the macro itself on signal layers (met1-met4).
    # This prevents the router from running wires over the sensitive macro internals.
    # The -except_pg_nets flag is crucial as it still allows power (VDD/VSS) connections.
    create_route_blockage -bbox $bbox -layers {met1 met2 met3 met4} -except_pg_nets
}
### END of CORRECTED BLOCKAGE CODE ###


## Add Power Grid
source ./scripts/add_power.tcl

## Add Pins
source ./scripts/add_pins.tcl

# NOTE: The main snap_floorplan command was moved up to be after macro placement.

# Conditional block for optional macro placement and optimization (currently disabled)
if {0} {
  place_macro_detail
  set_db place_global_place_io_pins false
  set_db place_opt_run_global_place seed
  place_opt_design
}

# Print a message indicating the end of the floorplan script
puts "ENDING FLOORPLAN.TCL"