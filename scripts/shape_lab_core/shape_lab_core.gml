/// @description Core helpers for the procedural shape lab.

function shape_create_grid(_width, _height) {
    var _cells = array_create(_height);
    var _tones = array_create(_height);

    for (var _y = 0; _y < _height; _y++) {
        _cells[_y] = array_create(_width, false);
        _tones[_y] = array_create(_width, 0);
    }

    return {
        width: _width,
        height: _height,
        cells: _cells,
        tones: _tones
    };
}

function shape_clone_grid(_grid) {
    var _copy = shape_create_grid(_grid.width, _grid.height);

    for (var _y = 0; _y < _grid.height; _y++) {
        var _cell_row = _grid.cells[_y];
        var _tone_row = _grid.tones[_y];
        for (var _x = 0; _x < _grid.width; _x++) {
            _copy.cells[_y][_x] = _cell_row[_x];
            _copy.tones[_y][_x] = _tone_row[_x];
        }
    }

    return _copy;
}

function shape_clear(_grid) {
    for (var _y = 0; _y < _grid.height; _y++) {
        var _cell_row = _grid.cells[_y];
        var _tone_row = _grid.tones[_y];
        for (var _x = 0; _x < _grid.width; _x++) {
            _cell_row[_x] = false;
            _tone_row[_x] = 0;
        }
        _grid.cells[_y] = _cell_row;
        _grid.tones[_y] = _tone_row;
    }
}

function shape_in_bounds(_grid, _x, _y) {
    return _x >= 0 && _x < _grid.width && _y >= 0 && _y < _grid.height;
}

function shape_get_cell(_grid, _x, _y) {
    if (!shape_in_bounds(_grid, _x, _y)) return false;
    return _grid.cells[_y][_x];
}

function shape_get_tone(_grid, _x, _y) {
    if (!shape_in_bounds(_grid, _x, _y)) return 0;
    return _grid.tones[_y][_x];
}

function shape_set_cell(_grid, _x, _y, _active, _tone) {
    if (!shape_in_bounds(_grid, _x, _y)) return;

    if (is_undefined(_tone)) {
        _tone = _active ? irandom_range(180, 255) : 0;
    }

    var _cell_row = _grid.cells[_y];
    var _tone_row = _grid.tones[_y];
    _cell_row[_x] = _active;
    _tone_row[_x] = _active ? _tone : 0;
    _grid.cells[_y] = _cell_row;
    _grid.tones[_y] = _tone_row;
}

function shape_randomize_tones(_grid, _minimum, _maximum) {
    for (var _y = 0; _y < _grid.height; _y++) {
        var _cell_row = _grid.cells[_y];
        var _tone_row = _grid.tones[_y];
        for (var _x = 0; _x < _grid.width; _x++) {
            if (_cell_row[_x]) {
                _tone_row[_x] = irandom_range(_minimum, _maximum);
            }
        }
        _grid.tones[_y] = _tone_row;
    }
}

function shape_count_neighbors(_grid, _x, _y) {
    var _count = 0;

    for (var _oy = -1; _oy <= 1; _oy++) {
        for (var _ox = -1; _ox <= 1; _ox++) {
            if (_ox == 0 && _oy == 0) continue;
            if (shape_get_cell(_grid, _x + _ox, _y + _oy)) _count += 1;
        }
    }

    return _count;
}

function shape_count_cardinal_neighbors(_grid, _x, _y) {
    var _count = 0;
    if (shape_get_cell(_grid, _x - 1, _y)) _count += 1;
    if (shape_get_cell(_grid, _x + 1, _y)) _count += 1;
    if (shape_get_cell(_grid, _x, _y - 1)) _count += 1;
    if (shape_get_cell(_grid, _x, _y + 1)) _count += 1;
    return _count;
}

function shape_count_active_cells(_grid) {
    var _count = 0;

    for (var _y = 0; _y < _grid.height; _y++) {
        var _row = _grid.cells[_y];
        for (var _x = 0; _x < _grid.width; _x++) {
            if (_row[_x]) _count += 1;
        }
    }

    return _count;
}

