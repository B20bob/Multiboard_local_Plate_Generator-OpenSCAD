/* Multiboard Local Generator v1.3.0
   Updated to utilize 2x2 core blocks instead of 1x1.
*/

// [Board Dimensions]
// Total width in holes (Must be an even number)
width_holes = 8; // [2:2:30]

// Total height in holes (Must be an even number)
height_holes = 8; // [2:2:30]

// [Edge Configuration]
// Select the boundary style for the board
board_type = "full_flat"; // ["base", "full_flat", "top", "bottom", "left", "right", "corner_tl", "corner_tr", "corner_bl", "corner_br"]

// [Advanced / Hidden]
hole_pitch = 25.0; 
block_pitch = 50.0; // A 2x2 block covers 50mm x 50mm
max_bed_size = 256.0; 

// --- System Logic ---

// Calculate how many 2x2 blocks we need. floor() handles accidental odd number inputs.
blocks_x = floor(width_holes / 2);
blocks_y = floor(height_holes / 2);

// Boundary flags based on user selection
flat_top = (board_type == "full_flat" || board_type == "top" || board_type == "corner_tl" || board_type == "corner_tr");
flat_bottom = (board_type == "full_flat" || board_type == "bottom" || board_type == "corner_bl" || board_type == "corner_br");
flat_left = (board_type == "full_flat" || board_type == "left" || board_type == "corner_tl" || board_type == "corner_bl");
flat_right = (board_type == "full_flat" || board_type == "right" || board_type == "corner_tr" || board_type == "corner_br");

// Sanity checks
actual_width_mm = blocks_x * block_pitch;
actual_height_mm = blocks_y * block_pitch;

if (width_holes % 2 != 0 || height_holes % 2 != 0) {
    echo("⚠️ WARNING: Odd number of holes requested. Rounding down to nearest even number to fit 2x2 blocks.");
}

if (actual_width_mm > max_bed_size || actual_height_mm > max_bed_size) {
    echo(str("⚠️ WARNING: Generated board (", actual_width_mm, "mm x ", actual_height_mm, "mm) exceeds the 256mm build volume."));
} else {
    echo(str("✅ Building a ", actual_width_mm/25, "x", actual_height_mm/25, " hole '", board_type, "' board."));
}

// --- Generation Module ---

module generate_multiboard() {
    union() {
        for (x = [0 : blocks_x - 1]) {
            for (y = [0 : blocks_y - 1]) {
                
                // 1. Identify boundary blocks
                is_top = (y == blocks_y - 1) && flat_top;
                is_bottom = (y == 0) && flat_bottom;
                is_left = (x == 0) && flat_left;
                is_right = (x == blocks_x - 1) && flat_right;
                
                // 2. Select the appropriate 2x2 STL file
                file = 
                    (is_top && is_left) ? "2x2_corner_tl.stl" :
                    (is_top && is_right) ? "2x2_corner_tr.stl" :
                    (is_bottom && is_left) ? "2x2_corner_bl.stl" :
                    (is_bottom && is_right) ? "2x2_corner_br.stl" :
                    is_top ? "2x2_top.stl" :
                    is_bottom ? "2x2_bottom.stl" :
                    is_left ? "2x2_left.stl" :
                    is_right ? "2x2_right.stl" :
                    "2x2_center.stl";
                
                // 3. Translate by 50mm steps and import
                translate([x * block_pitch, y * block_pitch, 0])
                    import(file);
            }
        }
    }
}

// Execute
generate_multiboard();