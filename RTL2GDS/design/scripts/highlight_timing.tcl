# highlight_timing.tcl
#
# This procedure automates highlighting a timing path by:
# 1. Clearing the view
# 2. Dimming the background
# 3. Reading a binary timing report and highlighting a specific path.
#

proc highlight_path { path_num } {
  # Define the name of the binary timing report file.
  # This file must be in the directory where Innovus was launched.
  set rpt_file "top.btarpt"

  # Check if the binary report file exists before trying to use it.
  if { ![file exists $rpt_file] } {
    puts "ERROR: Binary timing report file '$rpt_file' not found."
    return
  }

  # --- Automation Sequence ---

  # 1. Clear any previous highlights and selections for a clean view
  gui_clear_highlight
  gui_deselect -all

  # 2. Dim the background to make the highlight stand out
  gui_dim_foreground -light_level dark

  # 3. Read the binary report and highlight the specified path in one command
  #    (This uses the exact syntax you confirmed was working)
  gui_gtd_highlight_timing_report -in_file $rpt_file -path $path_num

  puts "Highlighted timing path #$path_num from file '$rpt_file'"
}