function shape_collect_edge_cells(_grid) {
    var _points = [];

    for (var _y = 0; _y < _grid.height; _y++) {
        for (var _x = 0; _x < _grid.width; _x++) {
            if (!shape_get_cell(_grid, _x, _y)) continue;

            var _neighbors = shape_count_neighbors(_grid, _x, _y);
            if (_neighbors < 8) {
                array_push(_points, { x: _x, y: _y });
            }
        }
    }

    return _points;
}

function shape_apply_symmetry(_grid, _mode) {
    if (_mode == "none") return;

    if (_mode == "horizontal") {
        for (var _y = 0; _y < _grid.height; _y++) {
            for (var _x = 0; _x < ceil(_grid.width * 0.5); _x++) {
                var _mirror_x = (_grid.width - 1) - _x;
                var _active = shape_get_cell(_grid, _x, _y) || shape_get_cell(_grid, _mirror_x, _y);
                var _tone = max(shape_get_tone(_grid, _x, _y), shape_get_tone(_grid, _mirror_x, _y));
                shape_set_cell(_grid, _x, _y, _active, _tone);
                shape_set_cell(_grid, _mirror_x, _y, _active, _tone);
            }
        }
    }

    if (_mode == "vertical") {
        for (var _x2 = 0; _x2 < _grid.width; _x2++) {
            for (var _y2 = 0; _y2 < ceil(_grid.height * 0.5); _y2++) {
                var _mirror_y = (_grid.height - 1) - _y2;
                var _active2 = shape_get_cell(_grid, _x2, _y2) || shape_get_cell(_grid, _x2, _mirror_y);
                var _tone2 = max(shape_get_tone(_grid, _x2, _y2), shape_get_tone(_grid, _x2, _mirror_y));
                shape_set_cell(_grid, _x2, _y2, _active2, _tone2);
                shape_set_cell(_grid, _x2, _mirror_y, _active2, _tone2);
            }
        }
    }
}

function shape_stamp_disk(_grid, _cx, _cy, _radius, _active) {
    var _radius_sq = _radius * _radius;

    for (var _y = floor(_cy - _radius); _y <= ceil(_cy + _radius); _y++) {
        for (var _x = floor(_cx - _radius); _x <= ceil(_cx + _radius); _x++) {
            var _dx = _x - _cx;
            var _dy = _y - _cy;
            if ((_dx * _dx) + (_dy * _dy) <= _radius_sq) {
                shape_set_cell(_grid, _x, _y, _active);
            }
        }
    }
}

function shape_draw_line(_grid, _x1, _y1, _x2, _y2, _thickness) {
    var _dx = abs(_x2 - _x1);
    var _sx = (_x1 < _x2) ? 1 : -1;
    var _dy = -abs(_y2 - _y1);
    var _sy = (_y1 < _y2) ? 1 : -1;
    var _error = _dx + _dy;
    var _x = _x1;
    var _y = _y1;

    while (true) {
        shape_stamp_disk(_grid, _x, _y, _thickness, true);
        if (_x == _x2 && _y == _y2) break;

        var _error_twice = _error * 2;
        if (_error_twice >= _dy) {
            _error += _dy;
            _x += _sx;
        }
        if (_error_twice <= _dx) {
            _error += _dx;
            _y += _sy;
        }
    }
}

function shape_generate_circle_blob(_grid) {
    var _cx = (_grid.width - 1) * 0.5 + irandom_range(-2, 2);
    var _cy = (_grid.height - 1) * 0.5 + irandom_range(-2, 2);
    var _radius_x = irandom_range(floor(_grid.width * 0.18), floor(_grid.width * 0.32));
    var _radius_y = irandom_range(floor(_grid.height * 0.18), floor(_grid.height * 0.32));

    for (var _y = 0; _y < _grid.height; _y++) {
        for (var _x = 0; _x < _grid.width; _x++) {
            var _dx = (_x - _cx) / max(1, _radius_x);
            var _dy = (_y - _cy) / max(1, _radius_y);
            var _dist = (_dx * _dx) + (_dy * _dy);
            if (_dist <= 1.0 + random_range(-0.08, 0.08)) {
                shape_set_cell(_grid, _x, _y, true);
            }
        }
    }
}

