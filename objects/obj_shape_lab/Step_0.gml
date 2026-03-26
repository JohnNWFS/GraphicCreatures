/// @description Input and lifecycle for the shape lab.

if (keyboard_check_pressed(vk_space)) {
    generate_new_shape();
}

if (keyboard_check_pressed(ord("P"))) {
    paused = !paused;
}

if (keyboard_check_pressed(ord("D"))) {
    debug_overlay = !debug_overlay;
}

if (keyboard_check_pressed(ord("M"))) {
    apply_mutation_step(true);
}

if (keyboard_check_pressed(ord("R"))) {
    reset_to_seed();
}

if (keyboard_check_pressed(vk_left)) {
    manual_family_mode = true;
    generate_new_shape(-1);
}

if (keyboard_check_pressed(vk_right)) {
    manual_family_mode = true;
    generate_new_shape(1);
}

if (keyboard_check_pressed(ord("F"))) {
    manual_family_mode = false;
    generate_new_shape();
}

if (!paused) {
    age += 1;

    if (age mod mutation_interval == 0) {
        apply_mutation_step(false);
    }

    if (age >= lifetime) {
        generate_new_shape();
    }
}

active_cells = shape_count_active_cells(current_grid);
