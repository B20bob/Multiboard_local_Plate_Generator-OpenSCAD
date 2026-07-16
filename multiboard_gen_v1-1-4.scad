/* Multiboard Local Generator v1.4.0
   Features: Dynamic Greedy Tiling (Mixes 2x2 and 1x1 blocks for odd dimensions)
*/

// [Board Dimensions]
// Total width in holes
width_holes = 5; // [1:1:30]

// Total height in holes
height_holes = 5; // [1:1:30]

// [Edge Configuration]
board_type = "full_flat"; // ["base", "full_flat", "top", "bottom", "left", "right", "corner_tl", "corner_tr", "corner_bl", "corner_br"]

// [Advanced / Hidden]
hole_pitch = 25.0; 
block_pitch = 50.0; 

// Boundary flags based on user selection
flat_top = (board_type == "full_flat" || board_type == "top" || board_type == "corner_tl" || board_type == "corner_tr");
flat_bottom = (board_type == "full_flat" || board_type == "bottom" || board_type == "corner_bl" || board_type == "corner_br");
flat_left = (board_type == "full_flat" || board_type == "left" || board_type == "corner_tl" || board_type == "corner_bl");
flat_right = (board_type == "full_flat" || board_type == "right" || board_type == "corner_tr" || board_type == "corner_br");

// Calculate 2x2 grid bounds
blocks_x = floor(width_holes / 2);
blocks_y = floor(height_holes / 2);

echo(str("✅ Building a ", width_holes, "x", height_holes, " '", board_type, "' board."));

module generate_multiboard() {
    union() {
        // ---------------------------------------------------------
        // PHASE 1: Fill the bulk core with 2x2 blocks
        // ---------------------------------------------------------
        if (blocks_x > 0 && blocks_y > 0) {
            for (x = [0 : blocks_x - 1]) {
                for (y = [0 : blocks_y - 1]) {
                    
                    // Determine if this 2x2 block sits on the final boundary
                    is_top = (y == blocks_y - 1) && (height_holes % 2 == 0) && flat_top;
                    is_bottom = (y == 0) && flat_bottom;
                    is_left = (x == 0) && flat_left;
                    is_right = (x == blocks_x - 1) && (width_holes % 2 == 0) && flat_right;
                    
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
                    
                    translate([x * block_pitch, y * block_pitch, 0])
                        import(file);
                }
            }
        }

        // ---------------------------------------------------------
        // PHASE 2: Fill the Right Edge with 1x1 strips (If Width is Odd)
        // ---------------------------------------------------------
        if (width_holes % 2 != 0) {
            x_pos = width_holes - 1;
            for (y = [0 : height_holes - 1]) {
                
                is_top = (y == height_holes - 1) && flat_top;
                is_bottom = (y == 0) && flat_bottom;
                is_left = (x_pos == 0) && flat_left; // Only true if width is exactly 1
                is_right = flat_right;
                
                file = 
                    (is_top && is_left) ? "1x1_corner_tl.stl" :
                    (is_top && is_right) ? "1x1_corner_tr.stl" :
                    (is_bottom && is_left) ? "1x1_corner_bl.stl" :
                    (is_bottom && is_right) ? "1x1_corner_br.stl" :
                    is_top ? "1x1_top.stl" :
                    is_bottom ? "1x1_bottom.stl" :
                    is_left ? "1x1_left.stl" :
                    is_right ? "1x1_right.stl" :
                    "1x1_center.stl";
                
                translate([x_pos * hole_pitch, y * hole_pitch, 0])
                    import(file);
            }
        }

        // ---------------------------------------------------------
        // PHASE 3: Fill the Top Edge with 1x1 strips (If Height is Odd)
        // ---------------------------------------------------------
        if (height_holes % 2 != 0) {
            y_pos = height_holes - 1;
            // If width is also odd, the top-right corner was already handled by Phase 2.
            // We stop 1 hole short to prevent overlapping meshes.
            limit_x = (width_holes % 2 != 0) ? width_holes - 2 : width_holes - 1;
            
            if (limit_x >= 0) {
                for (x = [0 : limit_x]) {
                    
                    is_top = flat_top;
                    is_bottom = (y_pos == 0) && flat_bottom; // Only true if height is exactly 1
                    is_left = (x == 0) && flat_left;
                    is_right = (x == width_holes - 1) && flat_right; 
                    
                    file = 
                        (is_top && is_left) ? "1x1_corner_tl.stl" :
                        (is_top && is_right) ? "1x1_corner_tr.stl" :
                        (is_bottom && is_left) ? "1x1_corner_bl.stl" :
                        (is_bottom && is_right) ? "1x1_corner_br.stl" :
                        is_top ? "1x1_top.stl" :
                        is_bottom ? "1x1_bottom.stl" :
                        is_left ? "1x1_left.stl" :
                        is_right ? "1x1_right.stl" :
                        "1x1_center.stl";
                    
                    translate([x * hole_pitch, y_pos * hole_pitch, 0])
                        import(file);
                }
            }
        }
    }
}

// Execute
generate_multiboard();