function shape_generate_rectangle(_grid) {
    var _w = irandom_range(floor(_grid.width * 0.35), floor(_grid.width * 0.65));
    var _h = irandom_range(floor(_grid.height * 0.35), floor(_grid.height * 0.65));
    var _x1 = floor((_grid.width - _w) * 0.5) + irandom_range(-2, 2);
    var _y1 = floor((_grid.height - _h) * 0.5) + irandom_range(-2, 2);
    var _x2 = _x1 + _w - 1;
    var _y2 = _y1 + _h - 1;
    var _cut = irandom_range(0, 2);

    for (var _y = _y1; _y <= _y2; _y++) {
        for (var _x = _x1; _x <= _x2; _x++) {
            if (_cut > 0) {
                var _corner_trim = 0;
                if (_x - _x1 < _cut && _y - _y1 < _cut) _corner_trim = 1;
                if (_x2 - _x < _cut && _y - _y1 < _cut) _corner_trim = 1;
                if (_x - _x1 < _cut && _y2 - _y < _cut) _corner_trim = 1;
                if (_x2 - _x < _cut && _y2 - _y < _cut) _corner_trim = 1;
                if (_corner_trim) continue;
            }

            shape_set_cell(_grid, _x, _y, true);
        }
    }
}

function shape_generate_triangle(_grid) {
    var _apex_x = floor(_grid.width * 0.5) + irandom_range(-2, 2);
    var _apex_y = irandom_range(4, 8);
    var _base_y = _grid.height - irandom_range(5, 8);
    var _half_base = irandom_range(floor(_grid.width * 0.18), floor(_grid.width * 0.34));

    for (var _y = _apex_y; _y <= _base_y; _y++) {
        var _t = (_y - _apex_y) / max(1, _base_y - _apex_y);
        var _span = round(lerp(1, _half_base, _t));
        for (var _x = _apex_x - _span; _x <= _apex_x + _span; _x++) {
            shape_set_cell(_grid, _x, _y, true);
        }
    }
}

function shape_generate_diamond(_grid) {
    var _cx = floor(_grid.width * 0.5) + irandom_range(-1, 1);
    var _cy = floor(_grid.height * 0.5) + irandom_range(-1, 1);
    var _radius = irandom_range(floor(_grid.width * 0.2), floor(_grid.width * 0.33));

    for (var _y = 0; _y < _grid.height; _y++) {
        for (var _x = 0; _x < _grid.width; _x++) {
            var _dist = abs(_x - _cx) + abs(_y - _cy);
            if (_dist <= _radius) {
                shape_set_cell(_grid, _x, _y, true);
            }
        }
    }
}

function shape_generate_cross(_grid) {
    var _cx = floor(_grid.width * 0.5);
    var _cy = floor(_grid.height * 0.5);
    var _bar = irandom_range(2, 4);
    var _length = irandom_range(floor(_grid.width * 0.25), floor(_grid.width * 0.38));

    for (var _y = _cy - _length; _y <= _cy + _length; _y++) {
        for (var _x = _cx - _bar; _x <= _cx + _bar; _x++) {
            shape_set_cell(_grid, _x, _y, true);
        }
    }

    for (var _x2 = _cx - _length; _x2 <= _cx + _length; _x2++) {
        for (var _y2 = _cy - _bar; _y2 <= _cy + _bar; _y2++) {
            shape_set_cell(_grid, _x2, _y2, true);
        }
    }
}

