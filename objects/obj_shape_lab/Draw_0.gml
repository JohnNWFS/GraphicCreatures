/// @description Draw the current procedural shape and debug overlay.

var _room_w = room_width;
var _room_h = room_height;

draw_clear(make_color_rgb(11, 13, 18));
draw_rectangle_color(0, 0, _room_w, _room_h,
    make_color_rgb(18, 22, 29),
    make_color_rgb(18, 22, 29),
    make_color_rgb(8, 10, 14),
    make_color_rgb(8, 10, 14),
    false
);

var _panel_margin = 32;
var _panel_top = 58;
var _panel_bottom = _room_h - 36;
var _panel_left = _panel_margin;
var _panel_right = _room_w - _panel_margin;

draw_set_color(make_color_rgb(28, 30, 40));
draw_rectangle(_panel_left, _panel_top, _panel_right, _panel_bottom, false);
draw_set_color(make_color_rgb(52, 58, 74));
draw_rectangle(_panel_left, _panel_top, _panel_right, _panel_bottom, true);

var _cell_size = min(display_scale, min(floor((_room_w - 340) / grid_width), floor((_room_h - 180) / grid_height)));
_cell_size = max(8, _cell_size);

var _grid_pixel_w = grid_width * _cell_size;
var _grid_pixel_h = grid_height * _cell_size;
var _grid_x = floor((_room_w - _grid_pixel_w) * 0.5);
var _grid_y = floor((_room_h - _grid_pixel_h) * 0.5) + 12;

draw_set_color(make_color_rgb(200, 204, 214));
draw_text(_panel_left, 20, "Graphic Creatures - Procedural Shape Lab");
draw_set_color(make_color_rgb(136, 145, 164));
draw_text(_panel_left, 38, "SPACE new shape  P pause  D debug  M mutate  LEFT/RIGHT family  R reset  F random families");

shape_draw_grid(current_grid, _grid_x, _grid_y, _cell_size, make_color_rgb(14, 16, 22));

if (debug_overlay) {
    var _debug_x = _panel_left + 12;
    var _debug_y = _panel_top + 12;
    var _line = 18;
    var _family_mode = manual_family_mode ? "manual" : "random";

    draw_set_color(make_color_rgb(216, 222, 235));
    draw_text(_debug_x, _debug_y, "Family: " + current_family_label);
    draw_text(_debug_x, _debug_y + _line, "Age: " + string(age) + " / " + string(lifetime));
    draw_text(_debug_x, _debug_y + (_line * 2), "Last mutation: " + current_mutation);
    draw_text(_debug_x, _debug_y + (_line * 3), "Active cells: " + string(active_cells));
    draw_text(_debug_x, _debug_y + (_line * 4), "Grid: " + string(grid_width) + " x " + string(grid_height));
    draw_text(_debug_x, _debug_y + (_line * 5), "Generation: " + string(generation_count));
    draw_text(_debug_x, _debug_y + (_line * 6), "Mutation interval: " + string(mutation_interval));
    draw_text(_debug_x, _debug_y + (_line * 7), "Symmetry: " + current_symmetry);
    draw_text(_debug_x, _debug_y + (_line * 8), "Family selection: " + _family_mode);
    draw_text(_debug_x, _debug_y + (_line * 9), "Paused: " + string(paused));

    draw_set_color(make_color_rgb(150, 162, 184));
    draw_text(_panel_right - 208, _panel_top + 12, "Recent mutations");

    for (var _i = 0; _i < array_length(mutation_history); _i++) {
        draw_text(_panel_right - 208, _panel_top + 32 + (_i * 18), string(_i + 1) + ". " + mutation_history[_i]);
    }
} else {
    draw_set_color(make_color_rgb(150, 162, 184));
    draw_text(_panel_left + 12, _panel_bottom - 24, "Press D to show debug overlay");
}
