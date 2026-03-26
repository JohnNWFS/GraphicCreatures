/// @description Shape lab controller bootstrap.

randomize();

family_names = [
    "circle_blob",
    "rectangle",
    "triangle",
    "diamond",
    "cross",
    "ring",
    "line_burst",
    "symmetric_seed"
];

family_labels = {
    circle_blob: "Circle / Blob",
    rectangle: "Rectangle",
    triangle: "Triangle",
    diamond: "Diamond",
    cross: "Cross",
    ring: "Ring",
    line_burst: "Line Burst",
    symmetric_seed: "Symmetric Seed"
};

symmetry_modes = ["none", "horizontal", "vertical"];

// Use a denser grid with smaller drawn cells so the forms feel finer.
grid_width = 49;
grid_height = 49;
display_scale = 9;
mutation_interval = 8;
debug_overlay = true;
paused = false;
manual_family_mode = false;
selected_family_index = 0;
generation_count = 0;
age = 0;
lifetime = 120;
current_family = "";
current_family_label = "";
current_symmetry = "none";
current_mutation = "boot";
active_cells = 0;
mutation_history = [];
current_grid = shape_create_grid(grid_width, grid_height);
seed_grid = shape_clone_grid(current_grid);

push_history = function(_entry) {
    var _next = [_entry];
    var _keep = min(array_length(mutation_history), 5);

    for (var _i = 0; _i < _keep; _i++) {
        array_push(_next, mutation_history[_i]);
    }

    mutation_history = _next;
};

pick_family_name = function(_direction) {
    if (manual_family_mode) {
        if (!is_undefined(_direction)) {
            selected_family_index += _direction;
            if (selected_family_index < 0) selected_family_index = array_length(family_names) - 1;
            if (selected_family_index >= array_length(family_names)) selected_family_index = 0;
        }
        return family_names[selected_family_index];
    }

    return family_names[irandom(array_length(family_names) - 1)];
};

reset_to_seed = function() {
    current_grid = shape_clone_grid(seed_grid);
    age = 0;
    current_mutation = "reset_seed";
    active_cells = shape_count_active_cells(current_grid);
    mutation_history = [];
    push_history("reset_seed");
};

generate_new_shape = function(_direction) {
    var _family = pick_family_name(_direction);

    current_family = _family;
    current_family_label = variable_struct_get(family_labels, _family);
    current_symmetry = symmetry_modes[irandom(array_length(symmetry_modes) - 1)];
    current_grid = shape_generate_family(current_family, grid_width, grid_height, current_symmetry);
    seed_grid = shape_clone_grid(current_grid);
    age = 0;
    lifetime = irandom_range(90, 220);
    mutation_interval = irandom_range(6, 12);
    generation_count += 1;
    current_mutation = "new_seed";
    active_cells = shape_count_active_cells(current_grid);
    mutation_history = [];
    push_history("new_seed");
};

apply_mutation_step = function(_manual) {
    var _age_ratio = age / max(1, lifetime);
    var _mutation = shape_pick_random_mutation(_age_ratio, current_symmetry);
    current_grid = shape_apply_mutation(current_grid, _mutation);

    if (current_symmetry != "none" && irandom(100) < 35) {
        shape_apply_symmetry(current_grid, current_symmetry);
    }

    shape_drift_tones(current_grid, -8, 8);
    current_mutation = _manual ? ("manual_" + _mutation) : _mutation;
    active_cells = shape_count_active_cells(current_grid);
    push_history(current_mutation);
};

generate_new_shape();