function shape_generate_ring(_grid) {
    var _cx = (_grid.width - 1) * 0.5;
    var _cy = (_grid.height - 1) * 0.5;
    var _outer = irandom_range(floor(_grid.width * 0.24), floor(_grid.width * 0.34));
    var _inner = max(2, _outer - irandom_range(2, 5));

    for (var _y = 0; _y < _grid.height; _y++) {
        for (var _x = 0; _x < _grid.width; _x++) {
            var _dx = _x - _cx;
            var _dy = _y - _cy;
            var _dist = sqrt((_dx * _dx) + (_dy * _dy));
            if (_dist <= _outer && _dist >= _inner) {
                shape_set_cell(_grid, _x, _y, true);
            }
        }
    }
}

function shape_generate_line_burst(_grid) {
    var _cx = floor(_grid.width * 0.5);
    var _cy = floor(_grid.height * 0.5);
    var _rays = irandom_range(4, 8);
    var _thickness = irandom_range(1, 2);
    shape_stamp_disk(_grid, _cx, _cy, irandom_range(2, 4), true);

    for (var _i = 0; _i < _rays; _i++) {
        var _angle = ((pi * 2) * _i / _rays) + random_range(-0.25, 0.25);
        var _length = irandom_range(floor(_grid.width * 0.18), floor(_grid.width * 0.35));
        var _x2 = _cx + round(lengthdir_x(_length, radtodeg(_angle)));
        var _y2 = _cy + round(lengthdir_y(_length, radtodeg(_angle)));
        shape_draw_line(_grid, _cx, _cy, _x2, _y2, _thickness);
    }
}

function shape_generate_symmetric_seed(_grid) {
    var _half_width = ceil(_grid.width * 0.5);
    var _center_y = floor(_grid.height * 0.5);
    var _clusters = irandom_range(3, 6);

    for (var _i = 0; _i < _clusters; _i++) {
        var _x = irandom_range(3, max(3, _half_width - 3));
        var _y = _center_y + irandom_range(-8, 8);
        var _radius = irandom_range(1, 3);
        shape_stamp_disk(_grid, _x, _y, _radius, true);
    }

    for (var _x2 = 2; _x2 < _half_width; _x2++) {
        for (var _y2 = 2; _y2 < _grid.height - 2; _y2++) {
            if (irandom(100) < 10 && shape_count_neighbors(_grid, _x2, _y2) >= 2) {
                shape_set_cell(_grid, _x2, _y2, true);
            }
        }
    }

    shape_apply_symmetry(_grid, choose("horizontal", "vertical"));
}

function shape_generate_family(_family, _width, _height, _symmetry_mode) {
    var _grid = shape_create_grid(_width, _height);

    switch (_family) {
        case "circle_blob": shape_generate_circle_blob(_grid); break;
        case "rectangle": shape_generate_rectangle(_grid); break;
        case "triangle": shape_generate_triangle(_grid); break;
        case "diamond": shape_generate_diamond(_grid); break;
        case "cross": shape_generate_cross(_grid); break;
        case "ring": shape_generate_ring(_grid); break;
        case "line_burst": shape_generate_line_burst(_grid); break;
        case "symmetric_seed": shape_generate_symmetric_seed(_grid); break;
        default: shape_generate_circle_blob(_grid); break;
    }

    shape_randomize_tones(_grid, 170, 255);

    if (_symmetry_mode != "none" && _family != "symmetric_seed") {
        if (irandom(100) < 60) shape_apply_symmetry(_grid, _symmetry_mode);
    }

    return _grid;
}

function shape_mutate_grow(_grid) {
    var _next = shape_clone_grid(_grid);

    for (var _y = 0; _y < _grid.height; _y++) {
        for (var _x = 0; _x < _grid.width; _x++) {
            if (shape_get_cell(_grid, _x, _y)) continue;

            var _neighbors = shape_count_neighbors(_grid, _x, _y);
            if (_neighbors >= 2 && irandom(100) < (_neighbors * 11)) {
                shape_set_cell(_next, _x, _y, true);
            }
        }
    }

    return _next;
}

