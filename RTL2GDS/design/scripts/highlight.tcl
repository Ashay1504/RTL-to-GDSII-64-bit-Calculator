# highlight.tcl (Stylus Version)
# Defines a procedure to highlight a specific instance (like an SRAM)

proc highlight_sram { sram_name } {
  # Clear any previous highlights
  gui_clear_highlight

  # Dim the background objects to the 'dark' level
  gui_dim_foreground -light_level dark

  # Highlight the specified instance
  gui_highlight $sram_name

  # Print a confirmation message to the console
  puts "Successfully highlighted instance: $sram_name"
}