function shape_mutate_erode(_grid) {
    var _next = shape_clone_grid(_grid);

    for (var _y = 0; _y < _grid.height; _y++) {
        for (var _x = 0; _x < _grid.width; _x++) {
            if (!shape_get_cell(_grid, _x, _y)) continue;

            var _neighbors = shape_count_neighbors(_grid, _x, _y);
            if (_neighbors <= 2 && irandom(100) < 80) {
                shape_set_cell(_next, _x, _y, false);
            }
        }
    }

    return _next;
}

function shape_mutate_smooth(_grid) {
    var _next = shape_clone_grid(_grid);

    for (var _y = 0; _y < _grid.height; _y++) {
        for (var _x = 0; _x < _grid.width; _x++) {
            var _neighbors = shape_count_neighbors(_grid, _x, _y);
            if (shape_get_cell(_grid, _x, _y)) {
                if (_neighbors <= 1) shape_set_cell(_next, _x, _y, false);
                else if (_neighbors >= 6 && irandom(100) < 40) shape_set_cell(_next, _x, _y, true, irandom_range(210, 255));
            } else if (_neighbors >= 5) {
                shape_set_cell(_next, _x, _y, true);
            }
        }
    }

    return _next;
}

function shape_mutate_remove_isolated(_grid) {
    var _next = shape_clone_grid(_grid);

    for (var _y = 0; _y < _grid.height; _y++) {
        for (var _x = 0; _x < _grid.width; _x++) {
            if (!shape_get_cell(_grid, _x, _y)) continue;
            if (shape_count_neighbors(_grid, _x, _y) <= 1) {
                shape_set_cell(_next, _x, _y, false);
            }
        }
    }

    return _next;
}

function shape_mutate_punch_hole(_grid) {
    var _next = shape_clone_grid(_grid);
    var _center_x = floor(_grid.width * 0.5) + irandom_range(-3, 3);
    var _center_y = floor(_grid.height * 0.5) + irandom_range(-3, 3);
    var _radius = irandom_range(1, 3);
    shape_stamp_disk(_next, _center_x, _center_y, _radius, false);
    return _next;
}

function shape_mutate_fill_holes(_grid) {
    var _next = shape_clone_grid(_grid);

    for (var _y = 1; _y < _grid.height - 1; _y++) {
        for (var _x = 1; _x < _grid.width - 1; _x++) {
            if (shape_get_cell(_grid, _x, _y)) continue;
            if (shape_count_neighbors(_grid, _x, _y) >= 6) {
                shape_set_cell(_next, _x, _y, true);
            }
        }
    }

    return _next;
}

function shape_mutate_add_protrusion(_grid) {
    var _next = shape_clone_grid(_grid);
    var _edges = shape_collect_edge_cells(_grid);
    if (array_length(_edges) <= 0) return _next;

    var _origin = _edges[irandom(array_length(_edges) - 1)];
    var _dir_x = sign(_origin.x - ((_grid.width - 1) * 0.5));
    var _dir_y = sign(_origin.y - ((_grid.height - 1) * 0.5));

    if (_dir_x == 0) _dir_x = choose(-1, 1);
    if (_dir_y == 0) _dir_y = choose(-1, 1);

    var _length = irandom_range(2, 6);
    var _thickness = irandom_range(1, 2);
    var _end_x = _origin.x + (_dir_x * _length) + irandom_range(-1, 1);
    var _end_y = _origin.y + (_dir_y * _length) + irandom_range(-1, 1);
    shape_draw_line(_next, _origin.x, _origin.y, _end_x, _end_y, _thickness);
    return _next;
}

function shape_mutate_thin(_grid) {
    var _next = shape_clone_grid(_grid);

    for (var _y = 0; _y < _grid.height; _y++) {
        for (var _x = 0; _x < _grid.width; _x++) {
            if (!shape_get_cell(_grid, _x, _y)) continue;

            var _neighbors = shape_count_cardinal_neighbors(_grid, _x, _y);
            if (_neighbors <= 1 && irandom(100) < 65) {
                shape_set_cell(_next, _x, _y, false);
            }
        }
    }

    return _next;
}

function shape_mutate_mirror_horizontal(_grid) {
    var _next = shape_clone_grid(_grid);
    shape_apply_symmetry(_next, "horizontal");
    return _next;
}

function shape_mutate_mirror_vertical(_grid) {
    var _next = shape_clone_grid(_grid);
    shape_apply_symmetry(_next, "vertical");
    return _next;
}

function shape_pick_random_mutation(_age_ratio, _symmetry_mode) {
    var _pool = [
        "grow",
        "grow",
        "smooth",
        "remove_isolated",
        "add_protrusion",
        "fill_holes",
        "erode",
        "thin",
        "punch_hole"
    ];

    if (_age_ratio > 0.35) {
        array_push(_pool, "erode");
        array_push(_pool, "punch_hole");
    }

    if (_age_ratio < 0.45) {
        array_push(_pool, "grow");
        array_push(_pool, "add_protrusion");
    }

    if (_symmetry_mode != "none") {
        if (_symmetry_mode == "horizontal") array_push(_pool, "mirror_horizontal");
        if (_symmetry_mode == "vertical") array_push(_pool, "mirror_vertical");
    }

    return _pool[irandom(array_length(_pool) - 1)];
}

function shape_apply_mutation(_grid, _mutation_name) {
    switch (_mutation_name) {
        case "grow": return shape_mutate_grow(_grid);
        case "erode": return shape_mutate_erode(_grid);
        case "smooth": return shape_mutate_smooth(_grid);
        case "add_protrusion": return shape_mutate_add_protrusion(_grid);
        case "remove_isolated": return shape_mutate_remove_isolated(_grid);
        case "punch_hole": return shape_mutate_punch_hole(_grid);
        case "fill_holes": return shape_mutate_fill_holes(_grid);
        case "thin": return shape_mutate_thin(_grid);
        case "mirror_horizontal": return shape_mutate_mirror_horizontal(_grid);
        case "mirror_vertical": return shape_mutate_mirror_vertical(_grid);
    }

    return shape_clone_grid(_grid);
}

function shape_drift_tones(_grid, _shift_min, _shift_max) {
    for (var _y = 0; _y < _grid.height; _y++) {
        var _cell_row = _grid.cells[_y];
        var _tone_row = _grid.tones[_y];
        for (var _x = 0; _x < _grid.width; _x++) {
            if (_cell_row[_x]) {
                _tone_row[_x] = clamp(_tone_row[_x] + irandom_range(_shift_min, _shift_max), 90, 255);
            }
        }
        _grid.tones[_y] = _tone_row;
    }
}

function shape_draw_grid(_grid, _start_x, _start_y, _cell_size, _background_color) {
    draw_set_color(_background_color);
    draw_rectangle(
        _start_x - 8,
        _start_y - 8,
        _start_x + (_grid.width * _cell_size) + 8,
        _start_y + (_grid.height * _cell_size) + 8,
        false
    );

    draw_set_color(make_color_rgb(28, 28, 38));
    draw_rectangle(
        _start_x - 8,
        _start_y - 8,
        _start_x + (_grid.width * _cell_size) + 8,
        _start_y + (_grid.height * _cell_size) + 8,
        true
    );

    for (var _y = 0; _y < _grid.height; _y++) {
        for (var _x = 0; _x < _grid.width; _x++) {
            var _draw_x = _start_x + (_x * _cell_size);
            var _draw_y = _start_y + (_y * _cell_size);

            draw_set_alpha(0.22);
            draw_set_color(make_color_rgb(20, 21, 27));
            draw_rectangle(_draw_x, _draw_y, _draw_x + _cell_size, _draw_y + _cell_size, false);

            if (shape_get_cell(_grid, _x, _y)) {
                var _tone = shape_get_tone(_grid, _x, _y);
                draw_set_alpha(1);
                draw_set_color(make_color_rgb(_tone, _tone, _tone));
                draw_rectangle(_draw_x + 1, _draw_y + 1, _draw_x + _cell_size - 1, _draw_y + _cell_size - 1, false);
            }
        }
    }

    draw_set_alpha(1);
}
