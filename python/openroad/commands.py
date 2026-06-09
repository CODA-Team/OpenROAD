# SPDX-License-Identifier: BSD-3-Clause
# Copyright (c) 2026-2026, The OpenROAD Authors

import os
import json
import re
import fnmatch
from enum import Enum

try:
    from . import utl
except ImportError:
    import utl

__all__ = [
    "add_label",
    "add_worker_address",
    "analyze_power_grid",
    "all_clocks",
    "all_outputs",
    "all_pins_placed",
    "add_global_connection",
    "add_to_physical_cluster",
    "assign_ground_net",
    "assign_ndr",
    "assign_io_bump",
    "assign_power_net",
    "balance_row_usage",
    "block_macro_channels",
    "buffer_ports",
    "check_antennas",
    "check_3dblox",
    "check_axioms",
    "check_ip",
    "check_placement",
    "check_power_grid",
    "clock_tree_synthesis",
    "clock_gating",
    "cluster_flops",
    "configure_cts_characterization",
    "connect_by_abutment",
    "connect_pin",
    "adjust_rc",
    "add_pdn_connect",
    "add_pdn_ring",
    "add_pdn_stripe",
    "add_sroute_connect",
    "all_inputs",
    "bench_verilog",
    "bench_read_spef",
    "bench_wires",
    "bench_wires_gen",
    "clear_global_connect",
    "create_blockage",
    "create_child_physical_clusters",
    "create_clock",
    "create_generated_clock",
    "create_logic_port",
    "create_menu_item",
    "create_ndr",
    "create_obstruction",
    "create_physical_cluster",
    "create_power_domain",
    "create_power_switch",
    "create_toolbar_button",
    "create_voltage_domain",
    "create_voltage_area",
    "clear_highlights",
    "clear_selections",
    "current_design",
    "current_design_handle",
    "current_instance",
    "define_clock_layer_range",
    "define_corners",
    "define_pdn_grid",
    "define_process_corner",
    "define_power_switch_cell",
    "define_rcx_corners",
    "define_scene",
    "density_fill",
    "define_layer_range",
    "design_is_routed",
    "delete_clock",
    "delete_instance",
    "delete_from_list",
    "delete_generated_clock",
    "delete_net",
    "delete_physical_cluster",
    "delete_voltage_domain",
    "disconnect_pin",
    "display_timing_cone",
    "detailed_route",
    "detailed_route_debug",
    "detailed_placement",
    "diff_spef",
    "draw_route_segments",
    "execute_dft_plan",
    "estimate_parasitics",
    "estimate_path_resistance",
    "evaluate_hypergraph_solution",
    "evaluate_part_design_solution",
    "example_instance",
    "exclude_io_pin_region",
    "extract_parasitics",
    "fit",
    "set_placement_padding",
    "filler_placement",
    "focus_net",
    "global_route",
    "global_connect",
    "global_route_debug",
    "global_placement_debug",
    "group_path",
    "generate_ram",
    "generate_ram_netlist",
    "gen_rcx_model",
    "gen_solver_patterns",
    "get_cells",
    "get_fanin",
    "get_fanout",
    "get_clocks",
    "get_lib_cell",
    "get_lib_cells",
    "get_lib_pin",
    "get_lib_pins",
    "get_lib",
    "get_libs",
    "get_hier_module",
    "get_modes",
    "get_model_corners",
    "get_full_name",
    "get_global_placement_uniform_density",
    "get_name",
    "get_net",
    "get_nets",
    "get_pin",
    "get_pins",
    "get_port",
    "get_ports",
    "get_property",
    "get_scenes",
    "hide_widget",
    "get_timing_edges",
    "clear_io_pin_constraints",
    "cut_rows",
    "define_pin_shape_pattern",
    "global_placement",
    "improve_placement",
    "initialize_floorplan",
    "init_rcx_model",
    "insert_buffer",
    "insert_decap",
    "insert_tiecells",
    "log_begin",
    "log_end",
    "make_fake_io_site",
    "make_instance",
    "make_io_bump_array",
    "make_io_sites",
    "make_net",
    "make_port",
    "make_rows",
    "make_tracks",
    "man",
    "map_power_switch",
    "optimize_mirroring",
    "pin_access",
    "place_inst",
    "place_macro",
    "place_endcaps",
    "place_bondpad",
    "place_corners",
    "place_io_fill",
    "place_io_terminals",
    "place_pad",
    "place_pads",
    "place_pin",
    "place_pins",
    "placement_cluster",
    "place_tapcells",
    "remove_buffers",
    "remove_fillers",
    "remove_from_physical_cluster",
    "restore_display_controls",
    "repair_antennas",
    "repair_clock_nets",
    "repair_clock_inverters",
    "repair_design",
    "repair_pdn_vias",
    "repair_tie_fanout",
    "repair_timing",
    "rdl_route",
    "restructure",
    "remove_io_bump",
    "remove_io_bump_array",
    "remove_io_rows",
    "resynth",
    "resynth_annealing",
    "resynth_genetic",
    "replace_arith_modules",
    "replace_cell",
    "replace_hier_module",
    "reset_cts_config",
    "reset_opt_config",
    "rtl_macro_placer",
    "run_load_balancer",
    "run_worker",
    "report_clock_skew_metric",
    "report_cts",
    "report_cts_config",
    "report_dft_config",
    "report_dft_plan",
    "report_cell_usage",
    "report_design_area",
    "report_design_area_metrics",
    "report_erc_metrics",
    "net_rc_layer_rows",
    "net_rc_stack_header",
    "net_wire_rc",
    "timing_erc_summary",
    "timing_report_scalar_summary",
    "report_clock_min_period_text",
    "report_clock_skew_text",
    "report_checks_text",
    "report_check_types_text",
    "report_fmax_metric",
    "report_floating_nets",
    "report_global_connect",
    "report_group",
    "report_layer_rc",
    "report_logic_depth_histogram",
    "report_long_wires",
    "report_arrival",
    "report_constant",
    "report_edges",
    "report_required",
    "report_slack",
    "report_slews",
    "report_wire_length",
    "report_buffers",
    "report_equiv_cells",
    "report_opt_config",
    "report_overdriven_nets",
    "report_object_full_names",
    "report_object_names",
    "report_physical_clusters",
    "report_power_metric",
    "report_power_text",
    "report_tns_text",
    "report_dont_touch",
    "report_dont_use",
    "report_tns_metric",
    "report_timing_histogram",
    "report_units_metric",
    "report_units",
    "report_voltage_domains",
    "report_wns_text",
    "report_worst_negative_slack_metric",
    "report_worst_slack_metric",
    "report_worst_slack_text",
    "save_image",
    "save_animated_gif",
    "save_clocktree_image",
    "save_display_controls",
    "save_histogram_image",
    "scan_opt",
    "scan_replace",
    "select",
    "select_clockviewer_clock",
    "select_marker_category",
    "set_case_analysis",
    "set_clock_groups",
    "set_clock_gating_check",
    "set_clock_sense",
    "set_clock_transition",
    "set_clock_uncertainty",
    "set_data_check",
    "set_display_controls",
    "set_dft_config",
    "set_dont_use",
    "set_dont_touch",
    "set_drive",
    "set_driving_cell",
    "set_false_path",
    "set_global_routing_layer_adjustment",
    "set_global_routing_random",
    "set_global_routing_region_adjustment",
    "set_cts_config",
    "set_cmd_units",
    "set_debug_level",
    "set_disable_inferred_clock_gating",
    "set_disable_timing",
    "set_hierarchy_separator",
    "set_heatmap",
    "set_input_delay",
    "set_input_transition",
    "set_io_pin_constraint",
    "set_load",
    "set_macro_extension",
    "set_macro_base_halo",
    "set_macro_guidance_region",
    "set_macro_halo",
    "set_nets_to_route",
    "set_opt_config",
    "set_pdnsim_inst_power",
    "set_pdnsim_net_voltage",
    "set_pdnsim_source_settings",
    "set_port_fanout_number",
    "set_voltage_domain",
    "set_pin_length",
    "set_pin_length_extension",
    "set_pin_thick_multiplier",
    "set_power_activity",
    "set_propagated_clock",
    "set_pvt",
    "set_mode",
    "set_routing_layers",
    "set_routing_alpha",
    "set_scene",
    "set_layer_rc",
    "set_domain_area",
    "set_domain_voltage",
    "set_isolation",
    "set_level_shifter",
    "set_level_shifter_cell",
    "set_level_shifter_strategy",
    "set_level_shifter_threshold",
    "set_logic_dc",
    "set_logic_one",
    "set_logic_zero",
    "set_assigned_check",
    "set_assigned_delay",
    "set_assigned_transition",
    "set_max_dynamic_power",
    "set_max_leakage_power",
    "set_fanout_load",
    "set_ideal_latency",
    "set_ideal_network",
    "set_ideal_transition",
    "set_max_area",
    "set_max_capacitance",
    "set_max_delay",
    "set_max_fanout",
    "set_max_time_borrow",
    "set_max_transition",
    "set_min_capacitance",
    "set_min_delay",
    "set_min_pulse_width",
    "set_multicycle_path",
    "set_output_delay",
    "set_resistance",
    "set_sense",
    "set_operating_conditions",
    "set_timing_derate",
    "set_voltage",
    "set_wire_rc",
    "set_wire_load_min_block_size",
    "set_wire_load_mode",
    "set_wire_load_model",
    "set_wire_load_selection_group",
    "show_widget",
    "show_worst_path",
    "set_units",
    "suppress_msg",
    "suppress_message",
    "set_simulated_annealing",
    "simulated_annealing_debug",
    "tee",
    "tapcell_ripup",
    "triton_part_design",
    "triton_part_hypergraph",
    "unset_dont_touch",
    "unset_dont_use",
    "unset_case_analysis",
    "unset_clock_groups",
    "unset_clock_latency",
    "unset_clock_transition",
    "unset_clock_uncertainty",
    "unset_data_check",
    "unset_disable_inferred_clock_gating",
    "unset_disable_timing",
    "unset_path_exceptions",
    "unset_input_delay",
    "unset_output_delay",
    "unset_power_activity",
    "unset_propagated_clock",
    "unset_timing_derate",
    "unsuppress_msg",
    "unsuppress_message",
    "use_interface_cell",
    "read_3dblox_bmap",
    "read_3dbv",
    "read_3dbx",
    "read_global_route_segments",
    "read_guides",
    "read_partitioning",
    "read_power_activities",
    "read_rcx_tables",
    "read_saif",
    "read_spef",
    "read_sta_spef",
    "read_upf",
    "read_vcd",
    "write_pin_placement",
    "write_abstract_lef",
    "write_3dbv",
    "write_3dbx",
    "write_cdl",
    "write_global_route_segments",
    "write_guides",
    "write_lef",
    "write_macro_placement",
    "write_artnet_spec",
    "write_pg_spice",
    "write_partition_verilog",
    "write_rcx_model",
    "write_rules",
    "write_spef",
    "write_gate_gnuplot",
    "write_gate_spice",
    "write_path_spice",
    "write_sdc",
    "write_timing_model",
    "write_upf",
    "write_verilog",
    "web_save_report",
    "web_server",
    "with_output_to_variable",
]


def detailed_placement(
    design,
    *,
    max_displacement=None,
    report_file_name="",
    suppress=False,
    incremental=False,
    use_negotiation=False,
    run_abacus=False,
):
    """Run detailed placement using direct Python/C++ APIs."""
    max_disp_x, max_disp_y = _placement_displacement(max_displacement)

    block = design.getBlock()
    if block is None:
        utl.error(utl.DPL, 102, "No design block found.")

    rows = block.getRows()
    if len(rows) == 0:
        utl.error(
            utl.DPL,
            102,
            "No rows defined in design. Use initialize_floorplan to add rows.",
        )

    site = rows[0].getSite()
    max_disp_x = int(design.micronToDBU(max_disp_x) / site.getWidth())
    max_disp_y = int(design.micronToDBU(max_disp_y) / site.getHeight())

    dpl = design.getOpendp()
    dpl.detailedPlacement(
        max_disp_x,
        max_disp_y,
        report_file_name,
        bool(incremental),
        bool(use_negotiation),
        bool(run_abacus),
    )
    if not suppress:
        dpl.reportLegalizationStats()


def set_placement_padding(
    design,
    *,
    global_=False,
    masters=None,
    instances=None,
    right=0,
    left=0,
):
    """Set detailed-placement padding using direct Python/C++ APIs."""
    left = _non_negative_int(left, "left")
    right = _non_negative_int(right, "right")

    dpl = design.getOpendp()
    target_count = int(bool(global_)) + int(masters is not None) + int(
        instances is not None
    )
    if target_count != 1:
        utl.error(
            utl.DPL,
            103,
            "set_placement_padding requires exactly one of global_, masters, or instances.",
        )

    if global_:
        dpl.setPaddingGlobal(left, right)
        return

    if masters is not None:
        for master in _get_masters(design, masters):
            dpl.setPadding(master, left, right)
        return

    for inst in _get_instances(design, instances):
        dpl.setPadding(inst, left, right)


def filler_placement(design, *, masters, prefix="FILLER_", verbose=False):
    """Place fillers using direct Python/C++ APIs."""
    filler_masters = _get_masters(design, masters)
    if len(filler_masters) == 0:
        utl.error(utl.DPL, 104, "filler_placement requires matching masters.")

    design.getOpendp().fillerPlacement(filler_masters, prefix, verbose)


def remove_fillers(design):
    """Remove placed filler cells using direct Python/C++ APIs."""
    _require_block(design, utl.DPL, 105)
    design.getOpendp().removeFillers()


def check_placement(design, *, verbose=False, report_file_name=""):
    """Check placement legality using direct Python/C++ APIs."""
    _require_block(design, utl.DPL, 103)
    design.getOpendp().checkPlacement(verbose, report_file_name)


def optimize_mirroring(design):
    """Optimize cell mirroring using direct Python/C++ APIs."""
    _require_block(design, utl.DPL, 104)
    design.getOpendp().optimizeMirroring()


def improve_placement(
    design,
    *,
    random_seed=1,
    max_displacement=None,
    enable_extra_dpl=None,
):
    """Run DPL improvement using direct Python/C++ APIs."""
    _require_block(design, utl.DPL, 342)
    max_disp_x, max_disp_y = _placement_displacement(max_displacement)
    dpl = design.getOpendp()
    if hasattr(dpl, "resetGlobalSwapParams"):
        dpl.resetGlobalSwapParams()
    if enable_extra_dpl is None:
        enable_extra_dpl = bool(os.environ.get("ENABLE_EXTRA_DPL"))
    if hasattr(dpl, "setExtraDplEnabled"):
        dpl.setExtraDplEnabled(bool(enable_extra_dpl))
    dpl.improvePlacement(int(random_seed), max_disp_x, max_disp_y)


def check_antennas(
    design,
    *,
    verbose=False,
    report_violating_nets=False,
    report_file=None,
    net=None,
):
    """Check antenna violations using direct Python/C++ APIs."""
    _require_block(design, utl.ANT, 3)
    checker = design.getAntennaChecker()
    if report_file is not None:
        checker.setReportFileName(report_file)
    if report_violating_nets:
        _warn(utl.ANT, 11, "report_violating_nets is deprecated.")

    db_net = None
    if net:
        db_net = _find_net(design, net, utl.ANT, 12)
    return checker.checkAntennas(db_net, _thread_count(), bool(verbose))


def report_dft_plan(design, *, verbose=False):
    """Report the DFT plan using a direct Python/C++ API."""
    _require_block(design, utl.DFT, 1)
    _openroad_symbol("report_dft_plan_py")(bool(verbose))


def scan_replace(design):
    """Run DFT scan replacement using a direct Python/C++ API."""
    _require_block(design, utl.DFT, 8)
    _openroad_symbol("scan_replace_py")()


def execute_dft_plan(design):
    """Execute the configured DFT plan using a direct Python/C++ API."""
    _require_block(design, utl.DFT, 9)
    _openroad_symbol("execute_dft_plan_py")()


def set_dft_config(
    design,
    *,
    max_length=None,
    max_chains=None,
    clock_mixing=None,
    scan_enable_name_pattern=None,
    scan_in_name_pattern=None,
    scan_out_name_pattern=None,
):
    """Set DFT configuration using direct Python/C++ APIs."""
    if max_length is not None:
        _is_positive_int(max_length, "max_length", utl.DFT, 10)
    if max_chains is not None:
        _is_positive_int(max_chains, "max_chains", utl.DFT, 11)
    _openroad_symbol("set_dft_config_py")(
        max_length is not None,
        int(max_length or 0),
        max_chains is not None,
        int(max_chains or 0),
        clock_mixing or "",
        scan_enable_name_pattern or "",
        scan_in_name_pattern or "",
        scan_out_name_pattern or "",
    )


def report_dft_config(design):
    """Report DFT configuration using a direct Python/C++ API."""
    _openroad_symbol("report_dft_config_py")()


def scan_opt(design):
    """Run DFT scan optimization using a direct Python/C++ API."""
    _require_block(design, utl.DFT, 13)
    _openroad_symbol("scan_opt_py")()


def run_worker(design, *, host=None, port=None, interactive=False, i=False):
    """Run a distributed worker using a direct Python/C++ API."""
    if host is None:
        utl.error(utl.DST, 2, "-host is required in run_worker cmd.")
    port = _dst_port(port, "run_worker", 3)
    _openroad_symbol("run_worker_py")(host, port, bool(interactive or i))


def run_load_balancer(design, *, host=None, port=None, workers_domain=""):
    """Run the distributed load balancer using a direct Python/C++ API."""
    if host is None:
        utl.error(utl.DST, 10, "-host is required in run_load_balancer cmd.")
    port = _dst_port(port, "run_load_balancer", 11)
    _openroad_symbol("run_load_balancer_py")(host, port, workers_domain or "")


def add_worker_address(design, *, host=None, port=None):
    """Register a distributed worker address using a direct Python/C++ API."""
    if host is None:
        utl.error(utl.DST, 16, "-host is required in add_worker_address cmd.")
    port = _dst_port(port, "add_worker_address", 17)
    _openroad_symbol("add_worker_address_py")(host, port)


def generate_ram_netlist(
    design,
    *,
    mask_size=None,
    word_size=None,
    num_words=None,
    column_mux_ratio=1,
    storage_cell="",
    tristate_cell="",
    inv_cell="",
    read_ports=1,
    tapcell="",
    max_tap_dist=None,
    write_behavioral_verilog="",
):
    """Generate RAM netlist/layout objects using direct Python/C++ APIs."""
    mask_size = _required_ram_int(mask_size, "mask_size", 1)
    word_size = _required_ram_int(word_size, "word_size", 2)
    if word_size % mask_size != 0:
        utl.error(
            utl.RAM,
            26,
            f"The -word_size ({word_size}) must be divisible by -mask_size ({mask_size}).",
        )
    num_words = _required_ram_int(num_words, "num_words", 27)

    max_tap_dist_dbu = 0
    if tapcell:
        if max_tap_dist is None:
            utl.error(utl.RAM, 21, "The -max_tap_dist argument must be specified with tapcell.")
        max_tap_dist_dbu = _microns_to_dbu(design, max_tap_dist)
    else:
        _warn(
            utl.RAM,
            22,
            "No tapcell is specified. The generated layout may not pass Design Rule Checks.",
        )

    _openroad_symbol("generate_ram_netlist_py")(
        int(mask_size),
        int(word_size),
        int(num_words),
        int(column_mux_ratio),
        storage_cell or "",
        tristate_cell or "",
        inv_cell or "",
        int(read_ports),
        tapcell or "",
        int(max_tap_dist_dbu),
        write_behavioral_verilog or "",
    )


def generate_ram(
    design,
    *,
    mask_size=None,
    word_size=None,
    num_words=None,
    column_mux_ratio=1,
    read_ports=1,
    storage_cell="",
    tristate_cell="",
    inv_cell="",
    power_pin=None,
    ground_pin=None,
    routing_layer=None,
    ver_layer=None,
    hor_layer=None,
    filler_cells=None,
    tapcell="",
    max_tap_dist=None,
    write_behavioral_verilog="",
):
    """Generate a placed/routed RAM using direct Python/C++ APIs."""
    if design.getBlock() is not None:
        utl.error(utl.RAM, 20, "A design is already loaded. Cannot generate RAM")

    generate_ram_netlist(
        design,
        mask_size=mask_size,
        word_size=word_size,
        num_words=num_words,
        column_mux_ratio=column_mux_ratio,
        storage_cell=storage_cell,
        tristate_cell=tristate_cell,
        inv_cell=inv_cell,
        read_ports=read_ports,
        tapcell=tapcell,
        max_tap_dist=max_tap_dist,
        write_behavioral_verilog=write_behavioral_verilog,
    )
    _openroad_symbol("design_created_py")()

    if not power_pin:
        utl.error(utl.RAM, 5, "The -power_pin argument must be specified.")
    if not ground_pin:
        utl.error(utl.RAM, 6, "The -ground_pin argument must be specified.")
    route_name, route_width = _ram_layer_pair(routing_layer, "routing_layer", 9, 12)
    ver_name, ver_width, ver_pitch = _ram_layer_triplet(ver_layer, "ver_layer", 13, 14)
    hor_name, hor_width, hor_pitch = _ram_layer_triplet(hor_layer, "hor_layer", 15, 17)
    if filler_cells is None:
        utl.error(utl.RAM, 18, "The -filler_cells argument must be specified.")

    _openroad_symbol("ram_pdngen_py")(
        power_pin,
        ground_pin,
        route_name,
        _microns_to_dbu(design, route_width),
        ver_name,
        _microns_to_dbu(design, ver_width),
        _microns_to_dbu(design, ver_pitch),
        hor_name,
        _microns_to_dbu(design, hor_width),
        _microns_to_dbu(design, hor_pitch),
    )
    make_tracks(design)
    _openroad_symbol("ram_pinplacer_py")(ver_name, hor_name)
    _openroad_symbol("ram_filler_py")(_split_values(filler_cells))
    _openroad_symbol("ram_routing_py")()


def set_voltage_domain(
    design,
    *,
    name=None,
    power=None,
    ground=None,
    region=None,
    secondary_power=None,
    switched_power=None,
):
    """Define a PDN voltage domain using direct Python/C++ APIs."""
    block = _require_block(design, utl.PDN, 1022)
    pdngen = design.getPdnGen()

    if power is None:
        utl.error(utl.PDN, 1001, "The -power argument is required.")
    power_net = block.findNet(power)
    if power_net is None:
        utl.error(utl.PDN, 1002, f"Unable to find power net: {power}")

    if ground is None:
        utl.error(utl.PDN, 1003, "The -ground argument is required.")
    ground_net = block.findNet(ground)
    if ground_net is None:
        utl.error(utl.PDN, 1004, f"Unable to find ground net: {ground}")

    region_obj = None
    domain_name = None
    if region is not None:
        region_obj = block.findRegion(region)
        if region_obj is None:
            utl.error(utl.PDN, 1005, f"Unable to find region: {region}")
        domain_name = _pdn_domain_name(name) if name is not None else region_obj.getName()

    secondary = []
    for net_name in _split_values(secondary_power):
        secondary_net = block.findNet(net_name)
        if secondary_net is None:
            utl.error(utl.PDN, 1006, f"Unable to find secondary power net: {net_name}")
        secondary.append(secondary_net)

    switched_power_net = None
    if switched_power is not None:
        switched_power_net = block.findNet(switched_power)
        if switched_power_net is None:
            switched_power_net = _odb_module().dbNet_create(block, switched_power)
            switched_power_net.setSpecial()
            switched_power_net.setSigType("POWER")
        elif _enum_name(switched_power_net.getSigType()) != "POWER":
            utl.error(
                utl.PDN,
                212,
                f"Net {switched_power} already exists in the design, "
                f"but is of signal type {_enum_name(switched_power_net.getSigType())}.",
            )

    if region_obj is None:
        if name is not None and _pdn_domain_name(name) != "Core":
            _warn(utl.PDN, 1042, 'Core voltage domain will be named "Core".')
        pdngen.setCoreDomain(power_net, switched_power_net, ground_net, secondary)
    else:
        pdngen.makeRegionVoltageDomain(
            domain_name,
            power_net,
            switched_power_net,
            ground_net,
            secondary,
            region_obj,
        )


def define_pdn_grid(
    design,
    *,
    name=None,
    macro=False,
    existing=False,
    grid_over_pg_pins=False,
    grid_over_boundary=False,
    voltage_domains=None,
    orient=None,
    instances=None,
    cells=None,
    default=False,
    halo=None,
    pins=None,
    starts_with=None,
    obstructions=None,
    power_switch_cell=None,
    power_control=None,
    power_control_network="STAR",
    connect_to_pads=False,
    connect_to_pad_layers=None,
    is_bump=False,
):
    """Define a PDN grid using direct Python/C++ APIs."""
    _require_block(design, utl.PDN, 1022)
    if macro and existing:
        utl.error(utl.PDN, 1025, "Only one of macro or existing can be specified.")
    if existing:
        grid_name = "existing_grid" if name is None else name
        design.getPdnGen().makeExistingGrid(
            grid_name, _pdn_layers(design, obstructions)
        )
        return
    if macro:
        _define_pdn_grid_macro(
            design,
            name=name,
            voltage_domains=voltage_domains,
            orient=orient,
            instances=instances,
            cells=cells,
            halo=halo,
            starts_with=starts_with,
            obstructions=obstructions,
            grid_over_pg_pins=grid_over_pg_pins,
            grid_over_boundary=grid_over_boundary,
            default=default,
            is_bump=is_bump,
        )
        return

    if name is None:
        utl.error(utl.PDN, 1025, "-name is required")
    pdngen = design.getPdnGen()
    if pdngen.findGrid(name):
        utl.error(utl.PDN, 1043, f'Grid named "{name}" already defined.')

    power_cell = None
    power_control_net = None
    if power_switch_cell is not None:
        power_cell = pdngen.findSwitchedPowerCell(power_switch_cell)
        if power_cell is None:
            utl.error(
                utl.PDN,
                1048,
                f"Switched power cell {power_switch_cell} is not defined.",
            )
        if power_control is None:
            utl.error(
                utl.PDN,
                1045,
                "-power_control must be specified with -power_switch_cell",
            )
        power_control_net = design.getBlock().findNet(power_control)
        if power_control_net is None:
            utl.error(utl.PDN, 1049, f"Unable to find power control net: {power_control}")

    pad_layers = []
    if connect_to_pads:
        pad_layers = (
            _pdn_routing_layers(design)
            if connect_to_pad_layers is None
            else _pdn_layers(design, connect_to_pad_layers)
        )

    for domain in _pdn_domains(design, voltage_domains):
        pdngen.makeCoreGrid(
            domain,
            name,
            _pdn_starts_with(starts_with, default_ground=True),
            _pdn_layers(design, pins),
            _pdn_layers(design, obstructions),
            power_cell,
            power_control_net,
            power_control_network,
            pad_layers,
        )


def define_power_switch_cell(
    design,
    *,
    name=None,
    control=None,
    acknowledge=None,
    power_switchable=None,
    power=None,
    ground=None,
):
    """Define a PDN power-switch cell using direct Python/C++ APIs."""
    _require_block(design, utl.PDN, 1022)
    if name is None:
        utl.error(utl.PDN, 1183, "The -name argument is required.")
    master = design.getTech().getDB().findMaster(name)
    if master is None:
        utl.error(utl.PDN, 1046, f"Unable to find power switch cell master: {name}")

    if control is None:
        utl.error(utl.PDN, 1184, "The -control argument is required.")
    control_mterm = _pdn_mterm(master, control)

    acknowledge_mterm = None
    if acknowledge is not None:
        acknowledge_mterm = _pdn_mterm(master, acknowledge)

    if power_switchable is None:
        utl.error(utl.PDN, 1186, "The -power_switchable argument is required.")
    switched_mterm = _pdn_mterm(master, power_switchable)

    if power is None:
        utl.error(utl.PDN, 1187, "The -power argument is required.")
    power_mterm = _pdn_mterm(master, power)

    if ground is None:
        utl.error(utl.PDN, 1188, "The -ground argument is required.")
    ground_mterm = _pdn_mterm(master, ground)

    design.getPdnGen().makeSwitchedPowerCell(
        master,
        control_mterm,
        acknowledge_mterm,
        switched_mterm,
        power_mterm,
        ground_mterm,
    )


def add_pdn_stripe(
    design,
    *,
    grid="",
    layer=None,
    width=0,
    pitch=0,
    spacing=0,
    offset=0,
    starts_with=None,
    number_of_straps=0,
    nets=None,
    followpins=False,
    extend_to_core_ring=False,
    extend_to_boundary=False,
    snap_to_grid=False,
    allow_out_of_core=False,
):
    """Add PDN stripes/followpins using direct Python/C++ APIs."""
    _require_block(design, utl.PDN, 1022)
    if layer is None:
        utl.error(utl.PDN, 1007, "The -layer argument is required.")
    if not followpins:
        if width == 0:
            utl.error(utl.PDN, 1008, "The -width argument is required.")
        if pitch == 0:
            utl.error(utl.PDN, 1009, "The -pitch argument is required.")
    if extend_to_core_ring and extend_to_boundary:
        utl.error(
            utl.PDN,
            1010,
            "Options -extend_to_core_ring and -extend_to_boundary are mutually exclusive.",
        )

    pdngen = design.getPdnGen()
    db_layer = _pdn_layer(design, layer)
    extend = _pdn_extension(
        extend_to_core_ring=extend_to_core_ring,
        extend_to_boundary=extend_to_boundary,
    )
    if followpins:
        if starts_with is not None:
            _warn(
                utl.PDN,
                211,
                "Option -starts_with cannot be used with -followpins and will be ignored.",
            )
        for db_grid in pdngen.findGrid(grid or ""):
            pdngen.makeFollowpin(
                db_grid, db_layer, _microns_to_dbu(design, width), extend
            )
        return

    for db_grid in pdngen.findGrid(grid or ""):
        pdngen.makeStrap(
            db_grid,
            db_layer,
            _microns_to_dbu(design, width),
            _microns_to_dbu(design, spacing),
            _microns_to_dbu(design, pitch),
            _microns_to_dbu(design, offset),
            int(number_of_straps),
            bool(snap_to_grid),
            _pdn_starts_with(starts_with, allow_grid=True),
            extend,
            _pdn_nets(design, nets, 225),
            bool(allow_out_of_core),
        )


def add_pdn_ring(
    design,
    *,
    grid="",
    layers=None,
    widths=None,
    spacings=None,
    core_offsets=None,
    pad_offsets=None,
    connect_to_pad_layers=None,
    nets=None,
    starts_with=None,
    add_connect=False,
    extend_to_boundary=False,
    connect_to_pads=False,
    allow_outside_of_die=False,
):
    """Add a PDN ring using direct Python/C++ APIs."""
    _require_block(design, utl.PDN, 1022)
    layers = _split_values(layers)
    if not layers:
        utl.error(utl.PDN, 1011, "The -layers argument is required.")
    if len(layers) > 2:
        utl.error(
            utl.PDN,
            1012,
            "Expecting a list of 1 or 2 elements for -layers option of add_pdn_ring command.",
        )
    if len(layers) == 1:
        layers = [layers[0], layers[0]]
    if widths is None:
        utl.error(utl.PDN, 1013, "The -widths argument is required.")
    if spacings is None:
        utl.error(utl.PDN, 1014, "The -spacings argument is required.")
    if core_offsets is not None and pad_offsets is not None:
        utl.error(utl.PDN, 1015, "Only one of -pad_offsets or -core_offsets can be specified.")
    if core_offsets is None and pad_offsets is None:
        utl.error(utl.PDN, 1016, "One of -pad_offsets or -core_offsets must be specified.")
    if extend_to_boundary and connect_to_pads:
        utl.error(utl.PDN, 1017, "Only one of -pad_offsets or -core_offsets can be specified.")

    width_values = [_microns_to_dbu(design, value) for value in _pdn_one_to_two("-widths", widths)]
    spacing_values = [
        _microns_to_dbu(design, value) for value in _pdn_one_to_two("-spacings", spacings)
    ]
    core_offset_values = [0, 0, 0, 0]
    if core_offsets is not None:
        core_offset_values = [
            _microns_to_dbu(design, value)
            for value in _pdn_one_to_four("-core_offsets", core_offsets)
        ]
    pad_offset_values = [0, 0, 0, 0]
    if pad_offsets is not None:
        pad_offset_values = [
            _microns_to_dbu(design, value)
            for value in _pdn_one_to_four("-pad_offsets", pad_offsets)
        ]

    pad_layers = []
    if connect_to_pads:
        pad_layers = (
            _pdn_routing_layers(design)
            if connect_to_pad_layers is None
            else _pdn_layers(design, connect_to_pad_layers)
        )

    pdngen = design.getPdnGen()
    for db_grid in pdngen.findGrid(grid or ""):
        pdngen.makeRing(
            db_grid,
            _pdn_layer(design, layers[0]),
            width_values[0],
            spacing_values[0],
            _pdn_layer(design, layers[1]),
            width_values[1],
            spacing_values[1],
            _pdn_starts_with(starts_with, allow_grid=True),
            core_offset_values,
            pad_offset_values,
            bool(extend_to_boundary),
            pad_layers,
            _pdn_nets(design, nets, 230),
            bool(allow_outside_of_die),
        )

    if add_connect:
        add_pdn_connect(design, grid=grid, layers=layers)


def add_pdn_connect(
    design,
    *,
    grid="",
    layers=None,
    cut_pitch=None,
    fixed_vias=None,
    max_rows=0,
    max_columns=0,
    ongrid=None,
    split_cuts=None,
    split_cuts_staggered=False,
    dont_use_vias="",
):
    """Add PDN layer connections using direct Python/C++ APIs."""
    _require_block(design, utl.PDN, 1022)
    layers = _split_values(layers)
    if not layers:
        utl.error(utl.PDN, 1019, "The -layers argument is required.")
    if len(layers) != 2:
        utl.error(utl.PDN, 1020, "The -layers must contain two layers.")

    cut_pitch_values = _pdn_one_to_two(
        "-cut_pitch", [0, 0] if cut_pitch is None else cut_pitch
    )
    fixed_generate_vias, fixed_tech_vias = _pdn_fixed_vias(design, fixed_vias)
    split_cut_map = {}
    if split_cuts is not None:
        items = split_cuts.items() if isinstance(split_cuts, dict) else zip(
            _split_values(split_cuts)[0::2], _split_values(split_cuts)[1::2]
        )
        for layer_name, pitch in items:
            split_cut_map[_pdn_layer(design, layer_name)] = (
                _microns_to_dbu(design, pitch),
                bool(split_cuts_staggered),
            )

    for db_grid in design.getPdnGen().findGrid(grid or ""):
        design.getPdnGen().makeConnect(
            db_grid,
            _pdn_layer(design, layers[0]),
            _pdn_layer(design, layers[1]),
            _microns_to_dbu(design, cut_pitch_values[0]),
            _microns_to_dbu(design, cut_pitch_values[1]),
            fixed_generate_vias,
            fixed_tech_vias,
            int(max_rows),
            int(max_columns),
            _pdn_layers(design, ongrid),
            split_cut_map,
            dont_use_vias or "",
        )


def repair_pdn_vias(design, *, net=None, all=False):
    """Repair PDN vias using direct Python/C++ APIs."""
    block = _require_block(design, utl.PDN, 1022)
    if net is not None and all:
        utl.error(utl.PDN, 1191, "Cannot use both -net and -all arguments.")
    if net is None and not all:
        utl.error(utl.PDN, 1192, "Must use either -net or -all arguments.")

    nets = []
    if net is not None:
        db_net = block.findNet(net)
        if db_net is None:
            utl.error(utl.PDN, 1190, f"Unable to find net: {net}")
        nets.append(db_net)
    if all:
        for db_net in block.getNets():
            if _enum_name(db_net.getSigType()) in ("POWER", "GROUND"):
                nets.append(db_net)
    design.getPdnGen().repairVias(nets)


def add_sroute_connect(
    design,
    *,
    net=None,
    layers=None,
    cut_pitch=None,
    outer_net="",
    fixed_vias=None,
    max_rows=10,
    max_columns=10,
    metalwidths=None,
    metalspaces=None,
    ongrid=None,
    insts=None,
):
    """Create PDN sroute connections using direct Python/C++ APIs."""
    _require_block(design, utl.PDN, 1022)
    if layers is None:
        utl.error(utl.PDN, 1193, "The -layers argument is required.")
    layers = _split_values(layers)
    if len(layers) != 2:
        utl.error(utl.PDN, 1195, "The -layers argument must be a list of 2 layers.")
    if cut_pitch is None:
        utl.error(utl.PDN, 1194, "The -cut_pitch argument is required.")
    cut_pitch = _split_values(cut_pitch)
    if len(cut_pitch) != 2:
        utl.error(
            utl.PDN,
            1196,
            "The -cut_pitch argument must be a list of 2 pitch values.",
        )
    if not net:
        utl.error(utl.PDN, 1197, "The -net argument is required.")

    _openroad_symbol("add_sroute_connect_py")(
        net,
        outer_net or "",
        layers[0],
        layers[1],
        int(cut_pitch[0]),
        int(cut_pitch[1]),
        _split_values(fixed_vias),
        int(max_rows),
        int(max_columns),
        _split_values(ongrid),
        [int(width) for width in _split_values(metalwidths)],
        [int(space) for space in _split_values(metalspaces)],
        _split_values(insts),
    )


def buffer_ports(
    design,
    *,
    inputs=True,
    outputs=True,
    buffer_cell=None,
    max_utilization=None,
    verbose=False,
):
    """Buffer input/output ports using direct Python/C++ APIs."""
    resizer = design.getResizer()
    _set_max_utilization(resizer, max_utilization)
    if inputs:
        resizer.bufferInputs(buffer_cell, verbose)
    if outputs:
        resizer.bufferOutputs(buffer_cell, verbose)


def repair_design(
    design,
    *,
    max_wire_length=None,
    slew_margin=0,
    cap_margin=0,
    max_utilization=None,
    pre_placement=False,
    match_cell_footprint=False,
    verbose=False,
):
    """Repair slew/cap/fanout violations using direct Python/C++ APIs."""
    resizer = design.getResizer()
    _set_max_utilization(resizer, max_utilization)
    resizer.repairDesign(
        _parse_max_wire_length(max_wire_length),
        float(slew_margin),
        float(cap_margin),
        1.0 if pre_placement else 0.0,
        match_cell_footprint,
        verbose,
    )


def repair_clock_nets(design, *, max_wire_length=None):
    """Repair clock nets using direct Python/C++ APIs."""
    design.getResizer().repairClkNets(_parse_max_wire_length(max_wire_length))


def repair_clock_inverters(design):
    """Repair clock inverters using direct Python/C++ APIs."""
    design.getResizer().repairClkInverters()


def remove_buffers(design, instances=None):
    """Remove buffers using direct Python/C++ APIs."""
    if instances is not None:
        utl.error(
            utl.RSZ,
            1053,
            "remove_buffers with an instance list needs a Python SWIG InstanceSeq binding.",
        )
    resizer = design.getResizer()
    if not hasattr(resizer, "removeBuffersAll"):
        utl.error(
            utl.RSZ,
            1054,
            "remove_buffers needs the Python Resizer.removeBuffersAll binding.",
        )
    resizer.removeBuffersAll()


def insert_buffer(
    design,
    *,
    buffer_cell=None,
    net=None,
    load_pins=None,
    location=None,
    buffer_name=None,
    net_name=None,
    load_pins_on_diff_nets=False,
):
    """Insert a buffer using direct Python/C++ Resizer APIs."""
    if not net and load_pins is None:
        utl.error(utl.RSZ, 3011, "One of -net or -load_pins must be specified.")
    if not buffer_cell:
        utl.error(utl.RSZ, 3012, "Specify a buffer cell with -buffer_cell.")

    has_loc = location is not None
    x = 0.0
    y = 0.0
    if has_loc:
        if len(location) != 2:
            utl.error(utl.RSZ, 3013, "-location requires two coordinates.")
        x = float(location[0])
        y = float(location[1])

    return _openroad_symbol("insert_buffer_py")(
        net or "",
        _split_values(load_pins),
        _find_single_liberty_cell(buffer_cell, "insert_buffer"),
        x,
        y,
        bool(has_loc),
        buffer_name or "",
        net_name or "",
        bool(load_pins_on_diff_nets),
    )


def set_opt_config(
    design,
    *,
    limit_sizing_area=None,
    limit_sizing_leakage=None,
    sizing_area_limit=None,
    sizing_leakage_limit=None,
    keep_sizing_site=None,
    keep_sizing_vt=None,
    set_early_sizing_cap_ratio=None,
    set_early_buffer_sizing_cap_ratio=None,
    disable_buffer_pruning=None,
):
    """Set resizer optimization config using direct Python/C++ APIs."""
    _require_block(design, utl.RSZ, 200)
    if limit_sizing_area is None:
        limit_sizing_area = sizing_area_limit
    if limit_sizing_leakage is None:
        limit_sizing_leakage = sizing_leakage_limit

    for name, value in [
        ("limit_sizing_area", limit_sizing_area),
        ("limit_sizing_leakage", limit_sizing_leakage),
        ("set_early_sizing_cap_ratio", set_early_sizing_cap_ratio),
        ("set_early_buffer_sizing_cap_ratio", set_early_buffer_sizing_cap_ratio),
    ]:
        if value is not None and value <= 0:
            utl.error(utl.RSZ, 210, f"{name} must be positive.")

    design.getResizer().setOptConfig(
        limit_sizing_area is not None,
        float(limit_sizing_area or 0.0),
        limit_sizing_leakage is not None,
        float(limit_sizing_leakage or 0.0),
        keep_sizing_site is not None,
        bool(keep_sizing_site),
        keep_sizing_vt is not None,
        bool(keep_sizing_vt),
        set_early_sizing_cap_ratio is not None,
        float(set_early_sizing_cap_ratio or 0.0),
        set_early_buffer_sizing_cap_ratio is not None,
        float(set_early_buffer_sizing_cap_ratio or 0.0),
        disable_buffer_pruning is not None,
        bool(disable_buffer_pruning),
    )


def reset_opt_config(
    design,
    *,
    limit_sizing_area=False,
    limit_sizing_leakage=False,
    sizing_area_limit=False,
    sizing_leakage_limit=False,
    keep_sizing_site=False,
    keep_sizing_vt=False,
    set_early_sizing_cap_ratio=False,
    set_early_buffer_sizing_cap_ratio=False,
    disable_buffer_pruning=False,
):
    """Reset resizer optimization config using direct Python/C++ APIs."""
    reset_all = not any(
        [
            limit_sizing_area,
            limit_sizing_leakage,
            sizing_area_limit,
            sizing_leakage_limit,
            keep_sizing_site,
            keep_sizing_vt,
            set_early_sizing_cap_ratio,
            set_early_buffer_sizing_cap_ratio,
            disable_buffer_pruning,
        ]
    )
    _openroad_symbol("reset_opt_config_py")(
        reset_all or limit_sizing_area or sizing_area_limit,
        reset_all or limit_sizing_leakage or sizing_leakage_limit,
        reset_all or keep_sizing_site,
        reset_all or keep_sizing_vt,
        reset_all or set_early_sizing_cap_ratio,
        reset_all or set_early_buffer_sizing_cap_ratio,
        reset_all or disable_buffer_pruning,
    )


def set_dont_use(design, lib_cells, *, dont_use=True):
    """Set or clear dont-use on Liberty cells matching names or glob patterns."""
    _openroad_symbol("set_dont_use_py")(_split_values(lib_cells), bool(dont_use))


def unset_dont_use(design, lib_cells):
    """Clear dont-use on Liberty cells matching names or glob patterns."""
    set_dont_use(design, lib_cells, dont_use=False)


def reset_dont_use(design):
    """Reset Resizer dont-use state."""
    _openroad_symbol("reset_dont_use_py")()


def report_dont_use(design):
    """Report Resizer dont-use state."""
    _openroad_symbol("report_dont_use_py")()


def set_dont_touch(design, objects, *, dont_touch=True):
    """Set or clear dont-touch on matching instances or nets."""
    _openroad_symbol("set_dont_touch_py")(_split_values(objects), bool(dont_touch))


def unset_dont_touch(design, objects):
    """Clear dont-touch on matching instances or nets."""
    set_dont_touch(design, objects, dont_touch=False)


def report_dont_touch(design):
    """Report Resizer dont-touch state."""
    _openroad_symbol("report_dont_touch_py")()


def replace_arith_modules(
    design,
    *,
    path_count=1000,
    slack_threshold=0.0,
    target="setup",
):
    """Replace arithmetic modules using direct Python/C++ APIs."""
    if target not in ["setup", "hold", "power", "area"]:
        utl.error(utl.RSZ, 164, "target needs to be one of setup, hold, power, area.")
    design.getResizer().swapArithModules(
        int(path_count), target, float(slack_threshold) * 1e-9
    )


def restructure(
    design,
    *,
    liberty_file=None,
    liberty_file_name=None,
    target="area",
    slack_threshold=0.0,
    depth_threshold=16,
    workdir_name=".",
    work_dir=None,
    tielo_port=None,
    tiehi_port=None,
    abc_logfile="",
):
    """Run RMP restructuring using direct Python/C++ APIs."""
    if liberty_file is not None and liberty_file_name is not None:
        _error(
            utl.RMP,
            1,
            "Specify only one of liberty_file or liberty_file_name.",
        )
    liberty_file = liberty_file if liberty_file is not None else liberty_file_name
    if liberty_file is None or liberty_file == "":
        _error(utl.RMP, 1, "Missing argument -liberty_file")

    if work_dir is not None:
        workdir_name = work_dir
    os.makedirs(workdir_name, exist_ok=True)

    restructure = design.getRestructure()
    if tielo_port is None:
        _warn(utl.RMP, 7, "-tielo_port not specified")
    else:
        restructure.setTieLoPort(
            _find_liberty_port_object(design, tielo_port, utl.RMP, 13)
        )
    if tiehi_port is None:
        _warn(utl.RMP, 8, "-tiehi_port not specified")
    else:
        restructure.setTieHiPort(
            _find_liberty_port_object(design, tiehi_port, utl.RMP, 12)
        )

    restructure.setMode(target)
    restructure.run(
        str(liberty_file),
        float(slack_threshold),
        int(depth_threshold),
        str(workdir_name),
        str(abc_logfile),
    )


def resynth(design, *, corner=None):
    """Run RMP resynthesis using direct Python/C++ APIs."""
    design.getRestructure().resynth(_find_corner(design, corner))


def resynth_annealing(
    design,
    *,
    corner=None,
    slack_threshold=None,
    seed=None,
    temp=None,
    iters=None,
    revert_after=None,
    initial_ops=None,
):
    """Run RMP annealing resynthesis using direct Python/C++ APIs."""
    restructure = design.getRestructure()
    if slack_threshold is not None:
        restructure.setSlackThreshold(float(slack_threshold))
    if seed is not None:
        restructure.setAnnealingSeed(int(seed))
    if temp is not None:
        restructure.setAnnealingTemp(float(temp))
    if iters is not None:
        restructure.setAnnealingIters(int(iters))
    if revert_after is not None:
        restructure.setAnnealingRevertAfter(int(revert_after))
    if initial_ops is not None:
        restructure.setAnnealingInitialOps(int(initial_ops))
    restructure.resynthAnnealing(_find_corner(design, corner))


def resynth_genetic(
    design,
    *,
    corner=None,
    slack_threshold=None,
    seed=None,
    population_size=None,
    mutation_probability=None,
    crossover_probability=None,
    tournament_probability=None,
    tournament_size=None,
    iters=None,
    initial_ops=None,
):
    """Run RMP genetic resynthesis using direct Python/C++ APIs."""
    restructure = design.getRestructure()
    if slack_threshold is not None:
        restructure.setSlackThreshold(float(slack_threshold))
    if seed is not None:
        restructure.setGeneticSeed(int(seed))
    if population_size is not None:
        restructure.setGeneticPopulationSize(int(population_size))
    if mutation_probability is not None:
        restructure.setGeneticMutationProbability(float(mutation_probability))
    if crossover_probability is not None:
        restructure.setGeneticCrossoverProbability(float(crossover_probability))
    if tournament_size is not None:
        restructure.setGeneticTournamentSize(int(tournament_size))
    if tournament_probability is not None:
        restructure.setGeneticTournamentProbability(float(tournament_probability))
    if iters is not None:
        restructure.setGeneticIters(int(iters))
    if initial_ops is not None:
        restructure.setGeneticInitialOps(int(initial_ops))
    restructure.resynthGenetic(_find_corner(design, corner))


def repair_tie_fanout(design, lib_port, *, separation=0, verbose=False):
    """Repair tie-cell fanout using direct Python/C++ APIs."""
    if lib_port is None:
        _error(utl.RSZ, 1020, "lib_port argument is required.")
    design.getResizer().repairTieFanout(lib_port, separation * 1e-6, verbose)


def repair_timing(
    design,
    *,
    setup=True,
    hold=True,
    setup_margin=0.0,
    hold_margin=0.0,
    allow_setup_violations=False,
    sequence="",
    phases="",
    skip_pin_swap=False,
    skip_gate_cloning=False,
    skip_size_down=False,
    skip_buffering=False,
    skip_buffer_removal=False,
    skip_last_gasp=False,
    skip_vt_swap=False,
    skip_crit_vt_swap=False,
    repair_tns=100,
    max_passes=10000,
    max_iterations=-1,
    max_repairs_per_pass=1,
    max_buffer_percent=20,
    max_utilization=None,
    recover_power=None,
    match_cell_footprint=False,
    verbose=False,
):
    """Repair setup/hold timing using direct Python/C++ APIs."""
    if not setup and not hold and recover_power is None:
        _warn(
            utl.RSZ,
            1033,
            "repair_timing: neither setup nor hold selected; nothing to repair.",
        )
        return

    resizer = design.getResizer()
    _set_max_utilization(resizer, max_utilization)
    repair_tns = _percent(repair_tns, "repair_tns", utl.RSZ, 1030)
    max_buffer_percent = _percent(
        max_buffer_percent, "max_buffer_percent", utl.RSZ, 1031
    )

    if recover_power is not None:
        recover_power = _percent(recover_power, "recover_power", utl.RSZ, 1032)
        return resizer.recoverPower(
            recover_power / 100.0, match_cell_footprint, verbose
        )

    repaired_setup = False
    repaired_hold = False
    if setup:
        repaired_setup = resizer.repairSetup(
            setup_margin * 1e-9,
            repair_tns / 100.0,
            max_passes,
            max_iterations,
            max_repairs_per_pass,
            match_cell_footprint,
            verbose,
            sequence,
            phases,
            skip_pin_swap,
            skip_gate_cloning,
            skip_size_down,
            skip_buffering,
            skip_buffer_removal,
            skip_last_gasp,
            skip_vt_swap,
            skip_crit_vt_swap,
        )
    if hold:
        repaired_hold = resizer.repairHold(
            setup_margin * 1e-9,
            hold_margin * 1e-9,
            allow_setup_violations,
            max_buffer_percent / 100.0,
            max_passes,
            max_iterations,
            match_cell_footprint,
            verbose,
        )

    return bool(repaired_setup or repaired_hold)


def report_design_area(design):
    """Report design area using direct Python/C++ APIs."""
    resizer = design.getResizer()
    util = round(resizer.utilization() * 100)
    area = round(resizer.designArea() * 1e12)
    msg = f"Design area {area} um^2 {util}% utilization."
    if os.environ.get("TEST_SRCDIR", ""):
        print(msg)
    else:
        utl.report(msg)


def report_cell_usage(
    design,
    module_inst=None,
    *,
    verbose=False,
    file=None,
    stage=None,
):
    """Report cell usage using a direct Python SWIG API."""
    _openroad_symbol("report_cell_usage_py")(
        module_inst or "", bool(verbose), file or "", stage or ""
    )


def report_timing_histogram(
    design,
    *,
    num_bins=10,
    bin_size=None,
    setup=False,
    hold=False,
):
    """Report timing histogram using direct dbSta APIs."""
    if setup and hold:
        utl.error(utl.STA, 7, "Both -setup and -hold cannot be specified")
    if bin_size is not None and num_bins != 10:
        utl.error(utl.STA, 73, "Both -num_bins and -bin_size cannot be specified")
    if bin_size is None:
        bin_size = 0.0
    else:
        bin_size = float(bin_size)
        if bin_size <= 0.0:
            utl.error(utl.STA, 74, "-bin_size must be a positive value")
    min_max = "min" if hold else "max"
    _openroad_symbol("report_timing_histogram_py")(
        int(num_bins), min_max, float(bin_size)
    )


def report_logic_depth_histogram(
    design,
    *,
    num_bins=10,
    exclude_buffers=False,
    exclude_inverters=False,
):
    """Report logic-depth histogram using direct dbSta APIs."""
    _openroad_symbol("report_logic_depth_histogram_py")(
        int(num_bins), bool(exclude_buffers), bool(exclude_inverters)
    )


def get_hier_module(design, module):
    """Return an OpenDB hierarchical module by name using direct OpenDB APIs."""
    modules = _split_values(module)
    if len(modules) != 1:
        utl.error(utl.STA, 200, "module must be a single module.")
    return _openroad_symbol("get_hier_module_py")(modules[0])


def replace_hier_module(design, instance, module):
    """Replace a hierarchical module instance using direct dbNetwork APIs."""
    return _openroad_symbol("replace_hier_module_py")(instance, module)


def check_axioms(design):
    """Run dbSta/dbNetwork sanity checks using direct dbSta APIs."""
    _openroad_symbol("check_axioms_py")()


def check_ip(
    design,
    *,
    master=None,
    all=False,
    max_polygons=10000,
    verbose=False,
):
    """Run LEF/IP checks using direct dbSta IpChecker APIs."""
    if not all and not master:
        utl.error(getattr(utl, "CHK", utl.STA), 7, "Must specify either -master or -all")
    _is_positive_int(max_polygons, "max_polygons", utl.STA, 74)
    return _openroad_symbol("check_ip_py")(
        master or "", bool(all), int(max_polygons), bool(verbose)
    )


def report_design_area_metrics(design):
    """Emit design area metrics using a direct Python SWIG API."""
    _openroad_symbol("report_design_area_metrics_py")()


def report_clock_skew_metric(design, *, setup=True, hold=False):
    """Emit setup or hold clock-skew metrics."""
    setup, _ = _metric_setup_hold(
        "report_clock_skew_metric",
        setup,
        hold,
        setup_metric="clock__skew__setup",
        hold_metric="clock__skew__hold",
        error_id=19,
    )
    _openroad_symbol("report_clock_skew_metric_py")(setup)


def report_tns_metric(design, *, setup=True, hold=False):
    """Emit setup or hold total-negative-slack metrics."""
    minmax, metric_name = _metric_minmax(
        "report_tns_metric",
        setup,
        hold,
        setup_metric="timing__setup__tns",
        hold_metric="timing__hold__tns",
        error_id=14,
    )
    value = _timing_type()(design).getTotalNegativeSlack(minmax)
    _metric_float(metric_name, value)
    return value


def report_worst_slack_metric(design, *, setup=True, hold=False):
    """Emit setup or hold worst-slack metrics."""
    minmax, metric_name = _metric_minmax(
        "report_worst_slack_metric",
        setup,
        hold,
        setup_metric="timing__setup__ws",
        hold_metric="timing__hold__ws",
        error_id=17,
    )
    value = _timing_type()(design).getWorstSlack(minmax)
    _metric_float(metric_name, value)
    return value


def report_worst_negative_slack_metric(design, *, setup=True, hold=False):
    """Emit setup or hold worst-negative-slack metrics."""
    minmax, metric_name = _metric_minmax(
        "report_worst_negative_slack_metric",
        setup,
        hold,
        setup_metric="timing__setup__wns",
        hold_metric="timing__hold__wns",
        error_id=18,
    )
    value = min(_timing_type()(design).getWorstSlack(minmax), 0.0)
    _metric_float(metric_name, value)
    return value


def report_erc_metrics(design):
    """Emit timing electrical-rule-check metrics."""
    _openroad_symbol("report_erc_metrics_py")()


def timing_erc_summary(design):
    """Return electrical-rule-check scalar values from direct STA APIs."""
    raw = list(_openroad_symbol("timing_erc_summary_py")())
    if len(raw) % 2 != 0:
        raise RuntimeError("timing_erc_summary_py returned an odd key/value list")
    return {str(raw[index]): str(raw[index + 1]) for index in range(0, len(raw), 2)}


def timing_report_scalar_summary(design):
    """Return ORFS report-metrics critical-path scalar values from direct STA APIs."""
    raw = list(_openroad_symbol("timing_report_scalar_summary_py")())
    if len(raw) % 2 != 0:
        raise RuntimeError("timing_report_scalar_summary_py returned an odd key/value list")
    return {str(raw[index]): str(raw[index + 1]) for index in range(0, len(raw), 2)}


def net_wire_rc(design):
    """Return current per-net wire resistance/capacitance from direct STA APIs."""
    raw = list(_openroad_symbol("net_wire_rc_py")())
    if len(raw) % 3 != 0:
        raise RuntimeError("net_wire_rc_py returned a malformed name/res/cap list")
    return {
        str(raw[index]): (float(raw[index + 1]), float(raw[index + 2]))
        for index in range(0, len(raw), 3)
    }


def net_rc_stack_header(design):
    """Return the write_net_rc stack header using direct OpenDB APIs."""
    return str(_openroad_symbol("net_rc_stack_header_py")())


def net_rc_layer_rows(design, *, use_drt_data=False):
    """Return net/type/layer-length CSV row prefixes using direct OpenROAD APIs."""
    return [str(row) for row in _openroad_symbol("net_rc_layer_rows_py")(bool(use_drt_data))]


def report_fmax_metric(design):
    """Emit timing Fmax metrics."""
    _openroad_symbol("report_fmax_metric_py")()


def report_power_metric(design, *, corner=None):
    """Emit design power metrics."""
    _openroad_symbol("report_power_metric_py")(_find_corner(design, corner))


def report_power_text(design, *, corner=None, digits=2):
    """Return design-level report_power text using direct OpenSTA APIs."""
    return _openroad_symbol("report_power_text_py")(
        _find_corner(design, corner), int(digits)
    )


def report_tns_text(design, *, min=False, max=False, digits=2):
    """Return report_tns text using direct OpenSTA APIs."""
    return _openroad_symbol("report_tns_text_py")(
        bool(min), bool(max), int(digits)
    )


def report_wns_text(design, *, min=False, max=False, digits=2):
    """Return report_wns text using direct OpenSTA APIs."""
    return _openroad_symbol("report_wns_text_py")(
        bool(min), bool(max), int(digits)
    )


def report_worst_slack_text(design, *, min=False, max=False, digits=2):
    """Return report_worst_slack text using direct OpenSTA APIs."""
    return _openroad_symbol("report_worst_slack_text_py")(
        bool(min), bool(max), int(digits)
    )


def report_clock_min_period_text(design, *, include_port_paths=False, digits=2):
    """Return report_clock_min_period text using direct OpenSTA APIs."""
    return _openroad_symbol("report_clock_min_period_text_py")(
        bool(include_port_paths), int(digits)
    )


def report_clock_skew_text(
    design,
    *,
    setup=True,
    hold=False,
    include_internal_latency=False,
    digits=2,
):
    """Return report_clock_skew text using direct OpenSTA APIs."""
    return _openroad_symbol("report_clock_skew_text_py")(
        bool(setup), bool(hold), bool(include_internal_latency), int(digits)
    )


def report_checks_text(
    design,
    *,
    path_delay="max",
    unconstrained=False,
    from_all_registers=False,
    to_all_registers=False,
    fields=None,
    format="full",
    digits=2,
    no_line_splits=False,
):
    """Return selected report_checks text using direct OpenSTA APIs."""
    if path_delay not in {"min", "max"}:
        raise ValueError("report_checks_text path_delay must be 'min' or 'max'")
    return _openroad_symbol("report_checks_text_py")(
        path_delay == "min",
        path_delay == "max",
        bool(unconstrained),
        bool(from_all_registers),
        bool(to_all_registers),
        list(fields or []),
        str(format),
        int(digits),
        bool(no_line_splits),
    )


def report_check_types_text(
    design,
    *,
    max_slew=False,
    max_capacitance=False,
    max_fanout=False,
    violators=False,
    verbose=False,
    max_count=1,
):
    """Return selected report_check_types text using direct OpenSTA APIs."""
    return _openroad_symbol("report_check_types_text_py")(
        bool(max_slew),
        bool(max_capacitance),
        bool(max_fanout),
        bool(violators),
        bool(verbose),
        int(max_count),
    )


def report_units_metric(design):
    """Emit unit metrics."""
    _openroad_symbol("report_units_metric_py")()


def report_floating_nets(design):
    """Report floating net/pin counts using direct Python/C++ APIs."""
    resizer = design.getResizer()
    floating_net_count = resizer.findFloatingNetsCount()
    floating_pin_count = resizer.findFloatingPinsCount()
    if floating_net_count > 0:
        _warn(utl.RSZ, 1040, f"found {floating_net_count} floating nets.")
    if floating_pin_count > 0:
        _warn(utl.RSZ, 1041, f"found {floating_pin_count} floating pins.")
    _metric_integer("timing__drv__floating__nets", floating_net_count)
    _metric_integer("timing__drv__floating__pins", floating_pin_count)


def report_overdriven_nets(
    design, *, include_parallel_driven=False, verbose=False
):
    """Report overdriven net count using direct Python/C++ APIs."""
    names = list(_openroad_symbol("overdriven_net_names_py")(include_parallel_driven))
    if names:
        _warn(utl.RSZ, 24, f"found {len(names)} overdriven nets.")
        if verbose:
            for name in names:
                utl.report(f" {name}")
    _metric_integer("timing__drv__overdriven__nets", len(names))


def report_long_wires(design, count, *, digits=2):
    """Report long wires using direct Python/C++ APIs."""
    if not isinstance(count, int) or count < 0:
        _error(utl.RSZ, 1052, "report_long_wires count must be a non-negative integer.")
    design.getResizer().reportLongWires(count, digits)


def report_buffers(design, *, filtered=False):
    """Report legal Resizer buffer cells using direct Python/C++ APIs."""
    design.getResizer().reportBuffers(bool(filtered))


def report_equiv_cells(
    design,
    lib_cell,
    *,
    match_cell_footprint=False,
    all=False,
    vt=False,
):
    """Report cells equivalent to a Liberty cell using direct Python/C++ APIs."""
    cell = _find_single_liberty_cell(lib_cell, "report_equiv_cells")
    design.getResizer().reportEquivalentCells(
        cell, bool(match_cell_footprint), bool(all), bool(vt)
    )


def report_opt_config(design):
    """Report resizer optimization config using direct Python/C++ APIs."""
    _openroad_symbol("report_opt_config_py")()


def report_layer_rc(design, *, corner=None):
    """Report per-layer resistance/capacitance using a direct Python SWIG API."""
    _openroad_symbol("report_layer_rc_py")(_find_corner(design, corner))


def delete_from_list(list_, objects):
    """Return list_ with matching objects removed."""
    result = list(_as_list(list_))
    for obj in _as_list(objects):
        while obj in result:
            result.remove(obj)
    return result


def report_object_names(design, objects):
    """Report object names sorted by name."""
    for name in sorted(get_name(design, _as_list(objects))):
        utl.report(name)


def report_object_full_names(design, objects):
    """Report object full names sorted by full name."""
    for name in sorted(get_full_name(design, _as_list(objects))):
        utl.report(name)


def set_global_routing_layer_adjustment(design, layer, adjustment):
    """Set global routing layer capacity adjustment."""
    if adjustment <= 0.0:
        utl.error(utl.GRT, 507, "Layer adjustment must be positive.")

    router = design.getGlobalRouter()
    if layer == "*":
        router.setAdjustment(adjustment)
        return

    if "-" in layer:
        first_layer, last_layer = _get_layer_range(design, layer)
        for layer_idx in range(first_layer, last_layer + 1):
            _check_routing_layer_by_index(design, layer_idx)
            router.addLayerAdjustment(layer_idx, adjustment)
        return

    layer_idx = _get_layer_idx(design, layer)
    _check_routing_layer_by_index(design, layer_idx)
    router.addLayerAdjustment(layer_idx, adjustment)


def set_global_routing_region_adjustment(
    design, region, *, layer, adjustment
):
    """Set a global-routing capacity adjustment for a rectangular region."""
    _require_tech(design, utl.GRT, 47)
    _require_block(design, utl.GRT, 252)
    if len(region) != 4:
        _error(
            utl.GRT,
            50,
            "Command set_global_routing_region_adjustment needs four arguments "
            "to define a region: lower_x lower_y upper_x upper_y.",
        )
    if adjustment <= 0.0:
        _error(utl.GRT, 49, "-adjustment must be positive.")
    layer_idx = _get_layer_idx(design, layer)
    _check_routing_layer_by_index(design, layer_idx)
    lower_x, lower_y, upper_x, upper_y = [
        design.micronToDBU(float(value)) for value in region
    ]
    if lower_x >= upper_x or lower_y >= upper_y:
        _error(utl.GRT, 50, "Region lower coordinates must be below upper coordinates.")
    design.getGlobalRouter().addRegionAdjustment(
        lower_x, lower_y, upper_x, upper_y, layer_idx, float(adjustment)
    )


def set_macro_extension(design, extension):
    """Set global-router macro extension in GCells."""
    _is_positive_int(extension, "macro_extension", utl.GRT, 219)
    design.getGlobalRouter().setMacroExtension(int(extension))


def set_global_routing_random(
    design,
    *,
    seed,
    capacities_perturbation_percentage=0.0,
    perturbation_amount=1,
):
    """Set global-router random perturbation controls."""
    if not isinstance(seed, int) or isinstance(seed, bool):
        _error(utl.GRT, 242, "-seed argument is required.")
    _percent(
        capacities_perturbation_percentage,
        "capacities_perturbation_percentage",
        utl.GRT,
        243,
    )
    _is_positive_int(perturbation_amount, "perturbation_amount", utl.GRT, 244)
    router = design.getGlobalRouter()
    router.setSeed(int(seed))
    router.setCapacitiesPerturbationPercentage(
        float(capacities_perturbation_percentage)
    )
    router.setPerturbationAmount(int(perturbation_amount))


def set_nets_to_route(design, net_names):
    """Restrict global routing to matching nets."""
    _require_block(design, utl.GRT, 252)
    for net in _db_nets_from_patterns(design, net_names):
        design.getGlobalRouter().addNetToRoute(net)


class _Orient(Enum):
    HORZ = 0
    VERT = 1


def define_layer_range(design, layers):
    """Set min/max signal routing layers."""
    lmin, lmax = _get_layer_range(design, layers)
    _check_routing_layer_by_index(design, lmin)
    _check_routing_layer_by_index(design, lmax)

    router = design.getGlobalRouter()
    router.setMinRoutingLayer(lmin)
    router.setMaxRoutingLayer(lmax)

    rtech = design.getTech().getDB().getTech()
    for layer_idx in range(lmin, lmax + 1):
        db_layer = rtech.findRoutingLayer(layer_idx)
        if not _layer_has_tracks(design, db_layer, orient=_Orient.HORZ) and not (
            _layer_has_tracks(design, db_layer, orient=_Orient.VERT)
        ):
            utl.error(utl.GRT, 509, f"Missing track structure for layer {db_layer.getName()}.")


def define_clock_layer_range(design, layers):
    """Set min/max clock routing layers."""
    lmin, lmax = _get_layer_range(design, layers)
    _check_routing_layer_by_index(design, lmin)
    _check_routing_layer_by_index(design, lmax)

    if lmin >= lmax:
        utl.error(
            utl.GRT,
            510,
            "In setting clock layers, min routing layer is greater than max routing layer.",
        )

    router = design.getGlobalRouter()
    router.setMinLayerForClock(lmin)
    router.setMaxLayerForClock(lmax)


def set_routing_layers(design, *, signal=None, clock=None):
    """Set signal and/or clock routing layer ranges."""
    if signal is not None:
        define_layer_range(design, signal)
    if clock is not None:
        define_clock_layer_range(design, clock)


def assign_ndr(design, *, ndr_name="", net_name=""):
    """Assign an existing non-default rule to a net."""
    ndr = design.getBlock().findNonDefaultRule(ndr_name)
    if ndr is None:
        utl.error(utl.GRT, 511, f"No NDR named {ndr_name} found.")
    if net_name == "":
        utl.error(utl.GRT, 513, "No net name specified for ndr.")
    net = design.getBlock().findNet(net_name)
    if net is None:
        utl.error(utl.GRT, 512, f"No net named {net_name} found.")
    net.setNonDefaultRule(ndr)


def create_ndr(design, *, name=None, spacing=None, width=None, via=None):
    """Create a non-default routing rule using direct Python/OpenDB APIs."""
    if name is None or name == "":
        utl.error(utl.ODB, 1004, "name is missing.")
    block = _require_block(design, utl.ODB, 308)
    tech = _require_tech(design, utl.ODB, 1004)
    odb = _odb_module()
    ndr = odb.dbTechNonDefaultRule_create(block, name)
    if ndr is None:
        utl.error(utl.ODB, 1005, f"NonDefaultRule {name} already exists.")

    if spacing is not None:
        values = _split_values(spacing)
        if len(values) != 1 and len(values) % 2 == 1:
            utl.error(utl.ODB, 1006, f"Spacing values [{values}] are malformed.")
        _set_ndr_rules(design, tech, ndr, values, is_spacing=True)

    if width is not None:
        values = _split_values(width)
        if len(values) != 1 and len(values) % 2 == 1:
            utl.error(utl.ODB, 1007, f"Width values [{values}] are malformed.")
        _set_ndr_rules(design, tech, ndr, values, is_spacing=False)

    for via_name in _split_values(via):
        db_via = tech.findVia(via_name)
        if db_via is None:
            utl.error(utl.ODB, 1008, f"Via {via_name} not found, skipping NDR for this via.")
        ndr.addUseVia(db_via)

    for layer in tech.getLayers():
        if _enum_name(layer.getType()) != "ROUTING":
            continue
        rule = ndr.getLayerRule(layer)
        if rule is not None and rule.getWidth() != 0:
            continue
        _warn(
            utl.ODB,
            1003,
            f"({layer.getName()}) layer's width from ({name}) NDR is not defined. "
            f"Using the default value {layer.getWidth() / _dbu_per_micron(design)}",
        )
        _set_ndr_layer_rule(design, tech, ndr, layer.getName(), "*1", is_spacing=False)
    return ndr


def add_global_connection(
    design,
    *,
    net_name=None,
    inst_pattern=None,
    pin_pattern=None,
    power=False,
    ground=False,
    region=None,
):
    """Add a global-connect rule using direct Python/OpenDB APIs."""
    block = _require_block(design, utl.PDN, 1599)
    if net_name is None:
        utl.error(utl.PDN, 1501, "The net option for add_global_connection is required.")
    if pin_pattern is None:
        utl.error(
            utl.PDN,
            1502,
            "The pin_pattern option for add_global_connection is required.",
        )
    if power and ground:
        utl.error(utl.PDN, 1551, "Only power or ground can be specified.")

    net = block.findNet(net_name)
    if net is None:
        net = _odb_module().dbNet_create(block, net_name)
    if power:
        net.setSpecial()
        net.setSigType("POWER")
    elif ground:
        net.setSpecial()
        net.setSigType("GROUND")

    db_region = None
    if region is not None:
        db_region = block.findRegion(region)
        if db_region is None:
            utl.error(utl.PDN, 1504, f"Region {region} not defined.")

    block.addGlobalConnect(db_region, inst_pattern or ".*", pin_pattern, net, True)


def global_connect(design, *, force=False, verbose=False):
    """Apply global-connect rules using direct Python/OpenDB APIs."""
    block = design.getBlock()
    if block is None:
        utl.error(utl.ORD, 37, "No block loaded.")
    return block.globalConnect(bool(force), bool(verbose))


def clear_global_connect(design):
    """Clear global-connect rules using direct OpenDB APIs."""
    block = design.getBlock()
    if block is None:
        utl.error(utl.ORD, 37, "No block loaded.")
    block.clearGlobalConnect()


def report_global_connect(design):
    """Report global-connect rules using direct OpenDB APIs."""
    block = design.getBlock()
    if block is None:
        utl.error(utl.ORD, 37, "No block loaded.")
    block.reportGlobalConnect()


def set_debug_level(design, tool, group, level):
    """Set OpenROAD debug level using a direct Python SWIG API."""
    _openroad_symbol("set_debug_level_py")(tool, group, int(level))


def man(design, name, *, manpath=None, no_pager=False):
    """Display an OpenROAD man page using direct Python file access."""
    if not name:
        utl.error(utl.UTL, 100, "Man page for  is not found.")

    default_manpath = _default_manpath()
    if manpath is not None:
        resolved_manpath = os.path.expanduser(manpath)
        if not _valid_manpath(resolved_manpath):
            print("Using default manpath.")
            resolved_manpath = default_manpath
    else:
        resolved_manpath = default_manpath

    man_name = str(name).replace("::", "_")
    contents = []
    for section in ("cat1", "cat2", "cat3"):
        suffix = section[-1]
        path = os.path.join(resolved_manpath, section, f"{man_name}.{suffix}")
        if not os.path.exists(path):
            continue
        with open(path, encoding="utf-8") as stream:
            content = stream.read()
        contents.append(content)
        _print_man_page(content, no_pager=no_pager)

    if not contents:
        utl.error(utl.UTL, 100, f"Man page for {name} is not found.")
    return "\n".join(contents)


def tee(
    command,
    *args,
    file=None,
    variable=False,
    append=False,
    quiet=False,
    **kwargs,
):
    """Run a Python callable while teeing or redirecting OpenROAD logger output."""
    if file is None and not variable:
        utl.error(utl.UTL, 101, "file or variable is required")
    if file is not None and variable:
        utl.error(utl.UTL, 102, "Only one of file or variable may be specified.")
    if not callable(command):
        utl.error(utl.UTL, 103, "tee command must be a Python callable.")

    if variable:
        _openroad_symbol("tee_string_begin_py")(bool(quiet))
        try:
            result = command(*args, **kwargs)
        except Exception:
            _openroad_symbol("tee_string_end_py")(bool(quiet))
            raise
        stream = _openroad_symbol("tee_string_end_py")(bool(quiet))
        return result, stream

    _openroad_symbol("tee_file_begin_py")(file, bool(append), bool(quiet))
    try:
        return command(*args, **kwargs)
    finally:
        _openroad_symbol("tee_file_end_py")(bool(quiet))


def with_output_to_variable(command, *args, **kwargs):
    """Run a Python callable and return its result plus captured report output."""
    if not callable(command):
        utl.error(utl.STA, 162, "with_output_to_variable command must be a Python callable.")
    _openroad_symbol("tee_string_begin_py")(True)
    try:
        result = command(*args, **kwargs)
    except Exception:
        _openroad_symbol("tee_string_end_py")(True)
        raise
    stream = _openroad_symbol("tee_string_end_py")(True)
    return result, stream


def create_toolbar_button(
    design,
    *,
    name="",
    text=None,
    script=None,
    echo=False,
):
    """Create a GUI toolbar button using direct GUI APIs."""
    if text is None:
        utl.error(utl.GUI, 20, "The -text argument must be specified.")
    if script is None:
        utl.error(utl.GUI, 21, "The -script argument must be specified.")
    return _openroad_symbol("create_toolbar_button_py")(
        "" if name is None else str(name),
        str(text),
        str(script),
        bool(echo),
    )


def create_menu_item(
    design,
    *,
    name="",
    text=None,
    script=None,
    path="",
    shortcut="",
    echo=False,
):
    """Create a GUI menu item using direct GUI APIs."""
    if text is None:
        utl.error(utl.GUI, 26, "The -text argument must be specified.")
    if script is None:
        utl.error(utl.GUI, 27, "The -script argument must be specified.")
    return _openroad_symbol("create_menu_item_py")(
        "" if name is None else str(name),
        "" if path is None else str(path),
        str(text),
        str(script),
        "" if shortcut is None else str(shortcut),
        bool(echo),
    )


def save_image(
    design,
    path,
    *,
    web=False,
    area=None,
    width=None,
    resolution=None,
    display_options=None,
):
    """Save a layout image using direct Python SWIG APIs."""
    dbu_per_micron = _dbu_per_micron(design)
    dbu_per_pixel = 0.0
    if resolution is not None:
        if not isinstance(resolution, (int, float)) or resolution <= 0:
            utl.error(utl.WEB, 24, "resolution must be a positive float.")
        dbu_per_pixel = float(resolution) * dbu_per_micron
        if dbu_per_pixel < 1:
            dbu_per_pixel = 1.0
            res_per_pixel = dbu_per_pixel / dbu_per_micron
            _warn(
                utl.WEB,
                25,
                f"Resolution too high for design, defaulting to {res_per_pixel}um per pixel",
            )

    width_px = 0
    if width is not None:
        if dbu_per_pixel != 0:
            utl.error(utl.WEB, 27, "Cannot set width if resolution has already been specified.")
        if not isinstance(width, int) or isinstance(width, bool) or width <= 0:
            utl.error(utl.WEB, 29, "Specified width must be a positive integer.")
        width_px = int(width)

    image_area = _image_area(area)
    option_names, option_values = _display_option_vectors(display_options)

    if web:
        web_area = image_area
        if any(value != 0 for value in web_area):
            web_area = [round(value * dbu_per_micron) for value in web_area]
        vis_json = ""
        if option_names:
            vis_json = json.dumps(
                {name: bool(value) for name, value in zip(option_names, option_values)},
                separators=(",", ":"),
            )
        _openroad_symbol("save_image_web_py")(
            os.fspath(path),
            int(web_area[0]),
            int(web_area[1]),
            int(web_area[2]),
            int(web_area[3]),
            width_px,
            dbu_per_pixel,
            vis_json,
        )
        return

    _openroad_symbol("save_image_gui_py")(
        os.fspath(path),
        float(image_area[0]),
        float(image_area[1]),
        float(image_area[2]),
        float(image_area[3]),
        width_px,
        dbu_per_pixel,
        option_names,
        option_values,
    )


def fit(design):
    """Fit the current GUI layout view."""
    _openroad_symbol("gui_fit_py")()


def clear_selections(design):
    """Clear GUI selections."""
    _openroad_symbol("gui_clear_selections_py")()


def clear_highlights(design, highlight_group=-1):
    """Clear GUI highlights in a group, or all groups with -1."""
    _openroad_symbol("gui_clear_highlights_py")(int(highlight_group))


def set_display_controls(design, name, display_type="visible", value=True):
    """Set GUI display-control visibility, selectability, or color."""
    _openroad_symbol("gui_set_display_controls_py")(
        str(name), str(display_type), _bool_string(value)
    )


def save_display_controls(design):
    """Save GUI display-control state."""
    _openroad_symbol("gui_save_display_controls_py")()


def restore_display_controls(design):
    """Restore GUI display-control state."""
    _openroad_symbol("gui_restore_display_controls_py")()


def show_widget(design, name):
    """Show a GUI widget by name."""
    _openroad_symbol("gui_show_widget_py")(str(name))


def hide_widget(design, name):
    """Hide a GUI widget by name."""
    _openroad_symbol("gui_hide_widget_py")(str(name))


def select_clockviewer_clock(design, clock, *, depth=0):
    """Select a clock in the GUI Clock Tree Viewer."""
    _openroad_symbol("gui_select_clockviewer_clock_py")(str(clock), int(depth or 0))


def show_worst_path(design, *, setup=True, hold=False):
    """Display the worst setup or hold timing path in the GUI."""
    setup_path = False if hold else bool(setup)
    _openroad_symbol("gui_show_worst_path_py")(setup_path)


def select_marker_category(design, name):
    """Select a GUI marker category when it exists and contains markers."""
    _openroad_symbol("gui_select_marker_category_py")(str(name))


def set_heatmap(design, name, option, value=0.0):
    """Set a GUI heat-map option."""
    if isinstance(value, str):
        _openroad_symbol("gui_set_heatmap_string_py")(str(name), str(option), value)
    else:
        _openroad_symbol("gui_set_heatmap_number_py")(
            str(name), str(option), float(value)
        )


def _bool_string(value):
    if isinstance(value, bool):
        return "true" if value else "false"
    return str(value)


def web_server(design, *, port=0, dir=None, stop=False):
    """Start or stop the embedded OpenROAD web server."""
    if dir is not None:
        _warn(
            utl.WEB,
            37,
            "dir is deprecated and ignored; assets are embedded in the binary.",
        )
    _openroad_symbol("web_server_py")(int(port), bool(stop))


def web_save_report(design, path, *, setup_paths=100, hold_paths=100):
    """Save an OpenROAD web timing/report bundle."""
    _is_positive_int(setup_paths, "setup_paths", utl.WEB, 38)
    _is_positive_int(hold_paths, "hold_paths", utl.WEB, 39)
    _openroad_symbol("web_save_report_py")(
        path, int(setup_paths), int(hold_paths)
    )


def save_clocktree_image(
    design,
    path,
    *,
    clock=None,
    scene=None,
    corner=None,
    width=0,
    height=0,
):
    """Save a clock-tree image using a direct Python SWIG API."""
    if clock is None:
        utl.error(utl.GUI, 88, "-clock is required")
    if scene is not None and corner is not None:
        utl.error(utl.GUI, 89, "Only one of scene or corner may be specified.")
    _openroad_symbol("save_clocktree_image_py")(
        os.fspath(path), clock, scene or corner or "", int(width or 0), int(height or 0)
    )


def save_histogram_image(design, path, *, mode="setup", width=0, height=0):
    """Save a timing histogram image using a direct Python/C++ API."""
    _openroad_symbol("save_histogram_image_py")(
        os.fspath(path), mode or "setup", int(width or 0), int(height or 0)
    )


def save_animated_gif(
    design,
    path=None,
    *,
    start=False,
    add=False,
    end=False,
    area=None,
    width=0,
    resolution=0.0,
    delay=0,
    key=-1,
):
    """Start, add to, or end an animated GIF capture using direct GUI APIs."""
    action_count = int(bool(start)) + int(bool(add)) + int(bool(end))
    if action_count != 1:
        utl.error(utl.GUI, 106, "-start, -end, or -add is required")
    resolution_dbu = 0.0
    if resolution:
        _is_positive_float(resolution, "resolution", utl.GUI, 55)
        resolution_dbu = float(resolution) * _dbu_per_micron(design)
        if resolution_dbu < 1.0:
            resolution_dbu = 1.0
            _warn(
                utl.GUI,
                55,
                f"Resolution too high for design, defaulting to {1.0 / _dbu_per_micron(design)}um per pixel",
            )
    if width:
        if resolution_dbu:
            utl.error(utl.GUI, 99, "Cannot set -width if -resolution has already been specified.")
        _is_positive_int(width, "width", utl.GUI, 105)
    values = [0.0, 0.0, 0.0, 0.0]
    if area is not None:
        values = [float(value) for value in _split_values(area)]
        if len(values) != 4:
            utl.error(utl.GUI, 48, "Area must contain 4 elements.")
    if start:
        if path is None:
            utl.error(utl.GUI, 106, "save_animated_gif start requires a path.")
        return _openroad_symbol("gif_start_py")(os.fspath(path))
    if add:
        _openroad_symbol("gif_add_py")(
            int(key),
            values[0],
            values[1],
            values[2],
            values[3],
            int(width or 0),
            float(resolution_dbu),
            int(delay or 0),
        )
        return None
    _openroad_symbol("gif_end_py")(int(key))
    return None


def focus_net(design, net=None, *, remove=False, clear=False):
    """Add, remove, or clear focused GUI nets using direct Python/C++ APIs."""
    if clear:
        _openroad_symbol("clear_focus_nets_py")()
        return
    block = _require_block(design, utl.GUI, 70)
    if net is None:
        utl.error(utl.GUI, 71, 'Unable to find net "".')
    db_net = block.findNet(net)
    if db_net is None:
        utl.error(utl.GUI, 71, f'Unable to find net "{net}".')
    _openroad_symbol("focus_net_py")(db_net, bool(remove))


def display_timing_cone(design, pin=None, *, fanin=False, fanout=False, off=False):
    """Display or clear a GUI timing cone using direct Python/C++ APIs."""
    if off:
        _openroad_symbol("display_timing_cone_clear_py")()
        return
    _require_block(design, utl.GUI, 67)
    if pin is None:
        utl.error(utl.GUI, 68, "Pin not found.")
    _openroad_symbol("display_timing_cone_py")(pin, bool(fanin), bool(fanout))


def add_label(
    design,
    text,
    *,
    position=None,
    anchor="",
    color="",
    size=0,
    name="",
):
    """Add a GUI label using a direct Python/C++ API."""
    if position is None:
        utl.error(utl.GUI, 46, "-position is required")
    values = _split_values(position)
    if len(values) != 2:
        utl.error(utl.GUI, 47, "-position must contain x and y")
    return _openroad_symbol("add_label_py")(
        float(values[0]),
        float(values[1]),
        text,
        anchor or "",
        color or "",
        int(size or 0),
        name or "",
    )


def make_io_bump_array(
    design,
    *,
    bump=None,
    origin=None,
    rows=None,
    columns=None,
    pitch=None,
    prefix="BUMP_",
):
    """Create an IO bump array using a direct Python/C++ API."""
    bump = _pad_required(bump, "make_io_bump_array", "-bump")
    origin_values = _split_values(_pad_required(origin, "make_io_bump_array", "-origin"))
    rows = _pad_required(rows, "make_io_bump_array", "-rows")
    columns = _pad_required(columns, "make_io_bump_array", "-columns")
    pitch_values = _split_values(_pad_required(pitch, "make_io_bump_array", "-pitch"))
    if len(origin_values) != 2:
        utl.error(utl.PAD, 17, "-origin must be specified as {x y}")
    if len(pitch_values) == 1:
        pitch_values.append(pitch_values[0])
    elif len(pitch_values) != 2:
        utl.error(utl.PAD, 38, "-pitch must be specified as {deltax deltay} or {delta}")
    _openroad_symbol("make_io_bump_array_py")(
        bump,
        float(origin_values[0]),
        float(origin_values[1]),
        int(rows),
        int(columns),
        float(pitch_values[0]),
        float(pitch_values[1]),
        prefix or "BUMP_",
    )


def remove_io_bump_array(design, *, bump=None):
    """Remove an IO bump array using a direct Python/C++ API."""
    bump = _pad_required(bump, "remove_io_bump_array", "-bump")
    _openroad_symbol("remove_io_bump_array_py")(bump)


def remove_io_bump(design, inst):
    """Remove one IO bump instance using a direct Python/C++ API."""
    _openroad_symbol("remove_io_bump_py")(inst)


def assign_io_bump(
    design,
    inst,
    *,
    net=None,
    terminal=None,
    dont_route=False,
):
    """Assign a net or terminal to an IO bump using a direct Python/C++ API."""
    net = _pad_required(net, "assign_io_bump", "-net")
    if dont_route and terminal is not None:
        utl.error(utl.PAD, 114, "-dont_route and -terminal cannot be used together")
    _openroad_symbol("assign_io_bump_py")(inst, net, terminal or "", bool(dont_route))


def make_io_sites(
    design,
    *,
    horizontal_site=None,
    vertical_site=None,
    corner_site=None,
    offset=None,
    rotation=None,
    rotation_horizontal="R0",
    rotation_vertical="R0",
    rotation_corner="R0",
    ring_index=-1,
):
    """Create IO rows/sites using a direct Python/C++ API."""
    if rotation is not None:
        _warn(utl.PAD, 112, "Use of -rotation is deprecated")
        rotation_horizontal = rotation
        rotation_vertical = rotation
        rotation_corner = rotation
    _openroad_symbol("make_io_sites_py")(
        _pad_required(horizontal_site, "make_io_sites", "-horizontal_site"),
        _pad_required(vertical_site, "make_io_sites", "-vertical_site"),
        _pad_required(corner_site, "make_io_sites", "-corner_site"),
        float(_pad_required(offset, "make_io_sites", "-offset")),
        rotation_horizontal or "R0",
        rotation_vertical or "R0",
        rotation_corner or "R0",
        int(ring_index),
    )


def remove_io_rows(design):
    """Remove IO rows using a direct Python/C++ API."""
    _openroad_symbol("remove_io_rows_py")()


def place_corners(design, master, *, ring_index=-1):
    """Place corner pads using a direct Python/C++ API."""
    _openroad_symbol("place_corners_py")(master, int(ring_index))


def place_pad(
    design,
    name,
    *,
    master=None,
    row=None,
    location=None,
    mirror=False,
):
    """Place one pad in an IO row using a direct Python/C++ API."""
    row = _pad_required(row, "place_pad", "-row")
    location = _pad_required(location, "place_pad", "-location")
    _openroad_symbol("place_pad_py")(
        bool(master is not None), master or "", name, row, float(location), bool(mirror)
    )


def place_pads(design, pads, *, row=None, mode="default"):
    """Place multiple pads in an IO row using a direct Python/C++ API."""
    insts = _split_values(pads)
    if len(insts) == 0:
        utl.error(utl.PAD, 39, "place_pads requires a list of instances.")
    row = _pad_required(row, "place_pads", "-row")
    _openroad_symbol("place_pads_py")(insts, row, mode or "default")


def place_io_fill(design, masters, *, row=None, permit_overlaps=None):
    """Place IO filler cells using a direct Python/C++ API."""
    row = _pad_required(row, "place_io_fill", "-row")
    _openroad_symbol("place_io_fill_py")(
        _split_values(masters), row, _split_values(permit_overlaps)
    )


def place_bondpad(
    design,
    ioinsts,
    *,
    bond=None,
    offset=None,
    rotation="R0",
):
    """Place bond pads on IO instances using a direct Python/C++ API."""
    insts = get_cells(design, ioinsts, quiet=True)
    if len(insts) == 0:
        utl.error(utl.PAD, 117, f"No instances matched {_split_values(ioinsts)}")
    bond = _pad_required(bond, "place_bondpad", "-bond")
    offset_values = [0.0, 0.0]
    if offset is not None:
        offset_values = [float(value) for value in _split_values(offset)]
        if len(offset_values) != 2:
            utl.error(utl.PAD, 117, "-offset must contain x and y")
    _openroad_symbol("place_bondpad_py")(
        bond, insts, rotation or "R0", offset_values[0], offset_values[1]
    )


def place_io_terminals(design, inst_terms, *, allow_non_top_layer=False):
    """Place IO terminals for instance pins using a direct Python/C++ API."""
    pins = get_pins(design, inst_terms, quiet=True)
    if len(pins) == 0:
        utl.error(utl.PAD, 8, "place_io_terminals requires at least one terminal")
    _openroad_symbol("place_io_terminals_py")(pins, bool(allow_non_top_layer))


def rdl_route(
    design,
    nets,
    *,
    layer=None,
    bump_via=None,
    pad_via=None,
    width=0.0,
    spacing=0.0,
    turn_penalty=2.0,
    allow45=False,
    max_iterations=10,
):
    """Route RDL nets using a direct Python/C++ API."""
    layer = _pad_required(layer, "rdl_route", "-layer")
    if width:
        _is_positive_float(width, "width", utl.PAD, 105)
    if spacing:
        _is_positive_float(spacing, "spacing", utl.PAD, 105)
    _is_positive_float(turn_penalty, "turn_penalty", utl.PAD, 105)
    _is_positive_int(max_iterations, "max_iterations", utl.PAD, 105)
    _openroad_symbol("rdl_route_py")(
        _split_values(nets),
        layer,
        bump_via or "",
        pad_via or "",
        float(width or 0.0),
        float(spacing or 0.0),
        bool(allow45),
        float(turn_penalty),
        int(max_iterations),
    )


def connect_by_abutment(design):
    """Connect touching pad pins by abutment using a direct Python/C++ API."""
    _openroad_symbol("connect_by_abutment_py")()


def make_fake_io_site(design, *, name=None, width=None, height=None):
    """Create a fake IO site using a direct Python/C++ API."""
    _openroad_symbol("make_fake_io_site_py")(
        _pad_required(name, "make_fake_io_site", "-name"),
        float(_pad_required(width, "make_fake_io_site", "-width")),
        float(_pad_required(height, "make_fake_io_site", "-height")),
    )


def _upf_strip_comments(text):
    result = []
    brace_depth = 0
    in_quote = False
    escaped = False
    at_word_start = True
    index = 0
    while index < len(text):
        char = text[index]
        if escaped:
            result.append(char)
            escaped = False
            at_word_start = False
            index += 1
            continue
        if char == "\\":
            result.append(char)
            escaped = True
            index += 1
            continue
        if char == '"' and brace_depth == 0:
            in_quote = not in_quote
            result.append(char)
            at_word_start = False
            index += 1
            continue
        if not in_quote:
            if char == "{":
                brace_depth += 1
                result.append(char)
                at_word_start = False
                index += 1
                continue
            if char == "}" and brace_depth > 0:
                brace_depth -= 1
                result.append(char)
                at_word_start = False
                index += 1
                continue
            if char == "#" and brace_depth == 0 and at_word_start:
                while result and result[-1] in " \t":
                    result.pop()
                while index < len(text) and text[index] not in "\r\n":
                    index += 1
                if index < len(text) and text[index] == "\r":
                    index += 1
                if index < len(text) and text[index] == "\n":
                    index += 1
                result.append("\n")
                at_word_start = True
                continue
        result.append(char)
        at_word_start = char in " \t\r\n;"
        index += 1
    return "".join(result)


def _upf_join_continuations(text):
    return re.sub(r"\\\r?\n[ \t]*", " ", text)


def _upf_command_strings(text):
    commands = []
    start = 0
    brace_depth = 0
    in_quote = False
    escaped = False
    for index, char in enumerate(text):
        if escaped:
            escaped = False
            continue
        if char == "\\":
            escaped = True
            continue
        if char == '"' and brace_depth == 0:
            in_quote = not in_quote
            continue
        if in_quote:
            continue
        if char == "{":
            brace_depth += 1
        elif char == "}" and brace_depth > 0:
            brace_depth -= 1
        elif char in "\n;" and brace_depth == 0:
            command = text[start:index].strip()
            if command:
                commands.append(command)
            start = index + 1
    command = text[start:].strip()
    if command:
        commands.append(command)
    if brace_depth != 0 or in_quote:
        utl.error(utl.UPF, 78, "Malformed UPF file: unmatched brace or quote.")
    return commands


def _upf_parse_list(text):
    items = []
    token = []
    brace_depth = 0
    in_quote = False
    escaped = False
    index = 0
    while index < len(text):
        char = text[index]
        if escaped:
            token.append(char)
            escaped = False
            index += 1
            continue
        if char == "\\":
            escaped = True
            index += 1
            continue
        if char == '"' and brace_depth == 0:
            in_quote = not in_quote
            index += 1
            continue
        if not in_quote:
            if char == "{":
                if brace_depth > 0:
                    token.append(char)
                brace_depth += 1
                index += 1
                continue
            if char == "}":
                if brace_depth == 0:
                    utl.error(utl.UPF, 78, "Malformed UPF list: unmatched brace.")
                brace_depth -= 1
                if brace_depth > 0:
                    token.append(char)
                index += 1
                continue
            if char.isspace() and brace_depth == 0:
                if token:
                    items.append("".join(token))
                    token = []
                index += 1
                continue
        token.append(char)
        index += 1
    if escaped:
        token.append("\\")
    if brace_depth != 0 or in_quote:
        utl.error(utl.UPF, 78, "Malformed UPF list: unmatched brace or quote.")
    if token:
        items.append("".join(token))
    return items


def _upf_parse_file(file):
    text = os.fspath(file)
    with open(text, encoding="utf-8") as stream:
        contents = stream.read()
    contents = _upf_join_continuations(_upf_strip_comments(contents))
    return [_upf_parse_list(command) for command in _upf_command_strings(contents)]


def _upf_command_options(command, option_names, flag_names, repeat_option_names=None):
    repeat_option_names = repeat_option_names or set()
    args = []
    options = {}
    flags = set()
    index = 1
    while index < len(command):
        word = command[index]
        if word in flag_names:
            flags.add(word[1:])
            index += 1
        elif word in option_names:
            if index + 1 >= len(command):
                utl.error(utl.UPF, 78, f"{command[0]} {word} requires a value.")
            key = word[1:]
            if word in repeat_option_names:
                options.setdefault(key, []).append(command[index + 1])
            else:
                options[key] = command[index + 1]
            index += 2
        elif word.startswith("-"):
            utl.error(utl.UPF, 78, f"Unsupported {command[0]} option {word}.")
        else:
            args.append(word)
            index += 1
    return args, options, flags


def _upf_one_arg(command, args):
    if len(args) != 1:
        utl.error(utl.UPF, 78, f"{command} requires exactly one positional argument.")
    return args[0]


def _upf_list_entries(value):
    if value is None:
        return None
    values = value if isinstance(value, list) else [value]
    return [_upf_parse_list(item) for item in values]


def _upf_words(value):
    if value is None:
        return None
    return _upf_parse_list(value)


def _dispatch_upf_command(design, command):
    name = command[0]
    if name == "create_power_domain":
        args, options, flags = _upf_command_options(command, {"-elements"}, set())
        create_power_domain(
            design, _upf_one_arg(name, args), elements=_upf_words(options.get("elements"))
        )
    elif name == "create_logic_port":
        args, options, flags = _upf_command_options(command, {"-direction"}, set())
        create_logic_port(
            design, _upf_one_arg(name, args), direction=options.get("direction", "")
        )
    elif name == "create_power_switch":
        args, options, flags = _upf_command_options(
            command,
            {
                "-domain",
                "-output_supply_port",
                "-input_supply_port",
                "-control_port",
                "-ack_port",
                "-on_state",
            },
            set(),
            {"-input_supply_port", "-control_port", "-ack_port", "-on_state"},
        )
        create_power_switch(
            design,
            _upf_one_arg(name, args),
            domain=options.get("domain", ""),
            output_supply_port=options.get("output_supply_port"),
            input_supply_port=_upf_list_entries(options.get("input_supply_port")),
            control_port=_upf_list_entries(options.get("control_port")),
            ack_port=_upf_list_entries(options.get("ack_port")),
            on_state=_upf_list_entries(options.get("on_state")),
        )
    elif name == "set_isolation":
        args, options, flags = _upf_command_options(
            command,
            {
                "-domain",
                "-applies_to",
                "-clamp_value",
                "-isolation_signal",
                "-isolation_sense",
                "-location",
            },
            {"-update"},
        )
        set_isolation(
            design,
            _upf_one_arg(name, args),
            domain=options.get("domain"),
            applies_to=options.get("applies_to", ""),
            clamp_value=options.get("clamp_value", ""),
            isolation_signal=options.get("isolation_signal", ""),
            isolation_sense=options.get("isolation_sense"),
            location=options.get("location"),
            update="update" in flags,
        )
    elif name == "use_interface_cell":
        args, options, flags = _upf_command_options(
            command, {"-domain", "-strategy", "-lib_cells"}, set()
        )
        use_interface_cell(
            design,
            _upf_one_arg(name, args),
            domain=options.get("domain"),
            strategy=_upf_words(options.get("strategy")),
            lib_cells=_upf_words(options.get("lib_cells")),
        )
    elif name == "set_domain_area":
        args, options, flags = _upf_command_options(command, {"-area"}, set())
        set_domain_area(
            design, _upf_one_arg(name, args), area=_upf_words(options.get("area"))
        )
    elif name == "map_power_switch":
        args, options, flags = _upf_command_options(
            command, {"-switch_name_list", "-lib_cells", "-port_map"}, set()
        )
        switch_name_list = args[0] if args else options.get("switch_name_list")
        if switch_name_list is None:
            utl.error(utl.UPF, 78, "map_power_switch requires switch_name_list.")
        map_power_switch(
            design,
            _upf_words(switch_name_list),
            lib_cells=_upf_words(options.get("lib_cells")),
            port_map=_upf_list_entries(options.get("port_map")),
        )
    elif name == "set_level_shifter":
        args, options, flags = _upf_command_options(
            command,
            {
                "-domain",
                "-elements",
                "-exclude_elements",
                "-source",
                "-sink",
                "-use_functional_equivalence",
                "-use_equivalence",
                "-applies_to",
                "-applies_to_boundary",
                "-rule",
                "-threshold",
                "-location",
                "-input_supply",
                "-output_supply",
                "-internal_supply",
                "-name_prefix",
                "-name_suffix",
                "-instance",
            },
            {"-update", "-no_shift", "-force_shift"},
        )
        set_level_shifter(
            design,
            _upf_one_arg(name, args),
            domain=options.get("domain", ""),
            elements=_upf_words(options.get("elements")),
            exclude_elements=_upf_words(options.get("exclude_elements")),
            source=options.get("source", ""),
            sink=options.get("sink", ""),
            use_functional_equivalence=options.get(
                "use_functional_equivalence", "TRUE"
            ),
            applies_to=options.get("applies_to", ""),
            applies_to_boundary=options.get("applies_to_boundary", ""),
            rule=options.get("rule", ""),
            threshold=options.get("threshold", ""),
            no_shift="no_shift" in flags,
            force_shift="force_shift" in flags,
            location=options.get("location", ""),
            input_supply=options.get("input_supply", ""),
            output_supply=options.get("output_supply", ""),
            internal_supply=options.get("internal_supply", ""),
            name_prefix=options.get("name_prefix", ""),
            name_suffix=options.get("name_suffix", ""),
            instance=_upf_list_entries(options.get("instance")),
            update="update" in flags,
            use_equivalence=options.get("use_equivalence"),
        )
    elif name == "set_domain_voltage":
        args, options, flags = _upf_command_options(
            command, {"-domain", "-voltage"}, set()
        )
        set_domain_voltage(
            design,
            domain=options.get("domain", args[0] if args else ""),
            voltage=options.get("voltage", args[1] if len(args) > 1 else 0.0),
        )
    elif name == "set_level_shifter_cell":
        args, options, flags = _upf_command_options(
            command,
            {"-level_shifter", "-cell_name", "-input_port", "-output_port"},
            set(),
        )
        set_level_shifter_cell(
            design,
            level_shifter=options.get("level_shifter", args[0] if args else ""),
            cell_name=options.get("cell_name", args[1] if len(args) > 1 else ""),
            input_port=options.get("input_port", ""),
            output_port=options.get("output_port", ""),
        )
    else:
        utl.error(utl.UPF, 78, f"Unsupported read_upf command '{name}'.")


def read_upf(design, *, file=None):
    """Read a UPF command file through direct Python APIs, without Tcl source."""
    _require_block(design, utl.UPF, 34)
    if file is None:
        utl.error(utl.UPF, 78, "The -file argument is required for the read_upf command.")
    command_count = 0
    for command in _upf_parse_file(file):
        if not command:
            continue
        _dispatch_upf_command(design, command)
        command_count += 1
    return command_count


def write_upf(design, file):
    """Write UPF state using a direct Python/C++ API."""
    _require_block(design, utl.UPF, 34)
    _openroad_symbol("upf_write_upf_py")(os.fspath(file))


def create_power_domain(design, name, *, elements=None):
    """Create a UPF power domain using direct Python/C++ APIs."""
    _require_block(design, utl.UPF, 34)
    _openroad_symbol("upf_create_power_domain_py")(name)
    for element in _split_values(elements):
        _openroad_symbol("upf_update_power_domain_py")(name, element)


def create_logic_port(design, port_name, *, direction=""):
    """Create a UPF logic port using a direct Python/C++ API."""
    _require_block(design, utl.UPF, 34)
    _openroad_symbol("upf_create_logic_port_py")(port_name, direction or "")


def create_power_switch(
    design,
    name,
    *,
    domain="",
    output_supply_port=None,
    input_supply_port=None,
    control_port=None,
    ack_port=None,
    on_state=None,
):
    """Create a UPF power switch using direct Python/C++ APIs."""
    _require_block(design, utl.UPF, 34)
    _openroad_symbol("upf_create_power_switch_py")(name, domain or "")
    if output_supply_port is not None:
        port, supply_net = _upf_list_arg(output_supply_port, 2)
        _openroad_symbol("upf_update_power_switch_output_py")(name, port, supply_net)
    for entry in _upf_entries(input_supply_port):
        port, supply_net = _upf_list_arg(entry, 2)
        _openroad_symbol("upf_update_power_switch_input_py")(name, port, supply_net)
    for entry in _upf_entries(control_port):
        port, net = _upf_list_arg(entry, 2)
        _openroad_symbol("upf_update_power_switch_control_py")(name, port, net)
    for entry in _upf_entries(ack_port):
        port, net, boolean = _upf_list_arg(entry, 3)
        _openroad_symbol("upf_update_power_switch_ack_py")(name, port, net, boolean)
    for entry in _upf_entries(on_state):
        state, input_supply, boolean = _upf_list_arg(entry, 3)
        _openroad_symbol("upf_update_power_switch_on_py")(
            name, state, input_supply, boolean
        )


def set_isolation(
    design,
    name,
    *,
    domain=None,
    applies_to="",
    clamp_value="",
    isolation_signal="",
    isolation_sense=None,
    location=None,
    update=False,
):
    """Create or update a UPF isolation strategy using a direct Python/C++ API."""
    _require_block(design, utl.UPF, 34)
    if domain is None:
        utl.error(utl.UPF, 73, "-domain is required for set_isolation")
    if not update:
        isolation_sense = "high" if isolation_sense is None else isolation_sense
        location = "self" if location is None else location
    _openroad_symbol("upf_set_isolation_py")(
        name,
        domain,
        bool(update),
        applies_to or "",
        str(clamp_value) if clamp_value is not None else "",
        isolation_signal or "",
        isolation_sense or "",
        location or "",
    )


def use_interface_cell(
    design,
    interface_implementation_name,
    *,
    domain=None,
    strategy=None,
    lib_cells=None,
):
    """Assign UPF interface cells using direct Python/C++ APIs."""
    _require_block(design, utl.UPF, 34)
    if domain is None:
        utl.error(utl.UPF, 75, "-domain is required for use_interface_cell")
    if strategy is None:
        utl.error(utl.UPF, 76, "-strategy is required for use_interface_cell")
    if lib_cells is None:
        utl.error(utl.UPF, 77, "-lib_cells is required for use_interface_cell")
    for strat in _split_values(strategy):
        for cell in _split_values(lib_cells):
            _openroad_symbol("upf_use_interface_cell_py")(domain, strat, cell)


def set_domain_area(design, domain_name, *, area=None):
    """Set a UPF domain area using a direct Python/C++ API."""
    _require_block(design, utl.UPF, 34)
    if area is None:
        utl.error(utl.UPF, 37, "please define area")
    values = [float(value) for value in _split_values(area)]
    if len(values) != 4:
        utl.error(utl.UPF, 36, "-area is a list of 4 coordinates")
    if any(value <= 0.0 for value in values):
        utl.error(utl.UPF, 36, "-area coordinates must be positive")
    _openroad_symbol("upf_set_domain_area_py")(domain_name, *values)


def map_power_switch(
    design,
    switch_name_list,
    *,
    lib_cells=None,
    port_map=None,
):
    """Map UPF power switches to library cells using direct Python/C++ APIs."""
    _require_block(design, utl.UPF, 34)
    switches = _split_values(switch_name_list)
    cells = _split_values(lib_cells)
    for index, switch in enumerate(switches):
        cell = cells[index] if index < len(cells) else ""
        _openroad_symbol("upf_set_power_switch_cell_py")(switch, cell)
        for entry in _upf_entries(port_map):
            model_port, switch_port = _upf_exact_list_arg(entry, 2, utl.UPF, 40)
            _openroad_symbol("upf_set_power_switch_port_map_py")(
                switch, model_port, switch_port
            )


def set_level_shifter(
    design,
    name,
    *,
    domain="",
    elements=None,
    exclude_elements=None,
    source="",
    sink="",
    use_functional_equivalence="TRUE",
    applies_to="",
    applies_to_boundary="",
    rule="",
    threshold="",
    no_shift=False,
    force_shift=False,
    location="",
    input_supply="",
    output_supply="",
    internal_supply="",
    name_prefix="",
    name_suffix="",
    instance=None,
    update=False,
    use_equivalence=None,
):
    """Create or update a UPF level shifter using direct Python/C++ APIs."""
    _require_block(design, utl.UPF, 34)
    if use_equivalence is not None:
        _warn(
            utl.UPF,
            57,
            "-use_equivalence is deprecated in UPF and not supported in OpenROAD",
        )
    ok = _openroad_symbol("upf_create_or_update_level_shifter_py")(
        name,
        domain or "",
        source or "",
        sink or "",
        use_functional_equivalence or "TRUE",
        applies_to or "",
        applies_to_boundary or "",
        rule or "",
        str(threshold) if threshold is not None else "",
        "1" if no_shift else "",
        "1" if force_shift else "",
        location or "",
        input_supply or "",
        output_supply or "",
        internal_supply or "",
        name_prefix or "",
        name_suffix or "",
        bool(update),
    )
    if not ok:
        return
    for element in _split_values(elements):
        _openroad_symbol("upf_add_level_shifter_element_py")(name, element)
    for element in _split_values(exclude_elements):
        _openroad_symbol("upf_exclude_level_shifter_element_py")(name, element)
    for entry in _upf_entries(instance):
        inst_name, port_name = _upf_list_arg(entry, 2)
        _openroad_symbol("upf_handle_level_shifter_instance_py")(
            name, inst_name, port_name
        )


def set_domain_voltage(design, *, domain="", voltage=0.0):
    """Set a UPF domain voltage using a direct Python/C++ API."""
    _require_block(design, utl.UPF, 34)
    _openroad_symbol("upf_set_domain_voltage_py")(domain or "", float(voltage))


def set_level_shifter_cell(
    design,
    *,
    level_shifter="",
    cell_name="",
    input_port="",
    output_port="",
):
    """Set a UPF level shifter cell using a direct Python/C++ API."""
    _require_block(design, utl.UPF, 34)
    _openroad_symbol("upf_set_level_shifter_cell_py")(
        level_shifter or "", cell_name or "", input_port or "", output_port or ""
    )


def select(
    design,
    *,
    type=None,
    name="",
    case_insensitive=False,
    highlight=-1,
    filter=None,
):
    """Select or highlight GUI objects using a direct Python SWIG API."""
    attribute = ""
    value = ""
    if filter is not None:
        parts = str(filter).split("=", 1)
        if len(parts) != 2:
            utl.error(utl.GUI, 56, "Invalid syntax for -filter. Use -filter attribute=value.")
        attribute, value = parts
    return _openroad_symbol("select_py")(
        type or "",
        name or "",
        attribute,
        value,
        not bool(case_insensitive),
        int(highlight),
    )


def rtl_macro_placer(
    design,
    *,
    max_num_macro=0,
    min_num_macro=0,
    max_num_inst=0,
    min_num_inst=0,
    tolerance=0.1,
    max_num_level=2,
    coarsening_ratio=10.0,
    large_net_threshold=50,
    halo_width=None,
    halo_height=None,
    fence_lx=0.0,
    fence_ly=0.0,
    fence_ux=0.0,
    fence_uy=0.0,
    area_weight=0.1,
    outline_weight=100.0,
    wirelength_weight=100.0,
    guidance_weight=10.0,
    fence_weight=10.0,
    boundary_weight=50.0,
    notch_weight=50.0,
    macro_blockage_weight=None,
    soft_blockage_weight=10.0,
    target_util=0.25,
    min_ar=0.33,
    report_directory="hier_rtlmp",
    write_macro_placement=None,
    keep_clustering_data=False,
):
    """Run RTL macro placement using direct Python/C++ APIs."""
    if macro_blockage_weight is not None:
        if soft_blockage_weight != 10.0:
            utl.error(
                utl.MPL,
                69,
                "Cannot set macro_blockage_weight along with soft_blockage_weight.",
            )
        _warn(
            utl.MPL,
            70,
            "macro_blockage_weight is deprecated, use soft_blockage_weight instead.",
        )
        soft_blockage_weight = macro_blockage_weight

    has_halo = halo_width is not None or halo_height is not None
    if has_halo:
        if halo_width is None:
            halo_width = halo_height
        if halo_height is None:
            halo_height = halo_width
    else:
        halo_width = 0.0
        halo_height = 0.0

    os.makedirs(report_directory, exist_ok=True)
    return bool(
        _openroad_symbol("rtl_macro_placer_py")(
            int(max_num_macro),
            int(min_num_macro),
            int(max_num_inst),
            int(min_num_inst),
            float(tolerance),
            int(max_num_level),
            float(coarsening_ratio),
            int(large_net_threshold),
            bool(has_halo),
            float(halo_width),
            float(halo_height),
            float(fence_lx),
            float(fence_ly),
            float(fence_ux),
            float(fence_uy),
            float(area_weight),
            float(outline_weight),
            float(wirelength_weight),
            float(guidance_weight),
            float(fence_weight),
            float(boundary_weight),
            float(notch_weight),
            float(soft_blockage_weight),
            float(target_util),
            float(min_ar),
            os.fspath(report_directory),
            "" if write_macro_placement is None else os.fspath(write_macro_placement),
            bool(keep_clustering_data),
        )
    )


def place_macro(
    design,
    *,
    macro_name=None,
    location=None,
    orientation="R0",
    exact=False,
    allow_overlap=False,
):
    """Place a macro instance using a direct Python/C++ API."""
    if macro_name is None:
        utl.error(utl.MPL, 19, "-macro_name is required.")
    macro = _find_macro_inst(design, macro_name)
    values = _split_values(location)
    if location is None:
        utl.error(utl.MPL, 22, "-location is required.")
    if len(values) != 2:
        utl.error(utl.MPL, 12, "-location is not a list of 2 values.")
    _openroad_symbol("place_macro_py")(
        macro,
        float(values[0]),
        float(values[1]),
        orientation or "R0",
        bool(exact),
        bool(allow_overlap),
    )


def set_macro_guidance_region(design, *, macro_name=None, region=None):
    """Set a macro guidance region using a direct Python/C++ API."""
    if macro_name is None:
        utl.error(utl.MPL, 43, "-macro_name is required.")
    macro = _find_macro_inst(design, macro_name)
    if region is None:
        utl.error(utl.MPL, 30, "-region is required.")
    values = [float(value) for value in _split_values(region)]
    if len(values) != 4:
        utl.error(utl.MPL, 31, "-region must be a list of 4 values.")
    x1, y1, x2, y2 = values
    if x1 > x2:
        utl.error(utl.MPL, 32, "Invalid region: x1 > x2.")
    if y1 > y2:
        utl.error(utl.MPL, 33, "Invalid region: y1 > y2.")
    _openroad_symbol("set_macro_guidance_region_py")(macro, x1, y1, x2, y2)


def set_macro_base_halo(design, halo):
    """Set the default macro halo using a direct Python/C++ API."""
    _require_block(design, utl.MPL, 1)
    left, bottom, right, top = _parse_mpl_halo(halo)
    _openroad_symbol("set_macro_base_halo_py")(left, bottom, right, top)


def set_macro_halo(design, *, macro_name=None, halo=None):
    """Set a per-macro halo using a direct Python/C++ API."""
    if macro_name is None:
        utl.error(utl.MPL, 48, "-macro_name is required.")
    macro = _find_macro_inst(design, macro_name)
    if halo is None:
        utl.error(utl.MPL, 38, "-halo is required.")
    left, bottom, right, top = _parse_mpl_halo(halo)
    _openroad_symbol("set_macro_halo_py")(macro, left, bottom, right, top)


def block_macro_channels(design):
    """Block macro channels using a direct Python/C++ API."""
    _require_block(design, utl.MPL, 77)
    _openroad_symbol("block_macro_channels_py")()


def write_abstract_lef(
    design,
    filename,
    *,
    bloat_factor=10,
    bloat_occupied_layers=False,
):
    """Write abstract LEF using a direct Python SWIG API."""
    if bloat_factor is not None and bloat_occupied_layers:
        utl.error(
            utl.ORD,
            1050,
            "Options bloat_factor and bloat_occupied_layers are both set.",
        )
    _openroad_symbol("write_abstract_lef_py")(
        filename, int(bloat_factor or 10), bool(bloat_occupied_layers)
    )


def write_cdl(design, filename, *, masters=None, include_fillers=False):
    """Write CDL using a direct Python SWIG API."""
    if masters is None:
        utl.error(utl.ORD, 1013, "masters is required.")
    _openroad_symbol("write_cdl_py")(
        filename, _split_values(masters), bool(include_fillers)
    )


def write_lef(design, filename):
    """Write LEF using a direct Python SWIG API."""
    _openroad_symbol("write_lef_py")(os.fspath(filename))


def read_3dbv(design, filename):
    """Read a 3DBV file using a direct Python SWIG API."""
    path = os.fspath(filename)
    if not os.path.exists(path):
        utl.error(utl.ORD, 70, f"{path} does not exist.")
    if not os.access(path, os.R_OK):
        utl.error(utl.ORD, 71, f"{path} is not readable.")
    _openroad_symbol("read_3dbv_py")(path)


def write_3dbv(design, filename):
    """Write a 3DBV file using a direct Python SWIG API."""
    _openroad_symbol("write_3dbv_py")(os.fspath(filename))


def read_3dbx(design, filename):
    """Read a 3DBX file using a direct Python SWIG API."""
    path = os.fspath(filename)
    if not os.path.exists(path):
        utl.error(utl.ORD, 72, f"{path} does not exist.")
    if not os.access(path, os.R_OK):
        utl.error(utl.ORD, 73, f"{path} is not readable.")
    _openroad_symbol("read_3dbx_py")(path)


def write_3dbx(design, filename):
    """Write a 3DBX file using a direct Python SWIG API."""
    _openroad_symbol("write_3dbx_py")(os.fspath(filename))


def read_3dblox_bmap(design, filename):
    """Read a 3DBlox bump-map file using a direct Python SWIG API."""
    path = os.fspath(filename)
    if not os.path.exists(path):
        utl.error(utl.ORD, 74, f"{path} does not exist.")
    if not os.access(path, os.R_OK):
        utl.error(utl.ORD, 75, f"{path} is not readable.")
    _openroad_symbol("read_3dblox_bmap_py")(path)


def check_3dblox(design):
    """Check 3DBlox state using a direct Python SWIG API."""
    _openroad_symbol("check_3dblox_py")()


def write_verilog(
    design,
    filename,
    *,
    include_pwr_gnd=False,
    remove_cells=None,
    sort=False,
    nohex=False,
    nodec=False,
):
    """Write Verilog using a direct Python SWIG API."""
    if sort:
        _warn(utl.STA, 2065, "The -sort flag is ignored.")
    if nohex:
        _warn(utl.STA, 2066, "The -nohex flag is ignored.")
    if nodec:
        _warn(utl.STA, 2067, "The -nodec flag is ignored.")
    _openroad_symbol("write_verilog_py")(
        os.fspath(filename), bool(include_pwr_gnd), _split_values(remove_cells)
    )


def get_clocks(
    design,
    patterns=None,
    *,
    regexp=False,
    nocase=False,
    quiet=False,
    filter=None,
):
    """Return clock names matching the supplied patterns."""
    if filter is not None:
        utl.error(utl.STA, 352, "get_clocks filter is not implemented in Python yet.")
    if patterns is None:
        patterns = "*"
    return list(
        _openroad_symbol("get_clocks_py")(
            _split_values(patterns), bool(regexp), bool(nocase), bool(quiet)
        )
    )


def get_cells(
    design,
    patterns=None,
    *,
    hierarchical=False,
    hier=False,
    hsc=None,
    filter=None,
    regexp=False,
    nocase=False,
    quiet=False,
    of_objects=None,
):
    """Return design instance names matching the supplied patterns."""
    if hsc is not None:
        utl.error(utl.STA, 355, "get_cells hsc is not implemented in Python yet.")
    if filter is not None:
        utl.error(utl.STA, 356, "get_cells filter is not implemented in Python yet.")
    if of_objects is not None:
        utl.error(utl.STA, 357, "get_cells of_objects is not implemented in Python yet.")
    if patterns is None:
        patterns = "*"
    return list(
        _openroad_symbol("get_cells_py")(
            _split_values(patterns),
            bool(hierarchical or hier),
            bool(regexp),
            bool(nocase),
            bool(quiet),
        )
    )


def get_lib_cells(
    design,
    patterns=None,
    *,
    hsc=None,
    regexp=False,
    nocase=False,
    quiet=False,
    filter=None,
    of_objects=None,
):
    """Return Liberty cell names as lib/cell strings."""
    if hsc is not None:
        utl.error(utl.STA, 358, "get_lib_cells hsc is not implemented in Python yet.")
    if filter is not None:
        utl.error(utl.STA, 359, "get_lib_cells filter is not implemented in Python yet.")
    if of_objects is not None:
        utl.error(
            utl.STA,
            360,
            "get_lib_cells of_objects is not implemented in Python yet.",
        )
    if patterns is None:
        patterns = "*"
    return list(
        _openroad_symbol("get_lib_cells_py")(
            _split_values(patterns), bool(regexp), bool(nocase), bool(quiet)
        )
    )


def get_lib_cell(design, patterns=None, **kwargs):
    """Alias for get_lib_cells."""
    return get_lib_cells(design, patterns, **kwargs)


def get_lib_pins(
    design,
    patterns=None,
    *,
    hsc=None,
    regexp=False,
    nocase=False,
    quiet=False,
    filter=None,
    of_objects=None,
):
    """Return Liberty pin names as lib/cell/pin strings."""
    if hsc is not None:
        utl.error(utl.STA, 370, "get_lib_pins hsc is not implemented in Python yet.")
    if filter is not None:
        utl.error(utl.STA, 371, "get_lib_pins filter is not implemented in Python yet.")
    if of_objects is not None:
        if patterns is not None:
            utl.error(
                utl.STA,
                372,
                "get_lib_pins patterns with of_objects is not implemented in Python yet.",
            )
        patterns = [f"{cell}/*" for cell in _split_values(of_objects)]
    if patterns is None:
        patterns = "*/*/*"
    return list(
        _openroad_symbol("get_lib_pins_py")(
            _split_values(patterns), bool(regexp), bool(nocase), bool(quiet)
        )
    )


def get_lib_pin(design, patterns=None, **kwargs):
    """Alias for get_lib_pins."""
    return get_lib_pins(design, patterns, **kwargs)


def get_libs(
    design,
    patterns=None,
    *,
    regexp=False,
    nocase=False,
    quiet=False,
    filter=None,
):
    """Return Liberty library names."""
    if filter is not None:
        utl.error(utl.STA, 361, "get_libs filter is not implemented in Python yet.")
    if patterns is None:
        patterns = "*"
    return list(
        _openroad_symbol("get_libs_py")(
            _split_values(patterns), bool(regexp), bool(nocase), bool(quiet)
        )
    )


def get_lib(design, patterns=None, **kwargs):
    """Alias for get_libs."""
    return get_libs(design, patterns, **kwargs)


def get_nets(
    design,
    patterns=None,
    *,
    hierarchical=False,
    hier=False,
    hsc=None,
    regexp=False,
    nocase=False,
    quiet=False,
    filter=None,
    of_objects=None,
):
    """Return net names matching the supplied patterns."""
    if hsc is not None:
        utl.error(utl.STA, 362, "get_nets hsc is not implemented in Python yet.")
    if filter is not None:
        utl.error(utl.STA, 363, "get_nets filter is not implemented in Python yet.")
    if of_objects is not None:
        utl.error(utl.STA, 364, "get_nets of_objects is not implemented in Python yet.")
    if patterns is None:
        patterns = "*"
    return list(
        _openroad_symbol("get_nets_py")(
            _split_values(patterns),
            bool(hierarchical or hier),
            bool(regexp),
            bool(nocase),
            bool(quiet),
        )
    )


def get_net(design, patterns=None, **kwargs):
    """Alias for get_nets."""
    return get_nets(design, patterns, **kwargs)


def get_pins(
    design,
    patterns=None,
    *,
    hierarchical=False,
    hier=False,
    hsc=None,
    regexp=False,
    nocase=False,
    quiet=False,
    filter=None,
    of_objects=None,
):
    """Return pin names matching the supplied patterns."""
    if hsc is not None:
        utl.error(utl.STA, 365, "get_pins hsc is not implemented in Python yet.")
    if filter is not None:
        utl.error(utl.STA, 366, "get_pins filter is not implemented in Python yet.")
    if of_objects is not None:
        utl.error(utl.STA, 367, "get_pins of_objects is not implemented in Python yet.")
    if patterns is None:
        patterns = "*"
    return list(
        _openroad_symbol("get_pins_py")(
            _split_values(patterns),
            bool(hierarchical or hier),
            bool(regexp),
            bool(nocase),
            bool(quiet),
        )
    )


def get_pin(design, patterns=None, **kwargs):
    """Alias for get_pins."""
    return get_pins(design, patterns, **kwargs)


def get_ports(
    design,
    patterns=None,
    *,
    regexp=False,
    nocase=False,
    quiet=False,
    filter=None,
    of_objects=None,
):
    """Return top-level port names matching the supplied patterns."""
    if filter is not None:
        utl.error(utl.STA, 368, "get_ports filter is not implemented in Python yet.")
    if of_objects is not None:
        utl.error(utl.STA, 369, "get_ports of_objects is not implemented in Python yet.")
    if patterns is None:
        patterns = "*"
    return list(
        _openroad_symbol("get_ports_py")(
            _split_values(patterns), bool(regexp), bool(nocase), bool(quiet)
        )
    )


def get_port(design, patterns=None, **kwargs):
    """Alias for get_ports."""
    return get_ports(design, patterns, **kwargs)


def make_instance(design, inst_path, lib_cell):
    """Create an instance using direct OpenSTA network-edit APIs."""
    return _openroad_symbol("make_instance_py")(str(inst_path), str(lib_cell))


def make_net(design, net_path):
    """Create a net using direct OpenSTA network-edit APIs."""
    return _openroad_symbol("make_net_py")(str(net_path))


def make_port(design, port_name, direction):
    """Create a top-level port/pin using direct OpenSTA network-edit APIs."""
    return _openroad_symbol("make_port_py")(str(port_name), str(direction))


def connect_pin(design, net, pin):
    """Connect a pin to a net using direct OpenSTA network-edit APIs."""
    return bool(_openroad_symbol("connect_pin_py")(str(net), str(pin)))


def disconnect_pin(design, net, pin):
    """Disconnect one pin, or '-all' pins, from a net using direct OpenSTA APIs."""
    return bool(_openroad_symbol("disconnect_pin_py")(str(net), str(pin)))


def delete_instance(design, instance):
    """Delete an instance using direct OpenSTA network-edit APIs."""
    return bool(_openroad_symbol("delete_instance_py")(str(instance)))


def delete_net(design, net):
    """Delete a net using direct OpenSTA network-edit APIs."""
    return bool(_openroad_symbol("delete_net_py")(str(net)))


def replace_cell(design, instance, lib_cell):
    """Replace an instance cell after OpenSTA equivalent-port checks."""
    return bool(_openroad_symbol("replace_cell_py")(str(instance), str(lib_cell)))


def get_name(design, objects, *, object_type=None):
    """Return object name(s) using direct OpenSTA/OpenROAD object lookup."""
    if isinstance(objects, (list, tuple)):
        return [
            _openroad_symbol("get_name_py")(str(obj), object_type or "")
            for obj in objects
        ]
    return _openroad_symbol("get_name_py")(str(objects), object_type or "")


def get_full_name(design, objects, *, object_type=None):
    """Return object full-name(s) using direct OpenSTA/OpenROAD object lookup."""
    if isinstance(objects, (list, tuple)):
        return [
            _openroad_symbol("get_full_name_py")(str(obj), object_type or "")
            for obj in objects
        ]
    return _openroad_symbol("get_full_name_py")(str(objects), object_type or "")


def get_property(design, object, property, *, object_type=None, quiet=False):
    """Return an OpenSTA object property using direct C++ property registries."""
    values = list(
        _openroad_symbol("get_property_py")(
            str(object), str(property), object_type or "", bool(quiet)
        )
    )
    if property in ["sources", "pins", "clocks", "paths"]:
        return values
    if len(values) == 0:
        return None
    if len(values) == 1:
        return values[0]
    return values


def define_corners(design, corners):
    """Define timing corners/scenes using a direct Python SWIG API."""
    corner_names = _split_values(corners)
    if len(corner_names) == 0:
        utl.error(utl.STA, 577, "define_corners must define at least one corner.")
    _openroad_symbol("define_corners_py")(corner_names)


def define_scene(
    design,
    name,
    *,
    mode=None,
    liberty=None,
    liberty_min=None,
    liberty_max=None,
    spef=None,
    spef_min=None,
    spef_max=None,
):
    """Define a timing scene using direct OpenSTA APIs."""
    if liberty is not None:
        liberty_min_files = _split_values(liberty)
        liberty_max_files = list(liberty_min_files)
    else:
        if liberty_min is None or liberty_max is None:
            utl.error(
                utl.STA,
                483,
                "-liberty or -liberty_min and -liberty_max are required arguments.",
            )
        liberty_min_files = _split_values(liberty_min)
        liberty_max_files = _split_values(liberty_max)

    if spef is not None:
        spef_min_file = os.fspath(spef)
        spef_max_file = os.fspath(spef)
    elif spef_min is not None and spef_max is not None:
        spef_min_file = os.fspath(spef_min)
        spef_max_file = os.fspath(spef_max)
    elif spef_min is not None or spef_max is not None:
        utl.error(utl.STA, 484, "-spef_min and -spef_max are required arguments.")
    else:
        spef_min_file = ""
        spef_max_file = ""

    return _openroad_symbol("define_scene_py")(
        str(name),
        "" if mode is None else str(mode),
        [os.fspath(path) for path in liberty_min_files],
        [os.fspath(path) for path in liberty_max_files],
        spef_min_file,
        spef_max_file,
    )


def get_scenes(design):
    """Return timing scene names."""
    return list(_openroad_symbol("get_scenes_py")())


def get_modes(design, patterns="*"):
    """Return timing mode names."""
    return list(_openroad_symbol("get_modes_py")(str(patterns or "*")))


def _trace_arc_flags(command, trace_arcs):
    if trace_arcs in ("timing", "enabled", None):
        return False, False
    if trace_arcs == "all":
        return True, True
    utl.error(
        utl.STA,
        565,
        f"{command} trace_arcs must be 'timing', 'enabled', or 'all'.",
    )


def get_fanin(
    design,
    *,
    to=None,
    flat=False,
    only_cells=False,
    startpoints_only=False,
    levels=0,
    pin_levels=0,
    trace_arcs="timing",
):
    """Return fanin pins or cells using direct OpenSTA search APIs."""
    to_objects = _split_values(to)
    if len(to_objects) == 0:
        utl.error(utl.STA, 565, "get_fanin requires -to objects.")
    thru_disabled, thru_constants = _trace_arc_flags("get_fanin", trace_arcs)
    return list(
        _openroad_symbol("get_fanin_py")(
            to_objects,
            bool(flat),
            bool(only_cells),
            bool(startpoints_only),
            int(levels),
            int(pin_levels),
            thru_disabled,
            thru_constants,
        )
    )


def get_fanout(
    design,
    *,
    from_=None,
    from_objects=None,
    flat=False,
    only_cells=False,
    endpoints_only=False,
    levels=0,
    pin_levels=0,
    trace_arcs="timing",
):
    """Return fanout pins or cells using direct OpenSTA search APIs."""
    if from_ is not None and from_objects is not None:
        utl.error(utl.STA, 565, "get_fanout accepts one from object list.")
    source_objects = _split_values(from_ if from_objects is None else from_objects)
    if len(source_objects) == 0:
        utl.error(utl.STA, 565, "get_fanout requires -from objects.")
    thru_disabled, thru_constants = _trace_arc_flags("get_fanout", trace_arcs)
    return list(
        _openroad_symbol("get_fanout_py")(
            source_objects,
            bool(flat),
            bool(only_cells),
            bool(endpoints_only),
            int(levels),
            int(pin_levels),
            thru_disabled,
            thru_constants,
        )
    )


def set_mode(design, mode):
    """Set the current timing mode."""
    _openroad_symbol("set_mode_py")(str(mode))


def set_scene(design, scene):
    """Set the current timing scene."""
    _openroad_symbol("set_scene_py")(str(scene))


def current_design(design, name=None):
    """Return or set the current design name."""
    return _openroad_symbol("current_design_py")("" if name is None else str(name))


def current_design_handle():
    """Return the current application Design object in Tcl/GUI embedded Python."""
    return _openroad_symbol("current_design_handle_py")()


def current_instance(design, instance=None):
    """Set current instance and return its path name."""
    return _openroad_symbol("current_instance_py")(
        "" if instance is None else str(instance)
    )


def set_hierarchy_separator(design, separator):
    """Set the OpenSTA hierarchy path separator."""
    return _openroad_symbol("set_hierarchy_separator_py")(str(separator))


def all_inputs(design, *, no_clocks=False):
    """Return top-level input port names."""
    return list(_openroad_symbol("all_inputs_py")(bool(no_clocks)))


def all_outputs(design):
    """Return top-level output port names."""
    return list(_openroad_symbol("all_outputs_py")())


def report_units(design):
    """Report OpenSTA command units using a direct Python SWIG API."""
    _openroad_symbol("report_units_py")()


_UNIT_SUFFIXES = {
    "time": "s",
    "capacitance": "f",
    "resistance": "ohm",
    "voltage": "v",
    "current": "A",
    "power": "W",
    "distance": "m",
}

_UNIT_PREFIX_SCALE = {
    "M": 1e6,
    "k": 1e3,
    "": 1.0,
    "m": 1e-3,
    "u": 1e-6,
    "n": 1e-9,
    "p": 1e-12,
    "f": 1e-15,
}


def _parse_unit_scale(unit_name, value, *, unknown_id, suffix_id):
    suffix = _UNIT_SUFFIXES[unit_name]
    text = str(value)
    arg_suffix = text[-len(suffix) :] if suffix else ""
    if arg_suffix.lower() != suffix.lower():
        utl.error(utl.STA, suffix_id, f"incorrect unit suffix '{arg_suffix}'.")
    arg_prefix = text[: -len(suffix)] if suffix else text
    match = re.fullmatch(r"(10*\.?0*)?([Mkmunpf])?", arg_prefix)
    if match is None:
        utl.error(
            utl.STA,
            unknown_id,
            f"unknown unit {unit_name} prefix '{arg_prefix}'.",
        )
    mult = float(match.group(1) or 1.0)
    prefix = match.group(2) or ""
    return mult * _UNIT_PREFIX_SCALE[prefix], suffix


def _unit_options(
    *,
    time=None,
    capacitance=None,
    resistance=None,
    voltage=None,
    current=None,
    power=None,
    distance=None,
):
    return {
        "time": time,
        "capacitance": capacitance,
        "resistance": resistance,
        "voltage": voltage,
        "current": current,
        "power": power,
        "distance": distance,
    }


def set_cmd_units(
    design,
    *,
    time=None,
    capacitance=None,
    resistance=None,
    voltage=None,
    current=None,
    power=None,
    distance=None,
    digits=None,
    suffix=None,
):
    """Set OpenSTA command/report units using direct Unit APIs."""
    has_digits = digits is not None
    if has_digits:
        digits = int(digits)
    has_suffix = suffix is not None
    for unit_name, value in _unit_options(
        time=time,
        capacitance=capacitance,
        resistance=resistance,
        voltage=voltage,
        current=current,
        power=power,
        distance=distance,
    ).items():
        if value is None:
            continue
        scale, default_suffix = _parse_unit_scale(
            unit_name, value, unknown_id=166, suffix_id=167
        )
        _openroad_symbol("set_cmd_unit_py")(
            unit_name,
            float(scale),
            default_suffix,
            bool(has_digits),
            int(digits or 0),
            bool(has_suffix),
            "" if suffix is None else str(suffix),
        )


def set_units(
    design,
    *,
    time=None,
    capacitance=None,
    resistance=None,
    voltage=None,
    current=None,
    power=None,
    distance=None,
):
    """Check OpenSTA command/report units without changing them."""
    for unit_name, value in _unit_options(
        time=time,
        capacitance=capacitance,
        resistance=resistance,
        voltage=voltage,
        current=current,
        power=power,
        distance=distance,
    ).items():
        if value is None:
            continue
        scale, _ = _parse_unit_scale(unit_name, value, unknown_id=343, suffix_id=501)
        current_scale = float(_openroad_symbol("cmd_unit_scale_py")(unit_name))
        tolerance = max(abs(scale), abs(current_scale)) * 1e-6 + 1e-30
        if abs(scale - current_scale) > tolerance:
            _warn(
                utl.STA,
                345,
                f"{unit_name} scale {scale:.0e} does not match library scale "
                f"{current_scale:.0e}.",
            )


def _require_pin_values(command, pins):
    pin_names = _split_values(pins)
    if len(pin_names) == 0:
        utl.error(utl.STA, 565, f"{command} requires at least one pin or port.")
    return pin_names


def set_case_analysis(design, value, pins):
    """Set case analysis values using direct OpenSTA APIs."""
    _openroad_symbol("set_case_analysis_py")(
        str(value), _require_pin_values("set_case_analysis", pins)
    )


def unset_case_analysis(design, pins):
    """Unset case analysis values using direct OpenSTA APIs."""
    _openroad_symbol("unset_case_analysis_py")(
        _require_pin_values("unset_case_analysis", pins)
    )


def set_logic_zero(design, pins):
    """Set logic-zero values using direct OpenSTA APIs."""
    _openroad_symbol("set_logic_value_py")(
        "0", _require_pin_values("set_logic_zero", pins)
    )


def set_logic_one(design, pins):
    """Set logic-one values using direct OpenSTA APIs."""
    _openroad_symbol("set_logic_value_py")(
        "1", _require_pin_values("set_logic_one", pins)
    )


def set_logic_dc(design, pins):
    """Set logic don't-care values using direct OpenSTA APIs."""
    _openroad_symbol("set_logic_value_py")(
        "X", _require_pin_values("set_logic_dc", pins)
    )


def set_fanout_load(design, fanout, ports):
    """Preserve OpenSTA Tcl compatibility for an unsupported command."""
    _warn(utl.STA, 461, "set_fanout_load not supported.")


def set_wire_load_min_block_size(design, block_size):
    """Preserve OpenSTA Tcl compatibility for an unsupported command."""
    _warn(utl.STA, 477, "set_wire_load_min_block_size not supported.")


def set_ideal_latency(design, *args, **kwargs):
    """Compatibility no-op matching OpenSTA set_ideal_latency Tcl behavior."""
    return None


def set_ideal_network(design, *args, **kwargs):
    """Compatibility no-op matching OpenSTA set_ideal_network Tcl behavior."""
    return None


def set_ideal_transition(design, *args, **kwargs):
    """Compatibility no-op matching OpenSTA set_ideal_transition Tcl behavior."""
    return None


def create_voltage_area(design, *args, **kwargs):
    """Compatibility no-op for OpenSTA create_voltage_area."""
    return None


def set_level_shifter_strategy(design, *args, **kwargs):
    """Compatibility no-op for OpenSTA set_level_shifter_strategy."""
    return None


def set_level_shifter_threshold(design, *args, **kwargs):
    """Compatibility no-op for OpenSTA set_level_shifter_threshold."""
    return None


def set_max_dynamic_power(design, power, unit=None):
    """Compatibility no-op for OpenSTA set_max_dynamic_power."""
    return None


def set_max_leakage_power(design, power, unit=None):
    """Compatibility no-op for OpenSTA set_max_leakage_power."""
    return None


def _positive_float(command, name, value):
    number = float(value)
    if number <= 0.0:
        utl.error(utl.STA, 565, f"{command} {name} must be positive.")
    return number


def _positive_int(command, name, value):
    number = int(value)
    if number <= 0:
        utl.error(utl.STA, 565, f"{command} {name} must be a positive integer.")
    return number


def _require_objects(command, objects):
    object_names = _split_values(objects)
    if len(object_names) == 0:
        utl.error(utl.STA, 565, f"{command} requires at least one object.")
    return object_names


def set_max_area(design, area):
    """Set the design max-area limit using direct OpenSTA APIs."""
    _openroad_symbol("set_max_area_py")(
        _positive_float("set_max_area", "area", area)
    )


def set_max_capacitance(design, capacitance, objects):
    """Set max capacitance limits using direct OpenSTA APIs."""
    _openroad_symbol("set_capacitance_limit_py")(
        _positive_float("set_max_capacitance", "capacitance", capacitance),
        _require_objects("set_max_capacitance", objects),
        False,
    )


def set_min_capacitance(design, capacitance, objects):
    """Set min capacitance limits using direct OpenSTA APIs."""
    _openroad_symbol("set_capacitance_limit_py")(
        _positive_float("set_min_capacitance", "capacitance", capacitance),
        _require_objects("set_min_capacitance", objects),
        True,
    )


def set_max_fanout(design, fanout, objects):
    """Set max fanout limits using direct OpenSTA APIs."""
    _openroad_symbol("set_max_fanout_py")(
        _positive_float("set_max_fanout", "fanout", fanout),
        _require_objects("set_max_fanout", objects),
    )


def set_max_time_borrow(design, limit, objects):
    """Set latch max time borrow using direct OpenSTA APIs."""
    _openroad_symbol("set_max_time_borrow_py")(
        _positive_float("set_max_time_borrow", "borrow_limit", limit),
        _require_objects("set_max_time_borrow", objects),
    )


def _exception_point_arg(base=None, rise=None, fall=None):
    if base is not None:
        return _require_objects("path exception", base), 0, True
    if rise is not None:
        return _require_objects("path exception", rise), 1, True
    if fall is not None:
        return _require_objects("path exception", fall), 2, True
    return [], 0, False


def _exception_segments(values):
    if values is None:
        return []
    if isinstance(values, str):
        return [_split_values(values)]
    values = list(values)
    if any(isinstance(value, (list, tuple, set)) for value in values):
        return [_split_values(value) for value in values]
    return [_split_values(values)]


def _exception_thrus(through=None, rise_through=None, fall_through=None):
    flat = []
    sizes = []
    rfs = []
    for values, rf in ((through, 0), (rise_through, 1), (fall_through, 2)):
        for segment in _exception_segments(values):
            if not segment:
                continue
            flat.extend(str(value) for value in segment)
            sizes.append(len(segment))
            rfs.append(rf)
    return flat, sizes, rfs


def _path_exception_common(
    *,
    from_=None,
    rise_from=None,
    fall_from=None,
    through=None,
    rise_through=None,
    fall_through=None,
    to=None,
    rise_to=None,
    fall_to=None,
):
    from_names, from_rf, has_from = _exception_point_arg(from_, rise_from, fall_from)
    to_names, to_rf, has_to = _exception_point_arg(to, rise_to, fall_to)
    thru_names, thru_sizes, thru_rfs = _exception_thrus(
        through, rise_through, fall_through
    )
    return (
        from_names,
        from_rf,
        has_from,
        thru_names,
        thru_sizes,
        thru_rfs,
        to_names,
        to_rf,
        has_to,
    )


def group_path(
    design,
    *,
    name=None,
    default=False,
    weight=None,
    critical_range=None,
    comment="",
    from_=None,
    rise_from=None,
    fall_from=None,
    through=None,
    rise_through=None,
    fall_through=None,
    to=None,
    rise_to=None,
    fall_to=None,
):
    """Create a path group using direct OpenSTA APIs."""
    args = _path_exception_common(
        from_=from_,
        rise_from=rise_from,
        fall_from=fall_from,
        through=through,
        rise_through=rise_through,
        fall_through=fall_through,
        to=to,
        rise_to=rise_to,
        fall_to=fall_to,
    )
    _openroad_symbol("group_path_py")(
        "" if name is None else str(name),
        name is not None,
        bool(default),
        comment or "",
        *args,
    )


def set_false_path(
    design,
    *,
    setup=False,
    hold=False,
    rise=False,
    fall=False,
    reset_path=False,
    comment="",
    from_=None,
    rise_from=None,
    fall_from=None,
    through=None,
    rise_through=None,
    fall_through=None,
    to=None,
    rise_to=None,
    fall_to=None,
):
    """Set false path exceptions using direct OpenSTA APIs."""
    args = _path_exception_common(
        from_=from_,
        rise_from=rise_from,
        fall_from=fall_from,
        through=through,
        rise_through=rise_through,
        fall_through=fall_through,
        to=to,
        rise_to=rise_to,
        fall_to=fall_to,
    )
    _openroad_symbol("set_false_path_py")(
        bool(setup),
        bool(hold),
        bool(rise),
        bool(fall),
        bool(reset_path),
        comment or "",
        *args,
    )


def _set_path_delay(
    command,
    swig_name,
    delay,
    *,
    rise=False,
    fall=False,
    ignore_clock_latency=False,
    reset_path=False,
    probe=False,
    comment="",
    from_=None,
    rise_from=None,
    fall_from=None,
    through=None,
    rise_through=None,
    fall_through=None,
    to=None,
    rise_to=None,
    fall_to=None,
):
    args = _path_exception_common(
        from_=from_,
        rise_from=rise_from,
        fall_from=fall_from,
        through=through,
        rise_through=rise_through,
        fall_through=fall_through,
        to=to,
        rise_to=rise_to,
        fall_to=fall_to,
    )
    _openroad_symbol(swig_name)(
        float(delay),
        bool(rise),
        bool(fall),
        bool(ignore_clock_latency),
        bool(reset_path),
        bool(probe),
        comment or "",
        *args,
    )


def set_max_delay(design, delay, **kwargs):
    """Set max-delay path exceptions using direct OpenSTA APIs."""
    _set_path_delay("set_max_delay", "set_max_delay_py", delay, **kwargs)


def set_min_delay(design, delay, **kwargs):
    """Set min-delay path exceptions using direct OpenSTA APIs."""
    _set_path_delay("set_min_delay", "set_min_delay_py", delay, **kwargs)


def set_multicycle_path(
    design,
    path_multiplier,
    *,
    setup=False,
    hold=False,
    rise=False,
    fall=False,
    start=False,
    end=False,
    reset_path=False,
    comment="",
    from_=None,
    rise_from=None,
    fall_from=None,
    through=None,
    rise_through=None,
    fall_through=None,
    to=None,
    rise_to=None,
    fall_to=None,
):
    """Set multicycle path exceptions using direct OpenSTA APIs."""
    args = _path_exception_common(
        from_=from_,
        rise_from=rise_from,
        fall_from=fall_from,
        through=through,
        rise_through=rise_through,
        fall_through=fall_through,
        to=to,
        rise_to=rise_to,
        fall_to=fall_to,
    )
    _openroad_symbol("set_multicycle_path_py")(
        int(path_multiplier),
        bool(setup),
        bool(hold),
        bool(rise),
        bool(fall),
        bool(start),
        bool(end),
        bool(reset_path),
        comment or "",
        *args,
    )


def unset_path_exceptions(
    design,
    *,
    setup=False,
    hold=False,
    rise=False,
    fall=False,
    from_=None,
    rise_from=None,
    fall_from=None,
    through=None,
    rise_through=None,
    fall_through=None,
    to=None,
    rise_to=None,
    fall_to=None,
):
    """Unset matching false/multicycle/path-delay exceptions."""
    args = _path_exception_common(
        from_=from_,
        rise_from=rise_from,
        fall_from=fall_from,
        through=through,
        rise_through=rise_through,
        fall_through=fall_through,
        to=to,
        rise_to=rise_to,
        fall_to=fall_to,
    )
    _openroad_symbol("unset_path_exceptions_py")(
        bool(setup),
        bool(hold),
        bool(rise),
        bool(fall),
        *args,
    )


def _path_args_dict(path_args):
    if path_args is None:
        return {}
    if not isinstance(path_args, dict):
        utl.error(
            utl.STA,
            1930,
            "write_path_spice path_args must be a Python dict, not a Tcl string.",
        )
    result = {}
    for key, value in path_args.items():
        norm = str(key).lstrip("-").replace("-", "_")
        if norm == "from":
            norm = "from_"
        result[norm] = value
    return result


def _path_arg(options, name, value=None, default=None):
    return value if value is not None else options.get(name, default)


def _path_arg_bool(options, name, value=False):
    return bool(value or options.get(name, False))


def _check_spice_inputs(spice_file, lib_subckt_file, model_file):
    if spice_file is None:
        utl.error(utl.STA, 1923, "No -spice_file specified.")
    spice_path = os.fspath(spice_file)
    spice_dir = os.path.dirname(spice_path) or "."
    if not os.path.exists(spice_dir):
        utl.error(utl.STA, 1920, f"Directory {spice_dir} not found.")
    if not os.path.isdir(spice_dir):
        utl.error(utl.STA, 1921, f"{spice_dir} is not a directory.")
    if not os.access(spice_dir, os.W_OK):
        utl.error(utl.STA, 1922, f"Cannot write in {spice_dir}.")
    if lib_subckt_file is None:
        utl.error(utl.STA, 1925, "No -lib_subckt_file specified.")
    lib_path = os.fspath(lib_subckt_file)
    if not os.access(lib_path, os.R_OK):
        utl.error(utl.STA, 1924, f"-lib_subckt_file {lib_path} is not readable.")
    if model_file is None:
        utl.error(utl.STA, 1927, "No -model_file specified.")
    model_path = os.fspath(model_file)
    if not os.access(model_path, os.R_OK):
        utl.error(utl.STA, 1926, f"-model_file {model_path} is not readable.")
    return spice_path, lib_path, model_path


def _spice_gate_entries(gates, command):
    if gates is None:
        utl.error(
            utl.STA,
            1932 if command == "write_gate_spice" else 1933,
            "Missing -gates argument.",
        )
    if isinstance(gates, str):
        entries = _upf_parse_list(gates)
        if len(entries) == 1 and isinstance(entries[0], str):
            nested_entries = _upf_parse_list(entries[0])
            nested_words = [
                _upf_parse_list(entry) if isinstance(entry, str) else list(entry)
                for entry in nested_entries
            ]
            if len(nested_words) > 1 and all(len(words) >= 5 for words in nested_words):
                entries = nested_entries
        if entries and all(isinstance(entry, str) for entry in entries):
            parsed = []
            for entry in entries:
                words = _upf_parse_list(entry)
                parsed.append(words if len(words) > 1 else entry)
            entries = parsed
    else:
        entries = list(gates)
    flat = []
    sizes = []
    for entry in entries:
        words = _upf_parse_list(entry) if isinstance(entry, str) else list(entry)
        if len(words) < 5:
            utl.error(
                utl.STA,
                1936,
                "gate entry must be {instance input_port input_edge driver_port "
                "driver_edge [delay]}.",
            )
        flat.extend(str(word) for word in words)
        sizes.append(len(words))
    if not sizes:
        utl.error(
            utl.STA,
            1932 if command == "write_gate_spice" else 1933,
            "Missing -gates argument.",
        )
    return flat, sizes


def _check_gate_spice_inputs(spice_filename, lib_subckt_file, model_file):
    if spice_filename is None:
        utl.error(utl.STA, 1904, "No -spice_filename specified.")
    spice_path = os.fspath(spice_filename)
    spice_dir = os.path.dirname(spice_path) or "."
    if not os.access(spice_dir, os.W_OK):
        utl.error(utl.STA, 1903, f"Cannot write {spice_dir}.")
    if lib_subckt_file is None:
        utl.error(utl.STA, 1906, "No -lib_subckt_file specified.")
    lib_path = os.fspath(lib_subckt_file)
    if not os.access(lib_path, os.R_OK):
        utl.error(utl.STA, 1905, f"-lib_subckt_file {lib_path} is not readable.")
    if model_file is None:
        utl.error(utl.STA, 1908, "No -model_file specified.")
    model_path = os.fspath(model_file)
    if not os.access(model_path, os.R_OK):
        utl.error(utl.STA, 1907, f"-model_file {model_path} is not readable.")
    return spice_path, lib_path, model_path


def _gate_spice_subckt_file(spice_filename):
    spice_dir = os.path.dirname(spice_filename) or "."
    root = os.path.splitext(os.path.basename(spice_filename))[0]
    return os.path.join(spice_dir, f"{root}.subckt")


def write_gate_spice(
    design,
    *,
    gates=None,
    spice_filename=None,
    lib_subckt_file=None,
    model_file=None,
    power=None,
    ground=None,
    simulator="ngspice",
    scene=None,
    corner=None,
    min=False,
    max=False,
):
    """Write a SPICE deck for explicit gate arcs through direct C++ APIs."""
    if power is None:
        utl.error(utl.STA, 1909, "No -power specified.")
    if ground is None:
        utl.error(utl.STA, 1915, "No -ground specified.")
    gate_names, gate_sizes = _spice_gate_entries(gates, "write_gate_spice")
    spice_path, lib_path, model_path = _check_gate_spice_inputs(
        spice_filename, lib_subckt_file, model_file
    )
    scene_name = scene if scene is not None else corner
    _openroad_symbol("write_gate_spice_py")(
        gate_names,
        gate_sizes,
        spice_path,
        _gate_spice_subckt_file(spice_path),
        lib_path,
        model_path,
        str(power),
        str(ground),
        str(simulator or "ngspice"),
        "" if scene_name is None else str(scene_name),
        bool(min),
        bool(max),
    )


def _check_gate_plot_basename(plot_basename):
    if plot_basename is None:
        utl.error(utl.STA, 1914, "No -plot_basename specified.")
    plot_base = os.fspath(plot_basename)
    plot_dir = os.path.dirname(plot_base) or "."
    if not os.access(plot_dir, os.W_OK):
        utl.error(utl.STA, 1913, f"Cannot write {plot_dir}.")
    return plot_base


def write_gate_gnuplot(
    design,
    *,
    gates=None,
    plot_pins=None,
    plot_basename=None,
    spice_waveforms="",
    scene=None,
    corner=None,
    min=False,
    max=False,
):
    """Write gnuplot support files for explicit gate SPICE waveforms."""
    if min and max:
        utl.error(utl.STA, 108, "both -min and -max specified.")
    gate_names, gate_sizes = _spice_gate_entries(gates, "write_gate_gnuplot")
    plot_base = _check_gate_plot_basename(plot_basename)
    scene_name = scene if scene is not None else corner
    _openroad_symbol("write_gate_gnuplot_py")(
        gate_names,
        gate_sizes,
        _split_values(plot_pins),
        plot_pins is not None,
        "" if spice_waveforms is None else os.fspath(spice_waveforms),
        f"{plot_base}.gnuplot",
        f"{plot_base}.csv",
        "" if scene_name is None else str(scene_name),
        bool(min),
        bool(max),
    )


def write_path_spice(
    design,
    *,
    path_args=None,
    spice_file=None,
    lib_subckt_file=None,
    model_file=None,
    power=None,
    ground=None,
    simulator="ngspice",
    from_=None,
    rise_from=None,
    fall_from=None,
    through=None,
    rise_through=None,
    fall_through=None,
    to=None,
    rise_to=None,
    fall_to=None,
    path_delay=None,
    unconstrained=False,
    scenes=None,
    corner=None,
    group_path_count=None,
    endpoint_path_count=None,
    unique_paths_to_endpoint=False,
    unique_edges_to_endpoint=False,
    slack_min=None,
    slack_max=None,
    sort_by_slack=False,
    path_group=None,
):
    """Write SPICE decks for timing paths through direct OpenSTA APIs."""
    options = _path_args_dict(path_args)
    if not options and all(
        value is None
        for value in (
            from_,
            rise_from,
            fall_from,
            through,
            rise_through,
            fall_through,
            to,
            rise_to,
            fall_to,
            path_delay,
            scenes,
            corner,
            group_path_count,
            endpoint_path_count,
            slack_min,
            slack_max,
            path_group,
        )
    ) and not (
        unconstrained
        or unique_paths_to_endpoint
        or unique_edges_to_endpoint
        or sort_by_slack
    ):
        utl.error(utl.STA, 1930, "No -path_args specified.")
    if power is None:
        utl.error(utl.STA, 1928, "No -power specified.")
    if ground is None:
        utl.error(utl.STA, 1929, "No -ground specified.")
    spice_path, lib_path, model_path = _check_spice_inputs(
        spice_file, lib_subckt_file, model_file
    )
    scene_arg = _path_arg(options, "scenes", scenes, None)
    if scene_arg is None:
        scene_arg = _path_arg(options, "corner", corner, None)
    slack_min_value = slack_min if slack_min is not None else options.get("slack_min")
    slack_max_value = slack_max if slack_max is not None else options.get("slack_max")
    has_slack_min = slack_min_value is not None
    has_slack_max = slack_max_value is not None
    args = _path_exception_common(
        from_=_path_arg(options, "from_", from_),
        rise_from=_path_arg(options, "rise_from", rise_from),
        fall_from=_path_arg(options, "fall_from", fall_from),
        through=_path_arg(options, "through", through),
        rise_through=_path_arg(options, "rise_through", rise_through),
        fall_through=_path_arg(options, "fall_through", fall_through),
        to=_path_arg(options, "to", to),
        rise_to=_path_arg(options, "rise_to", rise_to),
        fall_to=_path_arg(options, "fall_to", fall_to),
    )
    _openroad_symbol("write_path_spice_py")(
        spice_path,
        lib_path,
        model_path,
        str(power),
        str(ground),
        str(simulator or "ngspice"),
        *args,
        str(_path_arg(options, "path_delay", path_delay, "max") or "max"),
        _path_arg_bool(options, "unconstrained", unconstrained),
        _split_values(scene_arg),
        scene_arg is not None,
        int(_path_arg(options, "group_path_count", group_path_count, 1)),
        int(_path_arg(options, "endpoint_path_count", endpoint_path_count, 1)),
        _path_arg_bool(
            options, "unique_paths_to_endpoint", unique_paths_to_endpoint
        ),
        _path_arg_bool(
            options, "unique_edges_to_endpoint", unique_edges_to_endpoint
        ),
        has_slack_min,
        float(slack_min_value or 0.0),
        has_slack_max,
        float(slack_max_value or 0.0),
        _path_arg_bool(options, "sort_by_slack", sort_by_slack),
        _split_values(_path_arg(options, "path_group", path_group)),
    )


def get_timing_edges(
    design,
    *,
    from_=None,
    to=None,
    of_objects=None,
    filter=None,
):
    """Return Python-native timing edge/arc summaries using direct OpenSTA APIs."""
    if filter is not None:
        utl.error(
            utl.STA,
            540,
            "get_timing_edges filter is not implemented in Python yet.",
        )
    if of_objects is not None and (from_ is not None or to is not None):
        utl.error(utl.STA, 540, "-from/-to arguments not supported with -of_objects.")
    return list(
        _openroad_symbol("get_timing_edges_py")(
            "" if from_ is None else str(from_),
            "" if to is None else str(to),
            _split_values(of_objects),
            of_objects is not None,
        )
    )


def report_edges(
    design,
    *,
    from_=None,
    to=None,
    digits=2,
    report_variance=False,
):
    """Report graph edges directly through OpenSTA graph APIs."""
    _openroad_symbol("report_edges_py")(
        "" if from_ is None else str(from_),
        "" if to is None else str(to),
        _report_digits("report_edges", digits),
        bool(report_variance),
    )


def _disable_timing_objects(objects):
    if objects is None:
        utl.error(utl.STA, 565, "set_disable_timing requires at least one object.")
    if isinstance(objects, str):
        return _require_objects("set_disable_timing", objects)
    values = [str(value) for value in objects]
    if not values:
        utl.error(utl.STA, 565, "set_disable_timing requires at least one object.")
    return values


def set_disable_timing(
    design,
    objects,
    *,
    from_=None,
    to=None,
    from_port=None,
    to_port=None,
):
    """Disable timing through cells, pins, ports, instances, edges, or arc sets."""
    _openroad_symbol("set_disable_timing_py")(
        _disable_timing_objects(objects),
        "" if from_port is None and from_ is None else str(from_port or from_),
        "" if to_port is None and to is None else str(to_port or to),
        True,
    )


def unset_disable_timing(
    design,
    objects,
    *,
    from_=None,
    to=None,
    from_port=None,
    to_port=None,
):
    """Remove disable-timing constraints through direct OpenSTA APIs."""
    _openroad_symbol("set_disable_timing_py")(
        _disable_timing_objects(objects),
        "" if from_port is None and from_ is None else str(from_port or from_),
        "" if to_port is None and to is None else str(to_port or to),
        False,
    )


def set_disable_inferred_clock_gating(design, objects):
    """Disable inferred clock-gating checks on instances and pins."""
    _openroad_symbol("set_disable_inferred_clock_gating_py")(
        _require_objects("set_disable_inferred_clock_gating", objects),
        True,
    )


def unset_disable_inferred_clock_gating(design, objects):
    """Re-enable inferred clock-gating checks on instances and pins."""
    _openroad_symbol("set_disable_inferred_clock_gating_py")(
        _require_objects("unset_disable_inferred_clock_gating", objects),
        False,
    )


def set_drive(
    design,
    resistance,
    ports,
    *,
    rise=False,
    fall=False,
    min=False,
    max=False,
):
    """Set input drive resistance using direct OpenSTA APIs."""
    _openroad_symbol("set_drive_resistance_py")(
        _positive_float("set_drive", "resistance", resistance),
        _require_objects("set_drive", ports),
        bool(rise),
        bool(fall),
        bool(min),
        bool(max),
    )


def set_input_transition(
    design,
    transition,
    ports,
    *,
    rise=False,
    fall=False,
    min=False,
    max=False,
    clock=None,
    clock_fall=False,
):
    """Set input transition using direct OpenSTA APIs."""
    if clock is not None:
        _warn(utl.STA, 462, "-clock not supported.")
    if clock_fall:
        _warn(utl.STA, 463, "-clock_fall not supported.")
    _openroad_symbol("set_input_transition_py")(
        _positive_float("set_input_transition", "transition", transition),
        _require_objects("set_input_transition", ports),
        bool(rise),
        bool(fall),
        bool(min),
        bool(max),
    )


def _set_port_delay(
    command,
    swig_name,
    delay,
    port_pin_list,
    *,
    rise=False,
    fall=False,
    max=False,
    min=False,
    clock=None,
    clock_fall=False,
    reference_pin=None,
    source_latency_included=False,
    network_latency_included=False,
    add_delay=False,
):
    _openroad_symbol(swig_name)(
        _require_objects(command, port_pin_list),
        float(delay),
        "" if clock is None else str(clock),
        clock is not None,
        bool(clock_fall),
        "" if reference_pin is None else str(reference_pin),
        reference_pin is not None,
        bool(source_latency_included),
        bool(network_latency_included),
        bool(rise),
        bool(fall),
        bool(min),
        bool(max),
        bool(add_delay),
    )


def _unset_port_delay(
    command,
    swig_name,
    port_pin_list,
    *,
    rise=False,
    fall=False,
    max=False,
    min=False,
    clock=None,
    clock_fall=False,
):
    _openroad_symbol(swig_name)(
        _require_objects(command, port_pin_list),
        "" if clock is None else str(clock),
        clock is not None,
        bool(clock_fall),
        bool(rise),
        bool(fall),
        bool(min),
        bool(max),
    )


def set_input_delay(
    design,
    delay,
    port_pin_list,
    *,
    rise=False,
    fall=False,
    max=False,
    min=False,
    clock=None,
    clock_fall=False,
    reference_pin=None,
    source_latency_included=False,
    network_latency_included=False,
    add_delay=False,
):
    """Set input port/pin delay using direct OpenSTA APIs."""
    _set_port_delay(
        "set_input_delay",
        "set_input_delay_py",
        delay,
        port_pin_list,
        rise=rise,
        fall=fall,
        max=max,
        min=min,
        clock=clock,
        clock_fall=clock_fall,
        reference_pin=reference_pin,
        source_latency_included=source_latency_included,
        network_latency_included=network_latency_included,
        add_delay=add_delay,
    )


def unset_input_delay(
    design,
    port_pin_list,
    *,
    rise=False,
    fall=False,
    max=False,
    min=False,
    clock=None,
    clock_fall=False,
):
    """Unset input port/pin delay using direct OpenSTA APIs."""
    _unset_port_delay(
        "unset_input_delay",
        "unset_input_delay_py",
        port_pin_list,
        rise=rise,
        fall=fall,
        max=max,
        min=min,
        clock=clock,
        clock_fall=clock_fall,
    )


def set_output_delay(
    design,
    delay,
    port_pin_list,
    *,
    rise=False,
    fall=False,
    max=False,
    min=False,
    clock=None,
    clock_fall=False,
    reference_pin=None,
    source_latency_included=False,
    network_latency_included=False,
    add_delay=False,
):
    """Set output port/pin delay using direct OpenSTA APIs."""
    _set_port_delay(
        "set_output_delay",
        "set_output_delay_py",
        delay,
        port_pin_list,
        rise=rise,
        fall=fall,
        max=max,
        min=min,
        clock=clock,
        clock_fall=clock_fall,
        reference_pin=reference_pin,
        source_latency_included=source_latency_included,
        network_latency_included=network_latency_included,
        add_delay=add_delay,
    )


def unset_output_delay(
    design,
    port_pin_list,
    *,
    rise=False,
    fall=False,
    max=False,
    min=False,
    clock=None,
    clock_fall=False,
):
    """Unset output port/pin delay using direct OpenSTA APIs."""
    _unset_port_delay(
        "unset_output_delay",
        "unset_output_delay_py",
        port_pin_list,
        rise=rise,
        fall=fall,
        max=max,
        min=min,
        clock=clock,
        clock_fall=clock_fall,
    )


def set_port_fanout_number(
    design,
    fanout,
    ports,
    *,
    min=False,
    max=False,
):
    """Set external port fanout using direct OpenSTA APIs."""
    _openroad_symbol("set_port_fanout_number_py")(
        _positive_int("set_port_fanout_number", "fanout", fanout),
        _require_objects("set_port_fanout_number", ports),
        bool(min),
        bool(max),
    )


def set_resistance(
    design,
    resistance,
    nets,
    *,
    min=False,
    max=False,
):
    """Set net resistance using direct OpenSTA APIs."""
    _openroad_symbol("set_resistance_py")(
        _positive_float("set_resistance", "resistance", resistance),
        _require_objects("set_resistance", nets),
        bool(min),
        bool(max),
    )


def set_voltage(design, max_case_voltage, *, min=None, object_list=None):
    """Set global and optional per-net voltages using direct OpenSTA APIs."""
    net_names = [] if object_list is None else _require_objects("set_voltage", object_list)
    max_voltage = float(max_case_voltage)
    _openroad_symbol("set_voltage_py")(max_voltage, False, net_names)
    if min is not None:
        _openroad_symbol("set_voltage_py")(float(min), True, net_names)


def set_wire_load_mode(design, mode):
    """Set wire-load mode using direct OpenSTA APIs."""
    _openroad_symbol("set_wire_load_mode_py")(str(mode))


def set_wire_load_model(
    design,
    *,
    name=None,
    library=None,
    min=False,
    max=False,
    objects=None,
):
    """Set the active wire-load model using direct OpenSTA APIs."""
    if name is None:
        utl.error(utl.STA, 479, "no wire load model specified.")
    _openroad_symbol("set_wire_load_model_py")(
        str(name),
        "" if library is None else str(library),
        bool(min),
        bool(max),
    )


def set_wire_load_selection_group(
    design,
    group_name,
    objects=None,
    *,
    library=None,
    min=False,
    max=False,
):
    """Set the active wire-load selection group using direct OpenSTA APIs."""
    _openroad_symbol("set_wire_load_selection_group_py")(
        str(group_name),
        "" if library is None else str(library),
        bool(min),
        bool(max),
    )


def set_operating_conditions(
    design,
    condition=None,
    *,
    analysis_type=None,
    library=None,
    min=None,
    max=None,
    min_library=None,
    max_library=None,
):
    """Set operating conditions and analysis type using direct OpenSTA APIs."""
    _openroad_symbol("set_operating_conditions_py")(
        "" if analysis_type is None else str(analysis_type),
        "" if condition is None else str(condition),
        "" if library is None else str(library),
        "" if min is None else str(min),
        "" if max is None else str(max),
        "" if min_library is None else str(min_library),
        "" if max_library is None else str(max_library),
    )


def set_pvt(
    design,
    insts,
    *,
    min=False,
    max=False,
    process=None,
    voltage=None,
    temperature=None,
):
    """Set instance-specific process/voltage/temperature values."""
    if min and max:
        utl.error(utl.STA, 109, "both -min and -max specified.")
    _openroad_symbol("set_pvt_py")(
        _require_objects("set_pvt", insts),
        bool(min),
        bool(max),
        process is not None,
        0.0 if process is None else float(process),
        voltage is not None,
        0.0 if voltage is None else float(voltage),
        temperature is not None,
        0.0 if temperature is None else float(temperature),
    )


def unset_timing_derate(design):
    """Unset timing derates using direct OpenSTA APIs."""
    _openroad_symbol("unset_timing_derate_py")()


def set_timing_derate(
    design,
    derate,
    objects=None,
    *,
    early=False,
    late=False,
    rise=False,
    fall=False,
    clock=False,
    data=False,
    net_delay=False,
    cell_delay=False,
    cell_check=False,
):
    """Set timing derates using direct OpenSTA APIs."""
    value = float(derate)
    if value > 2.0:
        _warn(utl.STA, 469, "derating factor greater than 2.0.")
    if early and late:
        utl.error(utl.STA, 110, "only one of -early and -late can be specified.")
    if not early and not late:
        utl.error(utl.STA, 111, "-early or -late must be specified.")
    object_names = [] if objects is None else _require_objects("set_timing_derate", objects)
    _openroad_symbol("set_timing_derate_py")(
        value,
        object_names,
        objects is not None,
        bool(rise),
        bool(fall),
        bool(early),
        bool(clock),
        bool(data),
        bool(net_delay),
        bool(cell_delay),
        bool(cell_check),
    )


def _report_digits(command, digits):
    number = int(digits)
    if number < 0:
        utl.error(utl.STA, 574, f"-digits '{digits}' is not a positive integer.")
    return number


def report_arrival(
    design,
    pin,
    *,
    scene=None,
    report_variance=False,
    digits=2,
):
    """Report arrival times for a pin using direct OpenSTA APIs."""
    _openroad_symbol("report_arrival_py")(
        str(pin),
        "" if scene is None else str(scene),
        bool(report_variance),
        _report_digits("report_arrival", digits),
    )


def report_required(
    design,
    pin,
    *,
    scene=None,
    report_variance=False,
    digits=2,
):
    """Report required times for a pin using direct OpenSTA APIs."""
    _openroad_symbol("report_required_py")(
        str(pin),
        "" if scene is None else str(scene),
        bool(report_variance),
        _report_digits("report_required", digits),
    )


def report_slack(
    design,
    pin,
    *,
    scene=None,
    report_variance=False,
    digits=2,
):
    """Report slack for a pin using direct OpenSTA APIs."""
    _openroad_symbol("report_slack_py")(
        str(pin),
        "" if scene is None else str(scene),
        bool(report_variance),
        _report_digits("report_slack", digits),
    )


def _scene_names(scenes):
    if scenes is None:
        return []
    if isinstance(scenes, str):
        return [scenes]
    return [str(scene) for scene in scenes]


def report_slews(
    design,
    pin,
    *,
    scenes=None,
    corner=None,
    report_variance=False,
    digits=2,
):
    """Report pin slews using direct OpenSTA APIs."""
    scene_arg = scenes if scenes is not None else corner
    _openroad_symbol("report_slews_py")(
        str(pin),
        _scene_names(scene_arg),
        scene_arg is not None,
        bool(report_variance),
        _report_digits("report_slews", digits),
    )


def report_constant(design, objects):
    """Report pin constant values using direct OpenSTA APIs."""
    _openroad_symbol("report_constant_py")(
        _require_objects("report_constant", objects)
    )


def _optional_object_names(objects):
    return [] if objects is None else _split_values(objects)


def _power_activity_values(command, activity, density, duty):
    has_activity = activity is not None
    has_density = density is not None
    if has_activity == has_density:
        utl.error(utl.STA, 306, "Specify -activity or -density.")
    duty_value = float(duty)
    if duty_value < 0.0 or duty_value > 1.0:
        utl.error(utl.STA, 309, "duty should be 0.0 to 1.0")
    return (
        has_activity,
        0.0 if activity is None else _positive_float(command, "activity", activity),
        has_density,
        0.0 if density is None else _positive_float(command, "density", density),
        duty_value,
    )


def set_power_activity(
    design,
    *,
    global_=False,
    input=False,
    input_ports=None,
    pins=None,
    activity=None,
    density=None,
    duty=0.5,
    clock=None,
):
    """Set power activity using direct OpenSTA APIs."""
    has_activity, activity_value, has_density, density_value, duty_value = (
        _power_activity_values("set_power_activity", activity, density, duty)
    )
    _openroad_symbol("set_power_activity_py")(
        bool(global_),
        bool(input),
        _optional_object_names(input_ports),
        _optional_object_names(pins),
        has_activity,
        activity_value,
        has_density,
        density_value,
        duty_value,
        "" if clock is None else str(clock),
    )


def unset_power_activity(
    design,
    *,
    global_=False,
    input=False,
    input_ports=None,
    pins=None,
    clock=None,
):
    """Unset power activity using direct OpenSTA APIs."""
    _openroad_symbol("unset_power_activity_py")(
        bool(global_),
        bool(input),
        _optional_object_names(input_ports),
        _optional_object_names(pins),
    )


def read_vcd(design, filename, *, scope="", mode=None):
    """Read VCD power activity using direct OpenSTA APIs."""
    _openroad_symbol("read_vcd_py")(
        str(filename),
        "" if scope is None else str(scope),
        "" if mode is None else str(mode),
    )


def read_saif(design, filename, *, scope=""):
    """Read SAIF power activity using direct OpenSTA APIs."""
    return _openroad_symbol("read_saif_py")(
        str(filename),
        "" if scope is None else str(scope),
    )


def read_power_activities(design, filename, *, scope=""):
    """Read deprecated VCD power activities using direct OpenSTA APIs."""
    _openroad_symbol("read_power_activities_py")(
        str(filename),
        "" if scope is None else str(scope),
    )


def _scene_or_corner(scene, corner):
    return scene if scene is not None else corner


def _assigned_float(command, value, msg_id, message):
    try:
        return float(value)
    except (TypeError, ValueError):
        utl.error(utl.STA, msg_id, message)


def set_assigned_delay(
    design,
    delay,
    *,
    cell=False,
    net=False,
    from_=None,
    to=None,
    scene=None,
    corner=None,
    rise=False,
    fall=False,
    min=False,
    max=False,
):
    """Set assigned timing arc delay using direct OpenSTA APIs."""
    if from_ is None:
        utl.error(utl.STA, 2501, "set_assigned_delay missing -from argument.")
    if to is None:
        utl.error(utl.STA, 2502, "set_assigned_delay missing -to argument.")
    _openroad_symbol("set_assigned_delay_py")(
        bool(cell),
        bool(net),
        _require_objects("set_assigned_delay", from_),
        _require_objects("set_assigned_delay", to),
        "" if _scene_or_corner(scene, corner) is None else str(_scene_or_corner(scene, corner)),
        bool(rise),
        bool(fall),
        bool(min),
        bool(max),
        _assigned_float(
            "set_assigned_delay",
            delay,
            2503,
            "set_assigned_delay delay is not a float.",
        ),
    )


def set_assigned_check(
    design,
    check_value,
    *,
    setup=False,
    hold=False,
    recovery=False,
    removal=False,
    from_=None,
    to=None,
    scene=None,
    corner=None,
    rise=False,
    fall=False,
    min=False,
    max=False,
    clock=None,
    cond="",
):
    """Set assigned timing check value using direct OpenSTA APIs."""
    if from_ is None:
        utl.error(utl.STA, 2510, "set_assigned_check missing -from argument.")
    if to is None:
        utl.error(utl.STA, 2512, "set_assigned_check missing -to argument.")
    _openroad_symbol("set_assigned_check_py")(
        bool(setup),
        bool(hold),
        bool(recovery),
        bool(removal),
        _require_objects("set_assigned_check", from_),
        _require_objects("set_assigned_check", to),
        "" if _scene_or_corner(scene, corner) is None else str(_scene_or_corner(scene, corner)),
        bool(rise),
        bool(fall),
        bool(min),
        bool(max),
        "" if clock is None else str(clock),
        "" if cond is None else str(cond),
        _assigned_float(
            "set_assigned_check",
            check_value,
            2514,
            "set_assigned_check check_value is not a float.",
        ),
    )


def set_assigned_transition(
    design,
    slew,
    pins,
    *,
    scene=None,
    corner=None,
    rise=False,
    fall=False,
    min=False,
    max=False,
):
    """Set assigned pin transition/slew using direct OpenSTA APIs."""
    _openroad_symbol("set_assigned_transition_py")(
        _require_objects("set_assigned_transition", pins),
        "" if _scene_or_corner(scene, corner) is None else str(_scene_or_corner(scene, corner)),
        bool(rise),
        bool(fall),
        bool(min),
        bool(max),
        _assigned_float(
            "set_assigned_transition",
            slew,
            2518,
            "set_assigned_transition transition is not a float.",
        ),
    )


def _exclusive_clock_group_kind(command, logically_exclusive, physically_exclusive, asynchronous):
    count = sum(bool(v) for v in (logically_exclusive, physically_exclusive, asynchronous))
    if count == 0:
        msg_id = 400 if command == "set_clock_groups" else 406
        utl.error(
            utl.STA,
            msg_id,
            "one of -logically_exclusive, -physically_exclusive or -asynchronous is required.",
        )
    if count > 1:
        msg_id = 401 if command == "set_clock_groups" else 407
        utl.error(
            utl.STA,
            msg_id,
            "the keywords -logically_exclusive, -physically_exclusive and -asynchronous are mutually exclusive.",
        )


def _clock_group_vectors(groups):
    if groups is None:
        utl.error(utl.STA, 565, "set_clock_groups requires at least one group.")
    if isinstance(groups, str):
        groups = [groups]
    flat = []
    sizes = []
    for group in groups:
        values = _split_values(group)
        if len(values) == 0:
            continue
        flat.extend(values)
        sizes.append(len(values))
    if len(sizes) == 0:
        utl.error(utl.STA, 565, "set_clock_groups requires at least one group.")
    return flat, sizes


def set_clock_groups(
    design,
    groups,
    *,
    name="",
    logically_exclusive=False,
    physically_exclusive=False,
    asynchronous=False,
    allow_paths=False,
    comment="",
):
    """Set clock groups using direct OpenSTA APIs."""
    _exclusive_clock_group_kind(
        "set_clock_groups", logically_exclusive, physically_exclusive, asynchronous
    )
    flat_groups, group_sizes = _clock_group_vectors(groups)
    _openroad_symbol("set_clock_groups_py")(
        str(name or ""),
        bool(logically_exclusive),
        bool(physically_exclusive),
        bool(asynchronous),
        bool(allow_paths),
        str(comment or ""),
        flat_groups,
        group_sizes,
    )


def set_clock_gating_check(
    design,
    objects=None,
    *,
    setup=None,
    hold=None,
    rise=False,
    fall=False,
    low=False,
    high=False,
):
    """Set clock-gating check margins globally or on clocks/instances/pins."""
    if high and low:
        utl.error(utl.STA, 396, "cannot specify both -high and -low.")
    if setup is None and hold is None:
        utl.error(utl.STA, 397, "missing -setup or -hold argument.")
    object_names = [] if objects is None else _require_objects("set_clock_gating_check", objects)
    active_value = -1
    if low:
        active_value = 0
    elif high:
        active_value = 1
    if setup is not None:
        _openroad_symbol("set_clock_gating_check_py")(
            float(setup),
            True,
            object_names,
            bool(rise),
            bool(fall),
            active_value,
        )
    if hold is not None:
        _openroad_symbol("set_clock_gating_check_py")(
            float(hold),
            False,
            object_names,
            bool(rise),
            bool(fall),
            active_value,
        )


def unset_clock_groups(
    design,
    *,
    name=None,
    all=False,
    logically_exclusive=False,
    physically_exclusive=False,
    asynchronous=False,
):
    """Unset clock groups using direct OpenSTA APIs."""
    names = _split_values(name)
    if all and len(names) != 0:
        utl.error(utl.STA, 404, "the -all and -name options are mutually exclusive.")
    if not all and len(names) == 0:
        utl.error(utl.STA, 405, "either -all or -name options must be specified.")
    _exclusive_clock_group_kind(
        "unset_clock_groups", logically_exclusive, physically_exclusive, asynchronous
    )
    _openroad_symbol("unset_clock_groups_py")(
        names,
        bool(all),
        bool(logically_exclusive),
        bool(physically_exclusive),
        bool(asynchronous),
    )


def _set_clock_sense_common(
    command,
    pins,
    *,
    positive=False,
    negative=False,
    pulse=None,
    stop_propagation=False,
    clock=None,
    clocks=None,
):
    has_pulse = pulse is not None
    if has_pulse:
        _warn(utl.STA, 416, "-pulse argument not supported.")
    if (
        (positive and (negative or stop_propagation or has_pulse))
        or (negative and (positive or stop_propagation or has_pulse))
        or (stop_propagation and (positive or negative or has_pulse))
        or (has_pulse and (positive or negative or stop_propagation))
    ):
        _warn(
            utl.STA,
            417,
            "-positive, -negative, -stop_propagation and -pulse are mutually exclusive.",
        )
    clock_objects = clocks if clocks is not None else clock
    _openroad_symbol("set_clock_sense_py")(
        _require_pin_values(command, pins),
        _split_values(clock_objects),
        bool(positive),
        bool(negative),
        bool(stop_propagation),
    )


def set_sense(
    design,
    pins,
    *,
    type="clock",
    positive=False,
    negative=False,
    pulse=None,
    stop_propagation=False,
    clocks=None,
):
    """Set clock sense using direct OpenSTA APIs."""
    if type == "data":
        _warn(utl.STA, 413, "set_sense -type data not supported.")
        return
    if type != "clock":
        utl.error(utl.STA, 414, "set_sense -type clock|data")
    _set_clock_sense_common(
        "set_sense",
        pins,
        positive=positive,
        negative=negative,
        pulse=pulse,
        stop_propagation=stop_propagation,
        clocks=clocks,
    )


def set_clock_sense(
    design,
    pins,
    *,
    positive=False,
    negative=False,
    pulse=None,
    stop_propagation=False,
    clock=None,
):
    """Deprecated alias for set_sense -type clock."""
    _warn(utl.STA, 415, "set_clock_sense is deprecated as of SDC 2.1. Use set_sense -type clock.")
    _set_clock_sense_common(
        "set_clock_sense",
        pins,
        positive=positive,
        negative=negative,
        pulse=pulse,
        stop_propagation=stop_propagation,
        clock=clock,
    )


def set_clock_transition(
    design,
    transition,
    clocks,
    *,
    rise=False,
    fall=False,
    min=False,
    max=False,
):
    """Set clock transition using direct OpenSTA APIs."""
    _openroad_symbol("set_clock_transition_py")(
        float(transition),
        _require_objects("set_clock_transition", clocks),
        bool(rise),
        bool(fall),
        bool(min),
        bool(max),
    )


def unset_clock_transition(design, clocks):
    """Unset clock transition using direct OpenSTA APIs."""
    _openroad_symbol("unset_clock_transition_py")(
        _require_objects("unset_clock_transition", clocks)
    )


def _clock_uncertainty_endpoint(command, base, rise, fall):
    options = [value is not None for value in (base, rise, fall)]
    if sum(options) > 1:
        utl.error(
            utl.STA,
            565,
            f"{command} accepts only one of base, rise, or fall endpoint clocks.",
        )
    if base is not None:
        return _split_values(base), False, False
    if rise is not None:
        return _split_values(rise), True, False
    if fall is not None:
        return _split_values(fall), False, True
    return [], False, False


def set_clock_uncertainty(
    design,
    uncertainty,
    objects=None,
    *,
    from_clock=None,
    rise_from=None,
    fall_from=None,
    to_clock=None,
    rise_to=None,
    fall_to=None,
    rise=False,
    fall=False,
    setup=False,
    hold=False,
):
    """Set single-clock or inter-clock uncertainty using direct OpenSTA APIs."""
    from_clocks, from_rise, from_fall = _clock_uncertainty_endpoint(
        "set_clock_uncertainty -from", from_clock, rise_from, fall_from
    )
    to_clocks, to_rise, to_fall = _clock_uncertainty_endpoint(
        "set_clock_uncertainty -to", to_clock, rise_to, fall_to
    )
    has_from = len(from_clocks) != 0
    has_to = len(to_clocks) != 0
    if has_from != has_to:
        utl.error(utl.STA, 421, "-from/-to must be used together.")
    if has_from:
        if objects is not None:
            utl.error(utl.STA, 565, "set_clock_uncertainty -from/-to does not accept objects.")
        if to_clock is not None:
            to_rise = bool(rise)
            to_fall = bool(fall)
        object_names = []
    else:
        if rise or fall:
            utl.error(
                utl.STA,
                422,
                "-rise, -fall options not allowed for single clock uncertainty.",
            )
        object_names = _require_objects("set_clock_uncertainty", objects)
    _openroad_symbol("set_clock_uncertainty_py")(
        float(uncertainty),
        object_names,
        from_clocks,
        from_rise,
        from_fall,
        to_clocks,
        to_rise,
        to_fall,
        has_from,
        bool(setup),
        bool(hold),
        False,
    )


def unset_clock_uncertainty(
    design,
    objects=None,
    *,
    from_clock=None,
    rise_from=None,
    fall_from=None,
    to_clock=None,
    rise_to=None,
    fall_to=None,
    rise=False,
    fall=False,
    setup=False,
    hold=False,
):
    """Unset single-clock or inter-clock uncertainty using direct OpenSTA APIs."""
    from_clocks, from_rise, from_fall = _clock_uncertainty_endpoint(
        "unset_clock_uncertainty -from", from_clock, rise_from, fall_from
    )
    to_clocks, to_rise, to_fall = _clock_uncertainty_endpoint(
        "unset_clock_uncertainty -to", to_clock, rise_to, fall_to
    )
    has_from = len(from_clocks) != 0
    has_to = len(to_clocks) != 0
    if has_from != has_to:
        utl.error(utl.STA, 423, "-from/-to must be used together.")
    if has_from:
        if objects is not None:
            utl.error(utl.STA, 565, "unset_clock_uncertainty -from/-to does not accept objects.")
        object_names = []
    else:
        if rise or fall:
            utl.error(
                utl.STA,
                424,
                "-rise, -fall options not allowed for single clock uncertainty.",
            )
        object_names = _require_objects("unset_clock_uncertainty", objects)
    _openroad_symbol("set_clock_uncertainty_py")(
        0.0,
        object_names,
        from_clocks,
        from_rise,
        from_fall,
        to_clocks,
        to_rise,
        to_fall,
        has_from,
        bool(setup),
        bool(hold),
        True,
    )


def _data_check_endpoint(command, missing_id, base, rise, fall):
    options = [value is not None for value in (base, rise, fall)]
    if sum(options) == 0:
        utl.error(utl.STA, missing_id, f"missing {command} endpoint argument.")
    if sum(options) > 1:
        utl.error(utl.STA, 565, f"{command} accepts only one endpoint option.")
    if base is not None:
        return str(base), False, False
    if rise is not None:
        return str(rise), True, False
    return str(fall), False, True


def set_data_check(
    design,
    margin,
    *,
    from_pin=None,
    rise_from=None,
    fall_from=None,
    to_pin=None,
    rise_to=None,
    fall_to=None,
    setup=False,
    hold=False,
    clock=None,
):
    """Set a data check directly through OpenSTA APIs."""
    from_name, from_rise, from_fall = _data_check_endpoint(
        "set_data_check from", 425, from_pin, rise_from, fall_from
    )
    to_name, to_rise, to_fall = _data_check_endpoint(
        "set_data_check to", 426, to_pin, rise_to, fall_to
    )
    _openroad_symbol("set_data_check_py")(
        float(margin),
        from_name,
        from_rise,
        from_fall,
        to_name,
        to_rise,
        to_fall,
        clock or "",
        bool(setup),
        bool(hold),
        False,
    )


def unset_data_check(
    design,
    *,
    from_pin=None,
    rise_from=None,
    fall_from=None,
    to_pin=None,
    rise_to=None,
    fall_to=None,
    setup=False,
    hold=False,
    clock=None,
):
    """Unset a data check directly through OpenSTA APIs."""
    from_name, from_rise, from_fall = _data_check_endpoint(
        "unset_data_check from", 427, from_pin, rise_from, fall_from
    )
    to_name, to_rise, to_fall = _data_check_endpoint(
        "unset_data_check to", 428, to_pin, rise_to, fall_to
    )
    _openroad_symbol("set_data_check_py")(
        0.0,
        from_name,
        from_rise,
        from_fall,
        to_name,
        to_rise,
        to_fall,
        clock or "",
        bool(setup),
        bool(hold),
        True,
    )


def set_max_transition(
    design,
    transition,
    objects,
    *,
    clock_path=False,
    data_path=False,
    rise=False,
    fall=False,
):
    """Set max transition limits using direct OpenSTA APIs."""
    _openroad_symbol("set_max_transition_py")(
        _positive_float("set_max_transition", "transition", transition),
        _require_objects("set_max_transition", objects),
        bool(clock_path),
        bool(data_path),
        bool(rise),
        bool(fall),
    )


def set_min_pulse_width(design, value, objects=None, *, low=False, high=False):
    """Set min pulse width globally or on clocks/instances/pins."""
    object_names = [] if objects is None else _require_objects("set_min_pulse_width", objects)
    _openroad_symbol("set_min_pulse_width_py")(
        _positive_float("set_min_pulse_width", "min pulse width", value),
        object_names,
        bool(low),
        bool(high),
    )


def log_begin(design, filename):
    """Begin logging OpenSTA report output to a file."""
    _openroad_symbol("log_begin_py")(os.fspath(filename))


def log_end(design):
    """End OpenSTA report output logging."""
    _openroad_symbol("log_end_py")()


def write_sdc(
    design,
    filename,
    *,
    map_hpins=False,
    compatible=False,
    digits=4,
    gzip=False,
    no_timestamp=False,
):
    """Write SDC using a direct Python SWIG API."""
    if int(digits) <= 0:
        utl.error(utl.STA, 76, "-digits must be a positive integer.")
    _openroad_symbol("write_sdc_py")(
        os.fspath(filename),
        bool(map_hpins),
        bool(compatible),
        int(digits),
        bool(gzip),
        bool(no_timestamp),
    )


def write_timing_model(
    design,
    filename,
    *,
    scene=None,
    library_name=None,
    cell_name=None,
):
    """Write a Liberty timing model using a direct Python SWIG API."""
    _openroad_symbol("write_timing_model_py")(
        os.fspath(filename), library_name or "", cell_name or "", scene or ""
    )


def all_clocks(design):
    """Return all clock names."""
    return list(_openroad_symbol("all_clocks_py")())


def delete_clock(design, clocks=None, *, all=False):
    """Delete clocks using direct OpenSTA APIs."""
    if all:
        if clocks is not None:
            utl.error(utl.STA, 565, "delete_clock requires zero positional arguments.")
        patterns = []
    else:
        patterns = _split_values(clocks)
        if len(patterns) != 1:
            utl.error(utl.STA, 565, "delete_clock requires one positional argument.")
    return int(_openroad_symbol("delete_clocks_py")(patterns, bool(all), False))


def delete_generated_clock(design, clocks=None, *, all=False):
    """Delete generated clocks using direct OpenSTA APIs."""
    if all:
        if clocks is not None:
            utl.error(
                utl.STA,
                565,
                "delete_generated_clock requires zero positional arguments.",
            )
        patterns = []
    else:
        patterns = _split_values(clocks)
        if len(patterns) != 1:
            utl.error(
                utl.STA,
                565,
                "delete_generated_clock requires one positional argument.",
            )
    return int(_openroad_symbol("delete_clocks_py")(patterns, bool(all), True))


def create_clock(
    design,
    pins=None,
    *,
    name=None,
    period=None,
    waveform=None,
    add=False,
    comment="",
):
    """Create a clock using direct Python/C++ APIs."""
    if period is None:
        utl.error(utl.STA, 370, "missing -period argument.")
    pin_names = [] if pins is None else _split_values(pins)
    waveform_edges = (
        [] if waveform is None else [float(edge) for edge in _split_values(waveform)]
    )
    _openroad_symbol("create_clock_py")(
        name or "",
        float(period),
        waveform_edges,
        bool(add),
        comment or "",
        pin_names,
    )


def create_generated_clock(
    design,
    port_pin_list,
    *,
    name=None,
    source=None,
    master_clock=None,
    divide_by=None,
    multiply_by=None,
    duty_cycle=None,
    invert=False,
    edges=None,
    edge_shift=None,
    combinational=False,
    add=False,
    comment="",
):
    """Create a generated clock using direct OpenSTA APIs."""
    edge_values = [] if edges is None else [int(edge) for edge in _split_values(edges)]
    shift_values = (
        [] if edge_shift is None else [float(shift) for shift in _split_values(edge_shift)]
    )
    _openroad_symbol("create_generated_clock_py")(
        "" if name is None else str(name),
        _require_objects("create_generated_clock", port_pin_list),
        bool(add),
        "" if source is None else str(source),
        source is not None,
        "" if master_clock is None else str(master_clock),
        master_clock is not None,
        0 if divide_by is None else int(divide_by),
        divide_by is not None,
        0 if multiply_by is None else int(multiply_by),
        multiply_by is not None,
        0.0 if duty_cycle is None else float(duty_cycle),
        duty_cycle is not None,
        bool(invert),
        bool(combinational),
        edge_values,
        edges is not None,
        shift_values,
        edge_shift is not None,
        comment or "",
    )


def set_propagated_clock(design, objects):
    """Set clocks or clock pins as propagated."""
    _openroad_symbol("set_propagated_clock_py")(_split_values(objects))


def unset_propagated_clock(design, objects):
    """Unset propagated-clock state on clocks or clock pins."""
    _openroad_symbol("unset_propagated_clock_py")(_split_values(objects))


def set_clock_latency(
    design,
    delay,
    objects,
    *,
    source=False,
    clock=None,
    rise=False,
    fall=False,
    min=False,
    max=False,
    early=False,
    late=False,
):
    """Set clock source/network latency on clocks or pins."""
    _openroad_symbol("set_clock_latency_py")(
        float(delay),
        _split_values(objects),
        bool(source),
        clock or "",
        bool(rise),
        bool(fall),
        bool(min),
        bool(max),
        bool(early),
        bool(late),
    )


def unset_clock_latency(design, objects, *, source=False, clock=None):
    """Unset clock source/network latency on clocks or pins."""
    _openroad_symbol("unset_clock_latency_py")(
        _require_objects("unset_clock_latency", objects),
        bool(source),
        clock or "",
    )


def set_driving_cell(
    design,
    ports,
    *,
    lib_cell=None,
    cell=None,
    library=None,
    pin=None,
    from_pin=None,
    input_transition_rise=0.0,
    input_transition_fall=0.0,
    multiply_by=None,
    dont_scale=False,
    no_design_rule=False,
    rise=False,
    fall=False,
    min=False,
    max=False,
):
    """Set an input port's driving Liberty cell."""
    if lib_cell is None:
        lib_cell = cell
    if lib_cell is None:
        utl.error(utl.STA, 454, "missing lib_cell argument.")
    if multiply_by is not None:
        _warn(utl.STA, 458, "multiply_by ignored.")
    if dont_scale:
        _warn(utl.STA, 459, "dont_scale ignored.")
    if no_design_rule:
        _warn(utl.STA, 460, "no_design_rule ignored.")
    _openroad_symbol("set_driving_cell_py")(
        str(lib_cell),
        library or "",
        pin or "",
        from_pin or "",
        float(input_transition_rise or 0.0),
        float(input_transition_fall or 0.0),
        _split_values(ports),
        bool(rise),
        bool(fall),
        bool(min),
        bool(max),
    )


def set_load(
    design,
    capacitance,
    objects,
    *,
    rise=False,
    fall=False,
    min=False,
    max=False,
    subtract_pin_load=False,
    pin_load=False,
    wire_load=False,
):
    """Set port or net load capacitance."""
    if capacitance <= 0:
        utl.error(utl.STA, 467, "capacitance must be positive.")
    _openroad_symbol("set_load_py")(
        float(capacitance),
        _split_values(objects),
        bool(rise),
        bool(fall),
        bool(min),
        bool(max),
        bool(subtract_pin_load),
        bool(pin_load),
        bool(wire_load),
    )


def set_layer_rc(
    design,
    *,
    layer=None,
    via=None,
    resistance=None,
    capacitance=None,
    corner=None,
):
    """Set per-layer or via RC using direct Python/C++ APIs.

    Numeric resistance and capacitance are expected in OpenSTA internal units
    (ohms/meter and farads/meter for routing layers).
    """
    if layer is not None and via is not None:
        utl.error(utl.EST, 201, "Use layer or via but not both.")
    if layer is None and via is None:
        utl.error(utl.EST, 209, "missing layer or via argument.")
    if layer is not None and resistance is None and capacitance is None:
        utl.error(utl.EST, 204, "missing capacitance or resistance argument.")
    if via is not None and resistance is None:
        utl.error(utl.EST, 208, "no resistance specified for via.")
    if capacitance is not None and capacitance <= 0:
        utl.error(utl.EST, 210, "capacitance must be positive.")
    if resistance is not None and resistance <= 0:
        utl.error(utl.EST, 211, "resistance must be positive.")
    _openroad_symbol("set_layer_rc_py")(
        layer or "",
        via or "",
        "" if corner is None else str(corner),
        0.0 if resistance is None else float(resistance),
        0.0 if capacitance is None else float(capacitance),
    )


def set_wire_rc(
    design,
    *,
    clock=False,
    signal=False,
    data=False,
    layer=None,
    layers=None,
    resistance=None,
    capacitance=None,
    h_resistance=None,
    h_capacitance=None,
    v_resistance=None,
    v_capacitance=None,
    corner=None,
):
    """Set default signal/clock wire RC using direct Python/C++ APIs.

    Numeric resistance and capacitance are expected in OpenSTA internal units
    (ohms/meter and farads/meter). The data flag is accepted for Tcl-shape
    compatibility and maps to signal.
    """
    if layers is not None and layer is not None:
        utl.error(utl.EST, 6, "Use layers or layer but not both.")
    if layers is not None and any(
        value is not None
        for value in [resistance, capacitance, h_resistance, h_capacitance, v_resistance, v_capacitance]
    ):
        utl.error(utl.EST, 1, "Use layers or resistance/capacitance but not both.")
    for name, value in [
        ("resistance", resistance),
        ("capacitance", capacitance),
        ("h_resistance", h_resistance),
        ("h_capacitance", h_capacitance),
        ("v_resistance", v_resistance),
        ("v_capacitance", v_capacitance),
    ]:
        if value is not None and value <= 0:
            utl.error(utl.EST, 14, f"{name} must be positive.")
    _openroad_symbol("set_wire_rc_py")(
        bool(clock),
        bool(signal or data),
        "" if layer is None else str(layer),
        _split_values(layers),
        "" if corner is None else str(corner),
        0.0 if resistance is None else float(resistance),
        0.0 if capacitance is None else float(capacitance),
        0.0 if h_resistance is None else float(h_resistance),
        0.0 if h_capacitance is None else float(h_capacitance),
        0.0 if v_resistance is None else float(v_resistance),
        0.0 if v_capacitance is None else float(v_capacitance),
    )


def set_routing_alpha(
    design,
    alpha,
    *,
    net=None,
    min_fanout=None,
    min_hpwl=None,
    clock_nets=False,
):
    """Set Steiner-tree routing alpha using direct Python/C++ APIs."""
    tool = getattr(utl, "STT", getattr(utl, "ORD", "STT"))
    alpha = float(alpha)
    if alpha < 0.0 or alpha > 1.0:
        utl.error(tool, 1, "The alpha value must be between 0.0 and 1.0.")
    selector_count = (
        int(net is not None)
        + int(min_fanout is not None)
        + int(min_hpwl is not None)
        + int(bool(clock_nets))
    )
    if selector_count > 1:
        utl.error(tool, 2, "Specify only one routing-alpha selector.")
    if clock_nets:
        utl.error(tool, 3, "set_routing_alpha clock_nets is not implemented in Python yet.")
    _openroad_symbol("set_routing_alpha_py")(
        alpha,
        _split_values(net),
        0 if min_fanout is None else int(min_fanout),
        0.0 if min_hpwl is None else float(min_hpwl),
    )


def suppress_message(design, tool, msg_id):
    """Suppress an OpenROAD logger message id for a tool."""
    _openroad_symbol("suppress_message_py")(tool, int(msg_id))


def unsuppress_message(design, tool, msg_id):
    """Unsuppress an OpenROAD logger message id for a tool."""
    _openroad_symbol("unsuppress_message_py")(tool, int(msg_id))


def suppress_msg(design, *msg_ids):
    """Suppress OpenSTA message ids."""
    _openroad_symbol("suppress_msg_py")([int(msg_id) for msg_id in _flatten_values(msg_ids)])


def unsuppress_msg(design, *msg_ids):
    """Unsuppress OpenSTA message ids."""
    _openroad_symbol("unsuppress_msg_py")([int(msg_id) for msg_id in _flatten_values(msg_ids)])


def place_inst(
    design,
    *,
    name,
    origin=None,
    location=None,
    orientation="R0",
    cell=None,
    status="PLACED",
):
    """Place or create an instance using direct OpenDB APIs."""
    if origin is None and location is None:
        _error(utl.ORD, 62, f"No origin or location specified for {name}.")
    if origin is not None and location is not None:
        _error(
            utl.ORD,
            63,
            f"origin and location specified for {name}, only one is supported.",
        )
    point = origin if origin is not None else location
    if len(point) != 2:
        _error(utl.ORD, 59 if origin is not None else 68, "point must have 2 numbers.")
    _openroad_symbol("place_inst_py")(
        name,
        float(point[0]),
        float(point[1]),
        origin is not None,
        orientation,
        "" if cell is None else cell,
        status,
    )


def global_route(
    design,
    *,
    guide_file=None,
    congestion_iterations=50,
    congestion_report_file=None,
    congestion_report_iter_step=0,
    grid_origin=(0, 0),
    critical_nets_percentage=None,
    skip_large_fanout_nets=None,
    allow_congestion=False,
    snapshot_batched_width=0,
    verbose=False,
    start_incremental=False,
    end_incremental=False,
    use_cugr=False,
    resistance_aware=False,
    infinite_cap=False,
):
    """Run global routing using direct Python/C++ APIs."""
    _require_tech(design, utl.GRT, 51)
    _require_block(design, utl.GRT, 52)

    router = design.getGlobalRouter()
    router.setUseCUGR(bool(use_cugr))
    router.setVerbose(bool(verbose))

    if grid_origin is None:
        grid_origin = (0, 0)
    if len(grid_origin) != 2:
        utl.error(utl.GRT, 55, "Wrong number of arguments for origin.")
    router.setGridOrigin(int(grid_origin[0]), int(grid_origin[1]))

    _is_positive_int(
        congestion_iterations, "congestion_iterations", utl.GRT, 56
    )
    router.setCongestionIterations(int(congestion_iterations))

    if congestion_report_file is not None:
        router.setCongestionReportFile(congestion_report_file)
    router.setCongestionReportIterStep(int(congestion_report_iter_step or 0))

    if critical_nets_percentage is not None:
        router.setCriticalNetsPercentage(
            _percent(critical_nets_percentage, "critical_nets_percentage", utl.GRT, 57)
        )
    if skip_large_fanout_nets is not None:
        _is_positive_int(skip_large_fanout_nets, "skip_large_fanout_nets", utl.GRT, 58)
        router.setSkipLargeFanoutNets(int(skip_large_fanout_nets))

    router.setAllowCongestion(bool(allow_congestion))
    router.setResistanceAware(bool(resistance_aware))
    router.setSnapshotBatchedWidth(int(snapshot_batched_width or 0))
    router.setInfiniteCapacity(bool(infinite_cap))

    if start_incremental and end_incremental:
        utl.error(
            utl.GRT,
            295,
            "Only one of start_incremental or end_incremental can be used.",
        )
    if start_incremental:
        router.startIncremental()
    elif end_incremental:
        router.endIncremental(True)
    else:
        router.setNumThreads(_thread_count())
        router.globalRoute(True)

    if guide_file is not None:
        write_guides(design, guide_file)


def repair_antennas(
    design,
    diode_cell=None,
    *,
    iterations=1,
    ratio_margin=0,
    jumper_only=False,
    diode_only=False,
    allow_congestion=False,
):
    """Repair antenna violations using direct Python/C++ APIs."""
    _require_block(design, utl.GRT, 104)
    router = design.getGlobalRouter()
    if not router.haveRoutes() and not router.haveDetailedRoutes():
        utl.error(utl.GRT, 45, "Run global_route before repair_antennas.")

    diode_mterm = None
    if diode_cell is not None:
        diode_master = design.getTech().getDB().findMaster(diode_cell)
        if diode_master is None:
            utl.error(utl.GRT, 69, f"Diode cell {diode_cell} not found.")

        non_pg_count = 0
        for mterm in diode_master.getMTerms():
            if mterm.getSigType() != "POWER" and mterm.getSigType() != "GROUND":
                diode_mterm = mterm
                non_pg_count += 1
        if non_pg_count > 1:
            utl.error(utl.GRT, 73, "Diode cell has more than one non power/ground port.")

    _is_positive_int(iterations, "iterations", utl.GRT, 70)
    router.setAllowCongestion(bool(allow_congestion))

    if jumper_only and diode_only:
        utl.error(utl.GRT, 294, "Only use either jumper_only or diode_only flag.")
    if ratio_margin < 0 or ratio_margin >= 100:
        _warn(utl.GRT, 215, "ratio_margin must be between 0 and 100 percent.")

    return router.repairAntennas(
        diode_mterm,
        int(iterations),
        float(ratio_margin),
        bool(jumper_only),
        bool(diode_only),
        _thread_count(),
    )


def write_guides(design, filename):
    """Write global route guides using direct Python/OpenDB APIs."""
    block = design.getBlock()
    if block is None:
        utl.error(utl.ODB, 103, "No block loaded.")
    block.writeGuides(filename)


def read_guides(design, filename):
    """Read global route guides using direct GlobalRouter APIs."""
    design.getGlobalRouter().readGuides(filename)


def write_global_route_segments(design, filename):
    """Write global route segments using direct GlobalRouter APIs."""
    design.getGlobalRouter().writeSegments(filename)


def read_global_route_segments(design, filename):
    """Read global route segments using direct GlobalRouter APIs."""
    design.getGlobalRouter().readSegments(filename)


def draw_route_segments(design, net_names, *, show_pin_locations=False):
    """Draw global route segments in the GUI using direct GRT/GUI APIs."""
    _require_block(design, utl.GRT, 223)
    grt = _grt_module()
    grt.clear_route_guides_py()
    for net_name in get_nets(design, net_names):
        net = design.getBlock().findNet(net_name)
        if net is not None:
            grt.draw_route_segments_py(net, bool(show_pin_locations))


def global_route_debug(
    design,
    *,
    net=None,
    st=False,
    rst=False,
    tree2D=False,
    tree3D=False,
    edges3D=False,
    saveSttInput=None,
):
    """Configure global-route debug rendering using direct GRT APIs."""
    if net is None:
        utl.error(utl.GRT, 269, "-net argument is required.")
    db_net = _find_net(design, net, utl.GRT, 231)
    _grt_module().global_route_debug_py(
        db_net, bool(st), bool(rst), bool(tree2D), bool(tree3D), bool(edges3D)
    )
    if saveSttInput is not None:
        design.getGlobalRouter().setSttInputFilename(saveSttInput)


def report_wire_length(
    design,
    *,
    net=None,
    file=None,
    global_route=False,
    detailed_route=False,
    verbose=False,
    summary=False,
):
    """Report routed wire length using direct GlobalRouter APIs."""
    _require_block(design, utl.GRT, 224)
    router = design.getGlobalRouter()
    global_route_wl = bool(global_route)
    detailed_route_wl = bool(detailed_route)
    if not global_route_wl and not detailed_route_wl:
        global_route_wl = router.haveRoutes()
        detailed_route_wl = router.haveDetailedRoutes()
    file_name = "" if file is None else file
    if file is not None:
        router.createWLReportFile(file_name, bool(verbose))
    if summary:
        router.reportLayerWireLengths(global_route_wl, detailed_route_wl)
        return
    if net is None:
        _error(utl.GRT, 238, "-net is required.")
    for db_net in _db_nets_from_patterns(design, net):
        if _enum_name(db_net.getSigType()) in ("POWER", "GROUND") or db_net.isSpecial():
            continue
        router.reportNetWireLength(
            db_net, global_route_wl, detailed_route_wl, bool(verbose), file_name
        )


def estimate_path_resistance(
    design,
    pin1_name,
    pin2_name,
    *,
    layer1=None,
    layer2=None,
    verbose=False,
):
    """Estimate routing resistance between two pins using direct GlobalRouter APIs."""
    if (layer1 is None) != (layer2 is None):
        _error(utl.GRT, 288, "Both or neither layer1 and layer2 must be provided.")
    return _openroad_symbol("estimate_path_resistance_py")(
        pin1_name,
        pin2_name,
        "" if layer1 is None else layer1,
        "" if layer2 is None else layer2,
        bool(verbose),
    )


def write_macro_placement(design, filename):
    """Write macro placement script using direct Python/OpenDB APIs."""
    block = design.getBlock()
    if block is None:
        utl.error(utl.ODB, 439, "No design loaded. Cannot write macro placement.")
    macro_placement = _odb_module().generateMacroPlacementString(block)
    with open(filename, "w", encoding="utf-8") as stream:
        stream.write(macro_placement)
        stream.write("\n")


def create_blockage(
    design,
    *,
    region=None,
    inst=None,
    max_density=0.0,
    soft=False,
):
    """Create a placement blockage using direct Python/OpenDB APIs."""
    block = _require_block(design, utl.ODB, 1010)
    x1, y1, x2, y2 = _parse_odb_rect(
        design,
        region,
        invalid_msg_id=1010,
        order_msg_id=1011,
        command_name="create_blockage",
    )
    _check_rect_inside_die(design, block, (x1, y1, x2, y2), msg_id=1014)

    inst_obj = None
    if inst is not None:
        inst_obj = block.findInst(inst)
        if inst_obj is None:
            utl.error(utl.ODB, 1012, f"Instance '{inst}' not found in design.")

    density = float(max_density or 0.0)
    is_soft = bool(soft)
    if density != 0.0 and (density < 0.0 or density > 100.0):
        utl.error(utl.ODB, 1013, f"Max density must be between 0.0 and 100, got: {density}")
    if density != 0.0 and is_soft:
        _warn(utl.ODB, 1016, "Soft flag ignored as density was passed as argument.")

    blockage = _odb_module().dbBlockage_create(block, x1, y1, x2, y2, inst_obj)
    if blockage is None:
        utl.error(utl.ODB, 1015, "Failed to create blockage.")

    if density > 0.0:
        blockage.setMaxDensity(density)
    elif is_soft:
        blockage.setSoft()
    return blockage


def create_obstruction(
    design,
    *,
    region=None,
    layer=None,
    inst=None,
    slot=False,
    fill=False,
    except_pg=False,
    min_spacing=None,
    effective_width=None,
):
    """Create a routing obstruction using direct Python/OpenDB APIs."""
    block = _require_block(design, utl.ODB, 1019)
    if layer is None:
        utl.error(utl.ODB, 1017, "layer is required.")
    db_layer = _find_tech_layer(design, layer, utl.ODB, 1018)
    x1, y1, x2, y2 = _parse_odb_rect(
        design,
        region,
        invalid_msg_id=1019,
        order_msg_id=1020,
        command_name="create_obstruction",
    )

    inst_obj = None
    if inst is not None:
        inst_obj = block.findInst(inst)
        if inst_obj is None:
            utl.error(utl.ODB, 1021, f"Instance '{inst}' not found in design.")

    obstruction = _odb_module().dbObstruction_create(
        block, db_layer, x1, y1, x2, y2, inst_obj
    )
    if obstruction is None:
        utl.error(utl.ODB, 1022, "Failed to create obstruction.")

    if slot:
        obstruction.setSlotObstruction()
    if fill:
        obstruction.setFillObstruction()
    if except_pg:
        obstruction.setExceptPGNetsObstruction()
    if min_spacing is not None:
        obstruction.setMinSpacing(_microns_to_dbu(design, min_spacing))
    if effective_width is not None:
        obstruction.setEffectiveWidth(_microns_to_dbu(design, effective_width))
    return obstruction


def create_physical_cluster(design, cluster_name):
    """Create an OpenDB physical cluster group."""
    block = _require_block(design, utl.ODB, 308)
    group = _odb_module().dbGroup_create(block, cluster_name)
    if group is None:
        utl.error(utl.ODB, 309, "duplicate group name.")
    return group


def create_child_physical_clusters(design, *, top_module=False, modinst=None):
    """Create physical clusters for a module's children using OpenDB APIs."""
    block = _require_block(design, utl.ODB, 310)
    if top_module:
        module = block.getTopModule()
    elif modinst is not None:
        db_modinst = block.findModInst(modinst)
        module = None if db_modinst is None else db_modinst.getMaster()
    else:
        utl.error(utl.ODB, 311, "please define either top module or the modinst path.")

    if module is None:
        utl.error(utl.ODB, 312, "module does not exist.")

    odb = _odb_module()
    module_instance = module.getModInst()
    for child_modinst in module.getChildren():
        cluster_name = f"{module.getName()}_{child_modinst.getName()}"
        group = odb.dbGroup_create(block, cluster_name)
        if group is None:
            utl.error(utl.ODB, 313, "duplicate group name.")
        group.addModInst(child_modinst)

    insts = list(module.getInsts())
    if insts:
        if module_instance is None:
            cluster_name = f"{module.getName()}_glue"
        else:
            parent = module_instance.getParent()
            cluster_name = f"{parent.getName()}_{module_instance.getName()}_glue"
        group = odb.dbGroup_create(block, cluster_name)
        if group is None:
            utl.error(utl.ODB, 314, "duplicate group name.")
        for inst in insts:
            group.addInst(inst)


def create_voltage_domain(design, domain_name, *, area=None):
    """Create a voltage-domain region/group with a DBU box."""
    if area is None:
        utl.error(utl.ODB, 316, "please define area.")
    values = [float(value) for value in _split_values(area)]
    if len(values) != 4:
        utl.error(utl.ODB, 315, "area is a list of 4 coordinates.")
    for value in values:
        if value < 0:
            utl.error(utl.ODB, 315, "area coordinates must be non-negative.")

    block = _require_block(design, utl.ODB, 317)
    odb = _odb_module()
    region = odb.dbRegion_create(block, domain_name)
    if region is None:
        utl.error(utl.ODB, 318, "duplicate region name.")
    llx, lly, urx, ury = [_microns_to_dbu(design, value) for value in values]
    odb.dbBox_create(region, llx, lly, urx, ury)
    group = odb.dbGroup_create(region, domain_name)
    if group is None:
        utl.error(utl.ODB, 319, "duplicate group name.")
    group.setType("VOLTAGE_DOMAIN")
    return group


def delete_physical_cluster(design, cluster_name):
    """Delete a physical-cluster group."""
    block = _require_block(design, utl.ODB, 320)
    group = _find_odb_group(block, cluster_name, 321)
    if _is_voltage_domain_group(group):
        utl.error(utl.ODB, 322, "group is not of physical cluster type.")
    _odb_module().dbGroup_destroy(group)


def delete_voltage_domain(design, domain_name):
    """Delete a voltage-domain group."""
    block = _require_block(design, utl.ODB, 323)
    group = _find_odb_group(block, domain_name, 324)
    if _is_physical_cluster_group(group):
        utl.error(utl.ODB, 325, "group is not of voltage domain type.")
    _odb_module().dbGroup_destroy(group)


def assign_power_net(design, *, domain=None, net=None):
    """Assign a power net to a voltage-domain group."""
    _assign_domain_net(design, domain, net, power=True)


def assign_ground_net(design, *, domain=None, net=None):
    """Assign a ground net to a voltage-domain group."""
    _assign_domain_net(design, domain, net, power=False)


def add_to_physical_cluster(
    design,
    cluster_name,
    *,
    modinst=None,
    inst=None,
    physical_cluster=None,
):
    """Add module instances, instances, or child groups to a physical cluster."""
    block = _require_block(design, utl.ODB, 338)
    group = _find_odb_group(block, cluster_name, 339, "cluster does not exist.")
    if _is_voltage_domain_group(group):
        utl.error(utl.ODB, 340, "group is not of physical cluster type.")

    if modinst is not None:
        db_modinst = block.findModInst(modinst)
        if db_modinst is None:
            utl.error(utl.ODB, 341, "modinst does not exist.")
        group.addModInst(db_modinst)
    if inst is not None:
        db_inst = block.findInst(inst)
        if db_inst is None:
            utl.error(utl.ODB, 342, "inst does not exist.")
        group.addInst(db_inst)
    if physical_cluster is not None:
        child = _find_odb_group(block, physical_cluster, 343, "child physical cluster does not exist.")
        if _is_voltage_domain_group(child):
            utl.error(utl.ODB, 344, "child group is not of physical cluster type.")
        group.addGroup(child)


def remove_from_physical_cluster(
    design,
    cluster_name,
    *,
    parent_module=None,
    modinst=None,
    inst=None,
    physical_cluster=None,
):
    """Remove module instances, instances, or child groups from a physical cluster."""
    block = _require_block(design, utl.ODB, 345)
    group = _find_odb_group(block, cluster_name, 346, "cluster does not exist.")
    if _is_voltage_domain_group(group):
        utl.error(utl.ODB, 347, "group is not of physical cluster type.")

    if parent_module is not None:
        module = block.findModule(parent_module)
        if module is None:
            utl.error(utl.ODB, 348, "parent module does not exist.")
        db_modinst = module.findModInst(modinst)
        if db_modinst is None:
            utl.error(utl.ODB, 349, "modinst does not exist.")
        group.removeModInst(db_modinst)
    if inst is not None:
        db_inst = block.findInst(inst)
        if db_inst is None:
            utl.error(utl.ODB, 350, "inst does not exist.")
        group.removeInst(db_inst)
    if physical_cluster is not None:
        child = _find_odb_group(block, physical_cluster, 351, "child physical cluster does not exist.")
        if _is_voltage_domain_group(child):
            utl.error(utl.ODB, 352, "child group is not of physical cluster type.")
        group.removeGroup(child)


def report_physical_clusters(design):
    """Report physical-cluster OpenDB groups."""
    block = _require_block(design, utl.ODB, 353)
    utl.report("\nReporting Physical Clusters")
    for group in block.getGroups():
        if _is_physical_cluster_group(group):
            report_group(design, group)


def report_voltage_domains(design):
    """Report voltage-domain OpenDB groups."""
    block = _require_block(design, utl.ODB, 354)
    utl.report("\nReporting Voltage Domains")
    for group in block.getGroups():
        if _is_voltage_domain_group(group):
            report_group(design, group)


def report_group(design, group):
    """Report one OpenDB group object."""
    group_type = "Physical Cluster" if _is_physical_cluster_group(group) else "Voltage Domain"
    utl.report(f"{group_type}: {group.getName()}")
    if group.hasBox():
        rect = group.getBox()
        utl.report(f"  * Box : ({rect.xMin()},{rect.yMin()}) ({rect.xMax()},{rect.yMax()})")
    _report_group_items("ModInsts", group.getModInsts(), "getHierarchalName")
    _report_group_items("Insts", group.getInsts(), "getName")
    _report_group_items("Children", group.getGroups(), "getName")
    _report_group_items("Power Nets", group.getPowerNets(), "getName")
    _report_group_items("Ground Nets", group.getGroundNets(), "getName")


def design_is_routed(design, *, verbose=False):
    """Return whether the design is fully routed using direct OpenDB APIs."""
    block = design.getBlock()
    if block is None:
        utl.error(utl.ODB, 223, "please load the design before trying to use this command.")
    return block.designIsRouted(bool(verbose))


def detailed_route(
    design,
    *,
    output_maze="",
    output_drc="",
    output_guide_coverage="",
    db_process_node="",
    disable_via_gen=False,
    droute_end_iter=-1,
    via_in_pin_bottom_layer="",
    via_in_pin_top_layer="",
    via_access_layer="",
    or_seed=-1,
    or_k=0,
    bottom_routing_layer=None,
    top_routing_layer=None,
    verbose=1,
    distributed=False,
    remote_host=None,
    remote_port=None,
    shared_volume=None,
    cloud_size=None,
    clean_patches=False,
    no_pin_access=False,
    single_step_dr=False,
    min_access_points=-1,
    save_guide_updates=False,
    repair_pdn_vias="",
    drc_report_iter_step=0,
):
    """Run detailed routing using direct Python/C++ APIs."""
    if bottom_routing_layer is not None:
        utl.error(
            utl.DRT,
            509,
            "-bottom_routing_layer is deprecated. Use set_routing_layers command instead.",
        )
    if top_routing_layer is not None:
        utl.error(
            utl.DRT,
            510,
            "-top_routing_layer is deprecated. Use set_routing_layers command instead.",
        )
    max_droute_end_iter = 64
    if droute_end_iter != -1:
        _is_positive_int(droute_end_iter, "droute_end_iter", utl.DRT, 512)
        if droute_end_iter > max_droute_end_iter:
            _warn(
                utl.DRT,
                518,
                "-droute_end_iter cannot be greater than 64. Setting "
                "-droute_end_iter to 64.",
            )
            droute_end_iter = max_droute_end_iter
    _is_positive_int(verbose, "verbose", utl.DRT, 513)
    if min_access_points != -1:
        _non_negative_cardinal(min_access_points, "min_access_points", utl.DRT, 515)

    drt = _drt_module()
    if distributed:
        if remote_host is None:
            utl.error(utl.DRT, 506, "-remote_host is required for distributed routing.")
        if remote_port is None:
            utl.error(utl.DRT, 507, "-remote_port is required for distributed routing.")
        if shared_volume is None:
            utl.error(utl.DRT, 508, "-shared_volume is required for distributed routing.")
        if cloud_size is None:
            utl.error(utl.DRT, 516, "-cloud_size is required for distributed routing.")
        drt.detailed_route_distributed_py(
            remote_host, int(remote_port), shared_volume, int(cloud_size)
        )

    drt.detailed_route_cmd_py(
        output_maze or "",
        output_drc or "",
        output_guide_coverage or "",
        db_process_node or "",
        not disable_via_gen,
        int(droute_end_iter),
        via_in_pin_bottom_layer or "",
        via_in_pin_top_layer or "",
        via_access_layer or "",
        int(or_seed),
        float(or_k),
        int(verbose),
        bool(clean_patches),
        bool(no_pin_access),
        bool(single_step_dr),
        int(min_access_points),
        bool(save_guide_updates),
        repair_pdn_vias or "",
        int(drc_report_iter_step),
    )


def detailed_route_debug(
    design,
    *,
    pa=False,
    ta=False,
    dr=False,
    maze=False,
    net="",
    pin="",
    box=None,
    dump_last_worker=False,
    iter=0,
    pa_markers=False,
    dump_dr=False,
    dump_dir="",
    snapshot_dir=".",
    pa_edge=False,
    pa_commit=False,
    write_net_tracks=False,
):
    """Configure detailed-route debug settings using direct TritonRoute APIs."""
    if dump_dr and not dump_dir:
        utl.error(utl.DRT, 2008, "-dump_dir is required for debugging with -dump_dr.")

    x1 = y1 = x2 = y2 = -1
    if box is not None:
        values = _split_values(box)
        if len(values) != 4:
            utl.error(utl.DRT, 118, "-box is a list of 4 coordinates.")
        x1, y1, x2, y2 = [int(value) for value in values]
        _is_positive_int(x1, "box x1", utl.DRT, 118)
        _is_positive_int(y1, "box y1", utl.DRT, 118)

    router = design.getTritonRoute()
    router.setDebugNetName(net or "")
    router.setDebugPinName(pin or "")
    router.setDebugDR(bool(dr))
    router.setDebugDumpDR(bool(dump_dr), dump_dir or "")
    router.setDebugSnapshotDir(snapshot_dir or ".")
    router.setDebugPA(bool(pa))
    router.setDebugMaze(bool(maze))
    router.setDebugBox(x1, y1, x2, y2)
    router.setDebugIter(int(iter))
    router.setDebugPaMarkers(bool(pa_markers))
    router.setDebugPaEdge(bool(pa_edge))
    router.setDebugPaCommit(bool(pa_commit))
    router.setDebugTA(bool(ta))
    router.setDebugWriteNetTracks(bool(write_net_tracks))
    router.setDumpLastWorker(bool(dump_last_worker))


def pin_access(
    design,
    *,
    db_process_node="",
    bottom_routing_layer=None,
    top_routing_layer=None,
    via_access_layer="",
    via_in_pin_bottom_layer="",
    via_in_pin_top_layer="",
    min_access_points=-1,
    verbose=1,
    distributed=False,
    remote_host=None,
    remote_port=None,
    shared_volume=None,
    cloud_size=None,
):
    """Run pin access using direct Python/C++ APIs."""
    if bottom_routing_layer is not None:
        utl.error(
            utl.DRT,
            511,
            "-bottom_routing_layer is deprecated. Use set_routing_layers command instead.",
        )
    if top_routing_layer is not None:
        utl.error(
            utl.DRT,
            514,
            "-top_routing_layer is deprecated. Use set_routing_layers command instead.",
        )
    _is_positive_int(verbose, "verbose", utl.DRT, 513)
    if min_access_points != -1:
        _non_negative_cardinal(min_access_points, "min_access_points", utl.DRT, 515)

    drt = _drt_module()
    if distributed:
        if remote_host is None:
            utl.error(utl.DRT, 552, "-remote_host is required for distributed routing.")
        if remote_port is None:
            utl.error(utl.DRT, 553, "-remote_port is required for distributed routing.")
        if shared_volume is None:
            utl.error(utl.DRT, 554, "-shared_volume is required for distributed routing.")
        if cloud_size is None:
            utl.error(utl.DRT, 555, "-cloud_size is required for distributed routing.")
        drt.detailed_route_distributed_py(
            remote_host, int(remote_port), shared_volume, int(cloud_size)
        )

    drt.pin_access_cmd_py(
        db_process_node or "",
        via_access_layer or "",
        int(verbose),
        int(min_access_points),
        via_in_pin_bottom_layer or "",
        via_in_pin_top_layer or "",
    )


def all_pins_placed(design):
    """Return whether all top-level pins have placed/fixed statuses."""
    block = design.getBlock()
    if block is None:
        utl.error(utl.ODB, 356, "No design block found.")
    for bterm in block.getBTerms():
        status = bterm.getFirstPinPlacementStatus()
        if hasattr(status, "isPlaced"):
            if not status.isPlaced():
                return False
        elif str(status) not in ["PLACED", "LOCKED", "FIRM", "COVER"]:
            return False
    return True


def analyze_power_grid(
    design,
    *,
    vsrc=None,
    outfile=None,
    error_file=None,
    allow_reuse=False,
    enable_em=False,
    em_outfile=None,
    net=None,
    corner=None,
    source_type=2,
):
    """Analyze PDN IR drop using direct Python/C++ APIs."""
    if not net:
        utl.error(utl.PSM, 154, "Argument 'net' not specified.")
    em_outfile = em_outfile or ""
    if em_outfile and not enable_em:
        utl.error(utl.PSM, 155, "EM outfile defined without EM enable flag.")

    pdnsim = design.getPDNSim()
    pdnsim.analyzePowerGrid(
        _find_net(design, net, utl.PSM, 156),
        _find_corner(design, corner),
        source_type,
        outfile or "",
        allow_reuse,
        enable_em,
        em_outfile,
        error_file or "",
        vsrc or "",
    )


def check_power_grid(design, *, net=None, error_file=None, require_bterm=True):
    """Check PDN connectivity using direct Python/C++ APIs."""
    if not net:
        utl.error(utl.PSM, 157, "Argument 'net' not specified to check_power_grid.")
    res = design.getPDNSim().checkConnectivity(
        _find_net(design, net, utl.PSM, 158),
        False,
        error_file or "",
        require_bterm,
    )
    if res == 0:
        utl.error(utl.PSM, 169, "Check connectivity failed.")
    return res


def write_pg_spice(design, *, vsrc=None, outfile=None, net=None, corner=None, source_type=2):
    """Write PDN SPICE network using direct Python/C++ APIs."""
    if not net:
        utl.error(utl.PSM, 160, "Argument 'net' not specified.")
    design.getPDNSim().writeSpiceNetwork(
        _find_net(design, net, utl.PSM, 161),
        _find_corner(design, corner),
        source_type,
        outfile or "",
        vsrc or "",
    )


def set_pdnsim_net_voltage(design, *, net=None, voltage=None, corner=None):
    """Set PDNSim net voltage using direct Python/C++ APIs."""
    if not net or voltage is None:
        utl.error(
            utl.PSM,
            162,
            "Argument -net or -voltage not specified. Please specify both.",
        )
    design.getPDNSim().setNetVoltage(
        _find_net(design, net, utl.PSM, 163), _find_corner(design, corner), float(voltage)
    )


def set_pdnsim_inst_power(design, *, inst=None, power=None, corner=None):
    """Set PDNSim instance power using direct Python/C++ APIs."""
    if not inst or power is None:
        utl.error(
            utl.PSM,
            170,
            "Argument -inst or -power not specified. Please specify both.",
        )
    design.getPDNSim().setInstPower(
        _find_inst(design, inst, utl.PSM, 171), _find_corner(design, corner), float(power)
    )


def set_pdnsim_source_settings(
    design,
    *,
    bump_dx=0,
    bump_dy=0,
    bump_size=0,
    bump_interval=0,
    strap_track_pitch=0,
    external_resistance=0.0,
):
    """Set generated PDNSim source settings using a direct Python/C++ helper."""
    _openroad_symbol("set_pdnsim_source_settings_py")(
        int(bump_dx),
        int(bump_dy),
        int(bump_size),
        int(bump_interval),
        int(strap_track_pitch),
        float(external_resistance),
    )


def insert_decap(design, *, target_cap=None, cells=None, net=None):
    """Insert decap cells using direct Python/C++ APIs."""
    if target_cap is None or not _is_positive_float(target_cap, "target_cap", utl.PSM, 172):
        return
    if cells is None:
        utl.error(utl.PSM, 173, "Missing mandatory argument -cells.")

    pdnsim = design.getPDNSim()
    target_cap_sta = _openroad_symbol("capacitance_per_distance_ui_to_sta_py")(
        float(target_cap)
    )

    for cell_name, decap in _decap_cell_pairs(cells):
        if not _is_positive_float(decap, "cells", utl.PSM, 174):
            continue
        decap_value_sta = _openroad_symbol("capacitance_per_distance_ui_to_sta_py")(
            float(decap)
        )
        matched = False
        for lib in design.getTech().getDB().getLibs():
            for master in lib.getMasters():
                if fnmatch.fnmatch(master.getConstName(), cell_name):
                    pdnsim.addDecapMaster(master, decap_value_sta)
                    matched = True
        if not matched:
            _warn(utl.PSM, 280, f"{cell_name} did not match any masters.")

    pdnsim.insertDecapCells(target_cap_sta, net or "")


def estimate_parasitics(
    design,
    *,
    placement=False,
    global_routing=False,
    spef_file=None,
):
    """Estimate parasitics using direct Python SWIG APIs."""
    if placement and global_routing:
        utl.error(
            utl.EST,
            4,
            "Only one of placement or global_routing may be specified.",
        )
    if placement:
        source = "placement"
    elif global_routing:
        source = "global_routing"
    else:
        utl.error(utl.EST, 3, "missing placement or global_routing flag.")
    _openroad_symbol("estimate_parasitics_py")(source, spef_file or "")


def cut_rows(
    design,
    *,
    endcap_master=None,
    halo_width_x=-1,
    halo_width_y=-1,
    row_min_width=-1,
):
    """Cut placement rows using direct Python/C++ APIs."""
    tap = _tap_module()
    options = tap.Options()
    if endcap_master is not None:
        options.endcap_master = _find_master(design, endcap_master, utl.TAP, 34)
    options.halo_x = _microns_to_dbu(design, halo_width_x)
    options.halo_y = _microns_to_dbu(design, halo_width_y)
    options.row_min_width = _microns_to_dbu(design, row_min_width)
    design.getTapcell().cutRows(options)


def tapcell_ripup(design, *, tap_prefix="TAP_", endcap_prefix="PHY_"):
    """Remove tapcells/endcaps using direct Tapcell APIs."""
    _require_block(design, utl.TAP, 2)
    tap = design.getTapcell()
    tap.setTapPrefix(tap_prefix)
    tap.setEndcapPrefix(endcap_prefix)
    taps_removed = tap.removeCells(tap_prefix)
    endcaps_removed = tap.removeCells(endcap_prefix)
    if hasattr(utl, "info"):
        utl.info(utl.TAP, 100, f"Removed {taps_removed} tapcells.")
        utl.info(utl.TAP, 101, f"Removed {endcaps_removed} endcaps.")
    tap.reset()


def place_tapcells(design, *, master, distance=-1):
    """Place tapcells using direct Tapcell APIs."""
    _require_block(design, utl.TAP, 2)
    tap_mod = _tap_module()
    options = tap_mod.Options()
    options.tapcell_master = _find_tap_master(design, master)
    options.dist = _microns_to_dbu(design, distance)
    design.getTapcell().placeTapcells(options)


def place_endcaps(
    design,
    *,
    corner=None,
    edge_corner=None,
    endcap=None,
    endcap_horizontal=None,
    endcap_vertical=None,
    prefix="PHY_",
    left_top_corner=None,
    right_top_corner=None,
    left_bottom_corner=None,
    right_bottom_corner=None,
    left_top_edge=None,
    right_top_edge=None,
    left_bottom_edge=None,
    right_bottom_edge=None,
    left_edge=None,
    right_edge=None,
    top_edge=None,
    bottom_edge=None,
):
    """Place endcaps using direct Tapcell APIs."""
    _require_block(design, utl.TAP, 6)
    _openroad_symbol("place_endcaps_py")(
        _find_optional_tap_master(design, left_top_corner or corner),
        _find_optional_tap_master(design, right_top_corner or corner),
        _find_optional_tap_master(design, left_bottom_corner or corner),
        _find_optional_tap_master(design, right_bottom_corner or corner),
        _find_optional_tap_master(design, left_top_edge or edge_corner or corner),
        _find_optional_tap_master(design, right_top_edge or edge_corner or corner),
        _find_optional_tap_master(design, left_bottom_edge or edge_corner or corner),
        _find_optional_tap_master(design, right_bottom_edge or edge_corner or corner),
        _find_optional_tap_masters(design, top_edge or endcap_horizontal or endcap),
        _find_optional_tap_masters(design, bottom_edge or endcap_horizontal or endcap),
        _find_optional_tap_master(design, left_edge or endcap_vertical or endcap),
        _find_optional_tap_master(design, right_edge or endcap_vertical or endcap),
        prefix,
    )


def configure_cts_characterization(
    design, *, max_cap=None, max_slew=None, slew_steps=None, cap_steps=None
):
    """Configure CTS characterization using direct Python/C++ APIs."""
    parms = design.getTritonCts().getParms()
    if max_cap is not None:
        parms.setMaxCharCap(float(max_cap))
    if max_slew is not None:
        parms.setMaxCharSlew(float(max_slew))
    if slew_steps is not None:
        _non_negative_cardinal(slew_steps, "slew_steps", utl.CTS, 605)
        parms.setSlewSteps(int(slew_steps))
    if cap_steps is not None:
        _non_negative_cardinal(cap_steps, "cap_steps", utl.CTS, 605)
        parms.setCapSteps(int(cap_steps))


def clock_gating(
    design, *, min_instances=None, max_cover=None, dump_dir=""
):
    """Run clock gating using direct Python/C++ APIs."""
    cgt = design.getClockGating()
    if min_instances is not None:
        cgt.setMinInstances(int(min_instances))
    if max_cover is not None:
        cgt.setMaxCover(int(max_cover))
    cgt.setDumpDir(dump_dir)
    cgt.run()


def set_cts_config(
    design,
    *,
    apply_ndr=None,
    branching_point_buffers_distance=None,
    buf_list=None,
    clock_buffer_footprint=None,
    clock_buffer_string=None,
    clustering_exponent=None,
    clustering_unbalance_ratio=None,
    delay_buffer_derate=None,
    distance_between_buffers=None,
    library=None,
    macro_clustering_max_diameter=None,
    macro_clustering_size=None,
    num_static_layers=None,
    root_buf=None,
    sink_buffer_max_cap_derate=None,
    sink_clustering_levels=None,
    sink_clustering_max_diameter=None,
    sink_clustering_size=None,
    skip_nets=None,
    tree_buf=None,
    wire_unit=None,
):
    """Set CTS configuration using direct Python/C++ APIs."""
    cts = design.getTritonCts()
    parms = cts.getParms()
    if apply_ndr is not None:
        parms.setApplyNDR(apply_ndr)
    if clock_buffer_string is not None or clock_buffer_footprint is not None:
        _error(
            utl.CTS,
            136,
            "clock_buffer_string/clock_buffer_footprint need direct Resizer "
            "clock-buffer pattern helpers.",
        )
    if branching_point_buffers_distance is not None:
        parms.setVertexBuffersEnabled(True)
        parms.setVertexBufferDistance(
            design.micronToDBU(float(branching_point_buffers_distance))
        )
    if buf_list is not None:
        cts.setBufferList(" ".join(_split_values(buf_list)))
    if clustering_exponent is not None:
        _is_positive_int(clustering_exponent, "clustering_exponent", utl.CTS, 605)
        parms.setClusteringPower(int(clustering_exponent))
    if clustering_unbalance_ratio is not None:
        parms.setClusteringCapacity(float(clustering_unbalance_ratio))
    if delay_buffer_derate is not None:
        if delay_buffer_derate < 0.0:
            _error(
                utl.CTS,
                129,
                "delay_buffer_derate needs to be greater than or equal to 0.",
            )
        parms.setDelayBufferDerate(float(delay_buffer_derate))
    if distance_between_buffers is not None:
        parms.setSimpleSegmentsEnabled(True)
        parms.setBufferDistance(design.micronToDBU(float(distance_between_buffers)))
    if library is not None:
        parms.setCtsLibrary(library)
    if macro_clustering_max_diameter is not None:
        parms.setMacroMaxDiameter(float(macro_clustering_max_diameter))
    if macro_clustering_size is not None:
        _is_positive_int(macro_clustering_size, "macro_clustering_size", utl.CTS, 605)
        parms.setMacroClusteringSize(int(macro_clustering_size))
    if num_static_layers is not None:
        _non_negative_cardinal(num_static_layers, "num_static_layers", utl.CTS, 605)
        parms.setNumStaticLayers(int(num_static_layers))
    if root_buf is not None:
        cts.setRootBuffer(root_buf)
    if sink_buffer_max_cap_derate is not None:
        if sink_buffer_max_cap_derate > 1.0 or sink_buffer_max_cap_derate < 0.0:
            _error(
                utl.CTS,
                130,
                "sink_buffer_max_cap_derate needs to be between 0 and 1.0.",
            )
        parms.setSinkBufferMaxCapDerate(float(sink_buffer_max_cap_derate))
    if sink_clustering_levels is not None:
        _non_negative_cardinal(
            sink_clustering_levels, "sink_clustering_levels", utl.CTS, 605
        )
        parms.setSinkClusteringLevels(int(sink_clustering_levels))
    if sink_clustering_max_diameter is not None:
        parms.setMaxDiameter(float(sink_clustering_max_diameter))
    if sink_clustering_size is not None:
        _is_positive_int(sink_clustering_size, "sink_clustering_size", utl.CTS, 605)
        parms.setSinkClusteringSize(int(sink_clustering_size))
    if skip_nets is not None:
        for db_net in _db_nets_from_patterns(design, skip_nets):
            parms.setSkipNets(db_net)
    if tree_buf is not None:
        parms.setTreeBuffer(tree_buf)
    if wire_unit is not None:
        _is_positive_int(wire_unit, "wire_unit", utl.CTS, 605)
        parms.setWireSegmentUnit(int(wire_unit))


def report_cts_config(design):
    """Report CTS configuration using direct Python/C++ APIs."""
    _require_block(design, utl.CTS, 131)
    cts = design.getTritonCts()
    parms = cts.getParms()
    parms.setDbUnits(-1)
    values = {
        "-apply_ndr": parms.getApplyNdrName(),
        "-buf_list": _undefined_if_empty(parms.getBufferListToString()),
        "-clock_buffer_footprint": "unset",
        "-clock_buffer_string": "unset",
        "-branching_point_buffers_distance": parms.getVertexBufferDistance(),
        "-clustering_exponent": parms.getClusteringPower(),
        "-clustering_unbalance_ratio": parms.getClusteringCapacity(),
        "-delay_buffer_derate": parms.getDelayBufferDerate(),
        "-distance_between_buffers": parms.getBufferDistance(),
        "-library": _undefined_if_empty(parms.getCtsLibrary()),
        "-macro_clustering_max_diameter": parms.getMacroMaxDiameter(),
        "-macro_clustering_size": parms.getMacroSinkClusteringSize(),
        "-num_static_layers": parms.getNumStaticLayers(),
        "-root_buf": _undefined_if_empty(cts.getRootBufferToString()),
        "-sink_buffer_max_cap_derate": parms.getSinkBufferMaxCapDerate(),
        "-sink_clustering_levels": parms.getSinkClusteringLevels(),
        "-sink_clustering_max_diameter": parms.getMaxDiameter(),
        "-sink_clustering_size": parms.getSinkClusteringSize(),
        "-skip_nets": _undefined_if_empty(parms.getSkipNetsToString()),
        "-tree_buf": _undefined_if_empty(parms.getTreeBuffer()),
        "-wire_unit": parms.getWireSegmentUnit(),
    }
    parms.setDbUnits(design.getBlock().getDbUnitsPerMicron())
    utl.report("*****************************************************")
    utl.report("CTS config:")
    for name, value in values.items():
        utl.report(f"{name + ':':<38} {value}")
    utl.report("*****************************************************")


def reset_cts_config(
    design,
    *,
    apply_ndr=False,
    branching_point_buffers_distance=False,
    buf_list=False,
    clock_buffer_footprint=False,
    clock_buffer_string=False,
    clustering_exponent=False,
    clustering_unbalance_ratio=False,
    delay_buffer_derate=False,
    distance_between_buffers=False,
    library=False,
    macro_clustering_max_diameter=False,
    macro_clustering_size=False,
    num_static_layers=False,
    root_buf=False,
    sink_buffer_max_cap_derate=False,
    sink_clustering_levels=False,
    sink_clustering_max_diameter=False,
    sink_clustering_size=False,
    skip_nets=False,
    tree_buf=False,
    wire_unit=False,
):
    """Reset CTS configuration using direct Python/C++ APIs."""
    if clock_buffer_footprint or clock_buffer_string:
        _error(
            utl.CTS,
            137,
            "clock_buffer_string/clock_buffer_footprint reset needs direct "
            "Resizer clock-buffer pattern helpers.",
        )
    flags = locals().copy()
    flags.pop("design")
    reset_all = not any(flags.values())
    cts = design.getTritonCts()
    parms = cts.getParms()
    if reset_all or apply_ndr:
        parms.resetApplyNDR()
    if reset_all or branching_point_buffers_distance:
        parms.resetVertexBufferDistance()
    if reset_all or buf_list:
        parms.resetBufferList()
    if reset_all or clustering_exponent:
        parms.resetClusteringPower()
    if reset_all or clustering_unbalance_ratio:
        parms.resetClusteringCapacity()
    if reset_all or delay_buffer_derate:
        parms.resetDelayBufferDerate()
    if reset_all or distance_between_buffers:
        parms.resetBufferDistance()
    if reset_all or library:
        parms.resetCtsLibrary()
    if reset_all or macro_clustering_max_diameter:
        parms.resetMacroMaxDiameter()
    if reset_all or macro_clustering_size:
        parms.resetMacroClusteringSize()
    if reset_all or num_static_layers:
        parms.resetNumStaticLayers()
    if reset_all or root_buf:
        cts.resetRootBuffer()
    if reset_all or sink_buffer_max_cap_derate:
        parms.resetSinkBufferMaxCapDerate()
    if reset_all or sink_clustering_levels:
        parms.resetSinkClusteringLevels()
    if reset_all or sink_clustering_max_diameter:
        parms.resetMaxDiameter()
    if reset_all or sink_clustering_size:
        parms.resetSinkClusteringSize()
    if reset_all or skip_nets:
        parms.resetSkipNets()
    if reset_all or tree_buf:
        parms.resetTreeBuffer()
    if reset_all or wire_unit:
        parms.resetWireSegmentUnit()


def clock_tree_synthesis(
    design,
    *,
    wire_unit=None,
    buf_list=None,
    root_buf=None,
    clk_nets=None,
    tree_buf=None,
    distance_between_buffers=None,
    branching_point_buffers_distance=None,
    clustering_exponent=None,
    clustering_unbalance_ratio=None,
    sink_clustering_size=None,
    sink_clustering_max_diameter=None,
    sink_clustering_enable=False,
    sink_clustering_levels=None,
    num_static_layers=None,
    sink_clustering_buffer=None,
    apply_ndr=None,
    repair_clock_nets=False,
):
    """Run TritonCTS using direct Python/C++ APIs."""
    cts = design.getTritonCts()
    parms = cts.getParms()

    parms.setSinkClustering(sink_clustering_enable)
    parms.setRepairClockNets(bool(repair_clock_nets))
    if _is_positive_int(sink_clustering_size, "sink_clustering_size", utl.CTS, 605):
        parms.setSinkClusteringSize(sink_clustering_size)
    if _is_positive_float(
        sink_clustering_max_diameter, "sink_clustering_max_diameter", utl.CTS, 606
    ):
        parms.setMaxDiameter(sink_clustering_max_diameter)
    if _is_positive_int(sink_clustering_levels, "sink_clustering_levels", utl.CTS, 605):
        parms.setSinkClusteringLevels(sink_clustering_levels)
    if _is_positive_int(num_static_layers, "num_static_layers", utl.CTS, 605):
        parms.setNumStaticLayers(num_static_layers)
    if _is_positive_float(distance_between_buffers, "distance_between_buffers", utl.CTS, 606):
        parms.setSimpleSegmentsEnabled(True)
        parms.setBufferDistance(design.micronToDBU(distance_between_buffers))
    if _is_positive_float(
        branching_point_buffers_distance,
        "branching_point_buffers_distance",
        utl.CTS,
        606,
    ):
        parms.setVertexBuffersEnabled(True)
        parms.setVertexBufferDistance(design.micronToDBU(branching_point_buffers_distance))
    if _is_positive_int(clustering_exponent, "clustering_exponent", utl.CTS, 605):
        parms.setClusteringPower(clustering_exponent)
    if _is_positive_float(
        clustering_unbalance_ratio, "clustering_unbalance_ratio", utl.CTS, 606
    ):
        parms.setClusteringCapacity(clustering_unbalance_ratio)
    if _is_positive_int(wire_unit, "wire_unit", utl.CTS, 605):
        parms.setWireSegmentUnit(wire_unit)

    cts.setBufferList(buf_list or "")
    if clk_nets is not None and cts.setClockNets(clk_nets) != 0:
        utl.error(utl.CTS, 602, "Error when finding clk_nets in DB.")
    if tree_buf is not None:
        parms.setTreeBuffer(tree_buf)
    cts.setRootBuffer(root_buf or "")
    cts.setSinkBuffer(sink_clustering_buffer or "")
    if apply_ndr is not None:
        parms.setApplyNDR(apply_ndr)

    _require_block(design, utl.CTS, 604)
    cts.runTritonCts()


def report_cts(design, out_file=None):
    """Report CTS metrics using direct Python/C++ APIs."""
    cts = design.getTritonCts()
    if out_file is not None:
        cts.getParms().setMetricsFile(out_file)
    cts.reportCtsMetrics()


def set_pin_length(design, *, hor_length=None, ver_length=None):
    """Set IO pin horizontal/vertical lengths."""
    params = design.getIOPlacer().getParameters()
    if hor_length is not None:
        params.setHorizontalLength(design.micronToDBU(float(hor_length)))
    if ver_length is not None:
        params.setVerticalLength(design.micronToDBU(float(ver_length)))


def set_pin_length_extension(design, *, hor_extension=None, ver_extension=None):
    """Set IO pin horizontal/vertical length extensions."""
    params = design.getIOPlacer().getParameters()
    if hor_extension is not None:
        params.setHorizontalLengthExtend(design.micronToDBU(float(hor_extension)))
    if ver_extension is not None:
        params.setVerticalLengthExtend(design.micronToDBU(float(ver_extension)))


def set_pin_thick_multiplier(design, *, hor_multiplier=None, ver_multiplier=None):
    """Set IO pin horizontal/vertical thickness multipliers."""
    params = design.getIOPlacer().getParameters()
    if hor_multiplier is not None:
        params.setHorizontalThicknessMultiplier(float(hor_multiplier))
    if ver_multiplier is not None:
        params.setVerticalThicknessMultiplier(float(ver_multiplier))


def set_simulated_annealing(
    design,
    *,
    temperature=0.0,
    max_iterations=0,
    perturb_per_iter=0,
    alpha=0.0,
):
    """Set IO placer simulated-annealing parameters."""
    if temperature is not None and temperature < 0:
        utl.error(utl.PPL, 109, "temperature must be non-negative.")
    if max_iterations is not None and max_iterations < 0:
        utl.error(utl.PPL, 110, "max_iterations must be non-negative.")
    if perturb_per_iter is not None and perturb_per_iter < 0:
        utl.error(utl.PPL, 111, "perturb_per_iter must be non-negative.")
    if alpha is not None and alpha < 0:
        utl.error(utl.PPL, 112, "alpha must be non-negative.")
    design.getIOPlacer().setAnnealingConfig(
        float(temperature or 0.0),
        int(max_iterations or 0),
        int(perturb_per_iter or 0),
        float(alpha or 0.0),
    )


def simulated_annealing_debug(
    design,
    *,
    iters_between_paintings=None,
    no_pause_mode=False,
):
    """Enable IO placer simulated-annealing debug controls."""
    if iters_between_paintings is None:
        utl.error(
            utl.PPL,
            108,
            "The iters_between_paintings argument is required when using debug.",
        )
    if iters_between_paintings <= 0:
        utl.error(utl.PPL, 113, "iters_between_paintings must be positive.")
    io_placer = design.getIOPlacer()
    io_placer.setAnnealingDebugOn()
    io_placer.setAnnealingDebugNoPauseMode(bool(no_pause_mode))
    io_placer.setAnnealingDebugPaintInterval(int(iters_between_paintings))


def place_pins(
    design,
    *,
    hor_layers=None,
    ver_layers=None,
    corner_avoidance=None,
    min_distance=None,
    min_distance_in_tracks=False,
    exclude=None,
    group_pins=None,
    write_pin_placement_file=None,
    placed_status=False,
):
    """Place IO pins using direct Python/C++ APIs."""
    tech = design.getTech().getDB().getTech()
    if tech is None:
        utl.error(utl.PPL, 331, "No technology found.")

    block = design.getBlock()
    if block is None:
        utl.error(utl.PPL, 332, "No block found.")

    blockages = []
    for inst in block.getInsts():
        if inst.isBlock():
            if not inst.isPlaced():
                utl.warn(utl.PPL, 315, f"Macro {inst.getName()} is not placed.")
            else:
                blockages.append(inst)
    utl.report(f"Found {len(blockages)} macro blocks.")

    if hor_layers is None:
        utl.error(utl.PPL, 317, "hor_layers is required.")
    if ver_layers is None:
        utl.error(utl.PPL, 318, "ver_layers is required.")

    io_placer = design.getIOPlacer()
    params = io_placer.getParameters()

    if corner_avoidance is not None:
        params.setCornerAvoidance(design.micronToDBU(corner_avoidance))

    min_dist = 2
    if min_distance is not None:
        min_dist = min_distance
        if min_distance_in_tracks:
            params.setMinDistance(min_dist)
        else:
            params.setMinDistance(design.micronToDBU(min_dist))
    else:
        utl.report(f"Using {min_dist} tracks default min distance between IO pins.")
        params.setMinDistance(0)
    params.setMinDistanceInTracks(min_distance_in_tracks)

    bterms_count = len(block.getBTerms())
    if bterms_count == 0:
        utl.error(utl.PPL, 319, "Design without pins.")

    num_tracks_y = 0
    for layer_name in hor_layers.split():
        layer = _parse_ppl_layer_name(design, layer_name)
        if not _db_layer_has_hor_tracks(design, layer):
            utl.error(
                utl.PPL,
                321,
                f"Horizontal routing tracks not found for layer {layer_name}.",
            )
        if layer.getDirection() != "HORIZONTAL":
            utl.error(
                utl.PPL,
                345,
                f"Layer {layer_name} preferred direction is not horizontal.",
            )
        num_tracks_y += len(block.findTrackGrid(layer).getGridY())
        io_placer.addHorLayer(layer)

    num_tracks_x = 0
    for layer_name in ver_layers.split():
        layer = _parse_ppl_layer_name(design, layer_name)
        if not _db_layer_has_ver_tracks(design, layer):
            utl.error(
                utl.PPL,
                323,
                f"Vertical routing tracks not found for layer {layer_name}.",
            )
        if layer.getDirection() != "VERTICAL":
            utl.error(
                utl.PPL,
                346,
                f"Layer {layer_name} preferred direction is not vertical.",
            )
        num_tracks_x += len(block.findTrackGrid(layer).getGridX())
        io_placer.addVerLayer(layer)

    num_slots = (2 * num_tracks_x + 2 * num_tracks_y) / min_dist
    if bterms_count > num_slots:
        utl.error(
            utl.PPL,
            324,
            f"Number of pins {bterms_count} exceeds max possible {num_slots}.",
        )

    if exclude is not None:
        for region in _as_list(exclude):
            edge_name, interval = region.split(":")
            if edge_name not in ["top", "bottom", "left", "right"]:
                utl.error(
                    utl.PPL,
                    326,
                    f"exclude: invalid syntax in {region}. Use (top|bottom|left|right):interval.",
                )
            begin, end = _parse_edge_interval(design, edge_name, interval)
            io_placer.excludeInterval(_parse_ppl_edge(design, edge_name), begin, end)

    if group_pins is not None:
        for group in _as_list(group_pins):
            pin_list = []
            for pin_name in group.split():
                bterm = block.findBTerm(pin_name)
                if bterm is not None:
                    pin_list.append(bterm)
                else:
                    utl.warn(utl.PPL, 343, f"Pin {pin_name} not found in group.")
            block.addBTermGroup(pin_list, False)

    io_placer.runHungarianMatching()
    if write_pin_placement_file is not None:
        io_placer.writePinPlacement(write_pin_placement_file, placed_status)


def write_pin_placement(design, file_name, *, placed_status=False):
    """Write IO pin placement using direct Python/C++ APIs."""
    design.getIOPlacer().writePinPlacement(file_name, placed_status)


def place_pin(
    design,
    *,
    pin_name=None,
    layer=None,
    location=None,
    pin_size=None,
    force_to_die_boundary=False,
    placed_status=False,
):
    """Place one IO pin using direct Python/C++ APIs."""
    if location is None or len(location) != 2:
        utl.error(utl.PPL, 360, "location must contain x and y.")
    if pin_size is None or len(pin_size) != 2:
        utl.error(utl.PPL, 361, "pin_size must contain width and height.")
    pins = _parse_pin_names(design, pin_name)
    if len(pins) == 0:
        utl.error(utl.PPL, 362, f"No pin matching {pin_name}.")
    design.getIOPlacer().placePin(
        pins[0],
        _parse_ppl_layer_name(design, layer),
        design.micronToDBU(location[0]),
        design.micronToDBU(location[1]),
        design.micronToDBU(pin_size[0]),
        design.micronToDBU(pin_size[1]),
        force_to_die_boundary,
        placed_status,
    )


def clear_io_pin_constraints(design):
    """Clear IO pin constraints using direct Python/C++ APIs."""
    design.getIOPlacer().clearConstraints()


def exclude_io_pin_region(design, *, regions=None, region=None):
    """Block one or more die-edge regions from IO pin placement."""
    block = design.getBlock()
    if block is None:
        utl.error(utl.ODB, 12, "No block found.")
    region_values = []
    if regions is not None:
        region_values.extend(_split_values(regions))
    if region is not None:
        region_values.extend(_split_values(region))
    if not region_values:
        utl.error(utl.ODB, 12, "The -region keyword is required for exclude_io_pin_region command.")

    for value in region_values:
        if ":" not in value:
            utl.error(
                utl.ODB,
                28,
                f"-exclude: invalid syntax in {value}. Use (top|bottom|left|right):interval.",
            )
        edge, interval = value.split(":", 1)
        if edge not in ["top", "bottom", "left", "right"]:
            utl.error(
                utl.ODB,
                28,
                f"-exclude: invalid syntax in {value}. Use (top|bottom|left|right):interval.",
            )
        begin, end = _parse_edge_interval(design, edge, interval)
        excluded_region = block.findConstraintRegion(edge, begin, end)
        block.addBlockedRegionForPins(excluded_region)


def set_io_pin_constraint(
    design,
    *,
    direction=None,
    pin_names=None,
    region=None,
    group=False,
    order=False,
):
    """Set IO pin constraints using direct Python/C++ APIs."""
    block = design.getBlock()
    if block is None:
        utl.error(utl.PPL, 332, "No block found.")
    if region is None:
        region = ""

    edge = None
    interval = None
    if ":" in region:
        edge, interval = region.split(":", 1)

    if edge in ["top", "bottom", "left", "right"]:
        begin, end = _parse_edge_interval(design, edge, interval)
        if direction is not None and pin_names is not None:
            utl.error(utl.PPL, 316, "Both direction and pin_names constraints not allowed.")
        constraint_region = block.findConstraintRegion(edge, begin, end)
        if direction is not None:
            block.addBTermConstraintByDirection(direction, constraint_region)
        if pin_names is not None:
            block.addBTermsToConstraint(_parse_pin_names(design, pin_names), constraint_region)
    elif bool(re.fullmatch("(up):(.*)", region)):
        rect = _top_layer_constraint_rect(design, region)
        if pin_names is not None:
            block.addBTermsToConstraint(_parse_pin_names(design, pin_names), rect)
    elif group and pin_names is not None:
        pin_list = []
        for pin_name in pin_names.split():
            bterm = block.findBTerm(pin_name)
            if bterm is not None:
                pin_list.append(bterm)
            else:
                utl.warn(utl.PPL, 500, f"Group pin {pin_name} not found in the design.")
        block.addBTermGroup(pin_list, order)
    else:
        utl.warn(utl.PPL, 373, f"Constraint with region {region} has an invalid edge.")


def define_pin_shape_pattern(
    design,
    *,
    layer_name=None,
    x_step=None,
    y_step=None,
    region=None,
    size=None,
    pin_keepout=None,
):
    """Define a top-layer IO pin shape pattern."""
    if layer_name is None:
        utl.error(utl.PPL, 353, "layer_name is required.")
    if x_step is None or y_step is None:
        utl.error(utl.PPL, 354, "x_step and y_step are required.")
    if region is None:
        utl.error(utl.PPL, 355, "region is required.")
    if size is None:
        utl.error(utl.PPL, 357, "size is required.")
    if len(size) != 2:
        utl.error(utl.PPL, 356, f"size should be list of 2 values. It is {size}.")

    layer = _parse_ppl_layer_name(design, layer_name)
    x_step = design.micronToDBU(x_step)
    y_step = design.micronToDBU(y_step)
    rect = _parse_ppl_rect(design, region)
    width = design.micronToDBU(size[0])
    height = design.micronToDBU(size[1])
    if _is_positive_float(pin_keepout, "pin_keepout", utl.PPL, 378):
        keepout = design.micronToDBU(pin_keepout)
    else:
        keepout = layer.getSpacing(max(width, height))
    _odb_module().set_bterm_top_layer_grid(
        design.getBlock(), layer, x_step, y_step, rect, width, height, keepout
    )


def global_placement(
    design,
    *,
    skip_initial_place=False,
    force_center_initial_place=False,
    skip_nesterov_place=False,
    timing_driven=False,
    routability_driven=False,
    incremental=False,
    skip_io=False,
    bin_grid_count=None,
    density=None,
    init_density_penalty=None,
    init_wirelength_coef=None,
    min_phi_coef=None,
    max_phi_coef=None,
    reference_hpwl=None,
    overflow=None,
    initial_place_max_iter=None,
    initial_place_max_fanout=None,
    routability_use_grt=False,
    routability_target_rc_metric=None,
    routability_check_overflow=None,
    routability_snapshot_overflow=None,
    routability_max_density=None,
    routability_inflation_ratio_coef=None,
    routability_max_inflation_ratio=None,
    routability_rc_coefficients=None,
    keep_resize_below_overflow=None,
    timing_driven_net_reweight_overflow=None,
    timing_driven_net_weight_max=None,
    pad_left=None,
    pad_right=None,
    disable_revert_if_diverge=False,
    disable_pin_density_adjust=False,
    enable_routing_congestion=False,
):
    """Run global placement using direct Python/C++ APIs."""
    gpl = _gpl_module()
    options = gpl.PlaceOptions()
    options.forceCenterInitialPlace = force_center_initial_place
    options.timingDrivenMode = timing_driven
    options.routabilityDrivenMode = routability_driven
    options.routabilityUseRudy = not routability_use_grt
    options.disableRevertIfDiverge = disable_revert_if_diverge
    options.disablePinDensityAdjust = disable_pin_density_adjust
    options.enable_routing_congestion = enable_routing_congestion
    if skip_initial_place:
        options.initialPlaceMaxIter = 0
    if skip_io:
        if hasattr(options, "skipIo"):
            options.skipIo()
        else:
            options.skipIoMode = True

    if bin_grid_count is not None:
        options.binGridCntX = int(bin_grid_count)
        options.binGridCntY = int(bin_grid_count)
    if density is not None:
        if density == "uniform":
            options.uniformTargetDensityMode = True
        else:
            options.density = float(density)
    _set_option(options, "initDensityPenaltyFactor", init_density_penalty)
    _set_option(options, "initWireLengthCoef", init_wirelength_coef)
    _set_option(options, "minPhiCoef", min_phi_coef)
    _set_option(options, "maxPhiCoef", max_phi_coef)
    _set_option(options, "referenceHpwl", reference_hpwl)
    _set_option(options, "overflow", overflow)
    _set_option(options, "initialPlaceMaxIter", initial_place_max_iter)
    _set_option(options, "initialPlaceMaxFanout", initial_place_max_fanout)
    _set_option(options, "routabilityTargetRcMetric", routability_target_rc_metric)
    _set_option(options, "routabilityCheckOverflow", routability_check_overflow)
    _set_option(options, "routabilitySnapshotOverflow", routability_snapshot_overflow)
    _set_option(options, "routabilityMaxDensity", routability_max_density)
    _set_option(options, "routabilityInflationRatioCoef", routability_inflation_ratio_coef)
    _set_option(options, "routabilityMaxInflationRatio", routability_max_inflation_ratio)
    _set_option(options, "keepResizeBelowOverflow", keep_resize_below_overflow)
    _set_option(options, "timingNetWeightMax", timing_driven_net_weight_max)
    _set_option(options, "padLeft", pad_left)
    _set_option(options, "padRight", pad_right)
    if routability_rc_coefficients is not None:
        routability_rc_coefficients = _split_values(routability_rc_coefficients)
        if len(routability_rc_coefficients) != 4:
            utl.error(utl.GPL, 112, "routability_rc_coefficients requires four values.")
        (
            options.routabilityRcK1,
            options.routabilityRcK2,
            options.routabilityRcK3,
            options.routabilityRcK4,
        ) = [float(value) for value in routability_rc_coefficients]
    if timing_driven_net_reweight_overflow is not None:
        timing_driven_net_reweight_overflow = _split_values(
            timing_driven_net_reweight_overflow
        )
        options.timingNetWeightOverflows = [
            int(value) for value in timing_driven_net_reweight_overflow
        ]

    replace = design.getReplace()
    threads = _thread_count()
    if incremental:
        replace.doIncrementalPlace(threads, options)
    else:
        replace.doInitialPlace(threads, options)
        if not skip_nesterov_place:
            replace.doNesterovPlace(threads, options)
    replace.reset()


def get_global_placement_uniform_density(design, *, pad_left=None, pad_right=None):
    """Return GPL's uniform placement density lower bound."""
    gpl = _gpl_module()
    options = gpl.PlaceOptions()
    _set_option(options, "padLeft", pad_left)
    _set_option(options, "padRight", pad_right)
    replace = design.getReplace()
    try:
        return float(replace.getUniformTargetDensity(options, _thread_count()))
    finally:
        replace.reset()


def global_placement_debug(
    design,
    *,
    pause=10,
    update=10,
    inst="",
    start_iter=0,
    start_rudy=0,
    rudy_stride=1,
    images_path="",
    draw_bins=False,
    initial=False,
    generate_images=False,
):
    """Configure global-placement debug settings using direct GPL APIs."""
    _require_block(design, utl.GPL, 117)
    _is_positive_int(pause, "pause", utl.GPL, 117)
    _is_positive_int(update, "update", utl.GPL, 117)
    if start_iter != 0:
        _is_positive_int(start_iter, "start_iter", utl.GPL, 117)
    if start_rudy != 0:
        _is_positive_int(start_rudy, "start_rudy", utl.GPL, 117)
    _is_positive_int(rudy_stride, "rudy_stride", utl.GPL, 117)
    if inst:
        _find_inst(design, inst, utl.GPL, 95)
    _gpl_module().set_debug_py(
        int(pause),
        int(update),
        bool(draw_bins),
        bool(initial),
        inst or "",
        int(start_iter),
        int(start_rudy),
        int(rudy_stride),
        bool(generate_images),
        images_path or "",
    )


def placement_cluster(design, instances):
    """Create a global-placement cluster using direct GPL APIs."""
    _require_block(design, utl.GPL, 117)
    patterns = _split_values(instances)
    if not patterns:
        utl.error(utl.GPL, 94, "placement_cluster requires a list of instances.")

    inst_names = []
    for pattern in patterns:
        matches = get_cells(design, pattern)
        if not matches:
            utl.error(
                utl.GPL,
                95,
                f"Instances {{{pattern}}} for placement_cluster command were not found.",
            )
        inst_names.extend(matches)

    created = _gpl_module().placement_cluster_names_py(inst_names)
    utl.info(utl.GPL, 96, f"Created placement cluster of {created} instances.")


def cluster_flops(
    design,
    *,
    tray_weight=32.0,
    timing_weight=0.1,
    max_split_size=500,
    num_paths=0,
):
    """Cluster flops for MBFF using direct Python/C++ APIs."""
    _require_block(design, utl.GPL, 113)
    design.getReplace().runMBFF(
        max_split_size, tray_weight, timing_weight, _thread_count(), num_paths
    )


def density_fill(design, *, rules=None, area=None):
    """Run density fill using direct Python/C++ APIs."""
    if not rules:
        utl.error(utl.FIN, 7, "The rules argument must be specified.")
    _require_block(design, utl.FIN, 8)
    if area is None:
        fill_area = design.getBlock().getCoreArea()
    else:
        fill_area = _parse_ifp_rect(design, area, "area")
    design.getFinale().densityFill(rules, fill_area)


def balance_row_usage(design):
    """Balance row utilization using direct Python/C++ APIs."""
    design.getResizer().balanceRowUsage()


def example_instance(design, *, name="example"):
    """Run the example tool instance command using direct Python/C++ APIs."""
    design.getExample().makeInstance(name)


def triton_part_hypergraph(
    design,
    *,
    hypergraph_file=None,
    num_parts=2,
    balance_constraint=1.0,
    base_balance=None,
    scale_factor=None,
    seed=0,
    vertex_dimension=1,
    hyperedge_dimension=1,
    placement_dimension=0,
    fixed_file="",
    community_file="",
    group_file="",
    placement_file="",
    e_wt_factors=None,
    v_wt_factors=None,
    placement_wt_factors=None,
    thr_coarsen_hyperedge_size_skip=200,
    thr_coarsen_vertices=10,
    thr_coarsen_hyperedges=50,
    coarsening_ratio=1.6,
    max_coarsen_iters=30,
    adj_diff_ratio=0.0001,
    min_num_vertices_each_part=4,
    num_initial_solutions=50,
    num_best_initial_solutions=10,
    refiner_iters=10,
    max_moves=60,
    early_stop_ratio=0.5,
    total_corking_passes=25,
    v_cycle_flag=True,
    max_num_vcycle=1,
    num_coarsen_solutions=3,
    num_vertices_threshold_ilp=50,
    global_net_threshold=1000,
):
    """Partition an explicit hypergraph using direct PartitionMgr APIs."""
    if not hypergraph_file:
        utl.error(utl.PAR, 924, "Missing mandatory argument -hypergraph_file.")
    _par_module().triton_part_hypergraph_py(
        int(num_parts),
        float(balance_constraint),
        _par_float_list(base_balance, [1.0]),
        _par_float_list(scale_factor, [1.0]),
        int(seed),
        int(vertex_dimension),
        int(hyperedge_dimension),
        int(placement_dimension),
        str(hypergraph_file),
        fixed_file or "",
        community_file or "",
        group_file or "",
        placement_file or "",
        _par_float_list(e_wt_factors, [1.0]),
        _par_float_list(v_wt_factors, [1.0]),
        _par_float_list(placement_wt_factors, [1.0]),
        int(thr_coarsen_hyperedge_size_skip),
        int(thr_coarsen_vertices),
        int(thr_coarsen_hyperedges),
        float(coarsening_ratio),
        int(max_coarsen_iters),
        float(adj_diff_ratio),
        int(min_num_vertices_each_part),
        int(num_initial_solutions),
        int(num_best_initial_solutions),
        int(refiner_iters),
        int(max_moves),
        float(early_stop_ratio),
        int(total_corking_passes),
        _par_bool(v_cycle_flag),
        int(max_num_vcycle),
        int(num_coarsen_solutions),
        int(num_vertices_threshold_ilp),
        int(global_net_threshold),
    )


def evaluate_hypergraph_solution(
    design,
    *,
    hypergraph_file=None,
    solution_file=None,
    num_parts=2,
    balance_constraint=1.0,
    base_balance=None,
    scale_factor=None,
    vertex_dimension=1,
    hyperedge_dimension=1,
    fixed_file="",
    group_file="",
    e_wt_factors=None,
    v_wt_factors=None,
):
    """Evaluate a hypergraph partition solution using direct PartitionMgr APIs."""
    if not hypergraph_file:
        utl.error(utl.PAR, 925, "Missing mandatory argument -hypergraph_file.")
    if not solution_file:
        utl.error(utl.PAR, 926, "Missing mandatory argument -solution_file.")
    _par_module().evaluate_hypergraph_solution_py(
        int(num_parts),
        float(balance_constraint),
        _par_float_list(base_balance, [1.0]),
        _par_float_list(scale_factor, [1.0]),
        int(vertex_dimension),
        int(hyperedge_dimension),
        str(hypergraph_file),
        fixed_file or "",
        group_file or "",
        str(solution_file),
        _par_float_list(e_wt_factors, [1.0]),
        _par_float_list(v_wt_factors, [1.0]),
    )


def triton_part_design(
    design,
    *,
    num_parts=2,
    balance_constraint=1.0,
    base_balance=None,
    scale_factor=None,
    seed=1,
    timing_aware_flag=True,
    top_n=1000,
    placement_flag=False,
    fence_flag=False,
    fence_lx=0.0,
    fence_ly=0.0,
    fence_ux=0.0,
    fence_uy=0.0,
    fixed_file="",
    community_file="",
    group_file="",
    solution_file="",
    net_timing_factor=1.0,
    path_timing_factor=1.0,
    path_snaking_factor=1.0,
    timing_exp_factor=1.0,
    extra_delay=1e-9,
    guardband_flag=False,
    e_wt_factors=None,
    v_wt_factors=None,
    placement_wt_factors=None,
    thr_coarsen_hyperedge_size_skip=1000,
    thr_coarsen_vertices=10,
    thr_coarsen_hyperedges=50,
    coarsening_ratio=1.5,
    max_coarsen_iters=30,
    adj_diff_ratio=0.0001,
    min_num_vertices_each_part=4,
    num_initial_solutions=100,
    num_best_initial_solutions=10,
    refiner_iters=10,
    max_moves=100,
    early_stop_ratio=0.5,
    total_corking_passes=25,
    v_cycle_flag=True,
    max_num_vcycle=1,
    num_coarsen_solutions=4,
    num_vertices_threshold_ilp=50,
    global_net_threshold=1000,
):
    """Partition the loaded design using direct PartitionMgr APIs."""
    _require_block(design, utl.PAR, 103)
    _par_module().triton_part_design_py(
        int(num_parts),
        float(balance_constraint),
        _par_float_list(base_balance, [1.0]),
        _par_float_list(scale_factor, [1.0]),
        int(seed),
        _par_bool(timing_aware_flag),
        int(top_n),
        _par_bool(placement_flag),
        _par_bool(fence_flag),
        float(fence_lx),
        float(fence_ly),
        float(fence_ux),
        float(fence_uy),
        fixed_file or "",
        community_file or "",
        group_file or "",
        solution_file or "",
        float(net_timing_factor),
        float(path_timing_factor),
        float(path_snaking_factor),
        float(timing_exp_factor),
        float(extra_delay),
        _par_bool(guardband_flag),
        _par_float_list(e_wt_factors, [1.0]),
        _par_float_list(v_wt_factors, [1.0]),
        _par_float_list(placement_wt_factors, []),
        int(thr_coarsen_hyperedge_size_skip),
        int(thr_coarsen_vertices),
        int(thr_coarsen_hyperedges),
        float(coarsening_ratio),
        int(max_coarsen_iters),
        float(adj_diff_ratio),
        int(min_num_vertices_each_part),
        int(num_initial_solutions),
        int(num_best_initial_solutions),
        int(refiner_iters),
        int(max_moves),
        float(early_stop_ratio),
        int(total_corking_passes),
        _par_bool(v_cycle_flag),
        int(max_num_vcycle),
        int(num_coarsen_solutions),
        int(num_vertices_threshold_ilp),
        int(global_net_threshold),
    )


def evaluate_part_design_solution(
    design,
    *,
    num_parts=2,
    balance_constraint=1.0,
    base_balance=None,
    scale_factor=None,
    timing_aware_flag=True,
    top_n=1000,
    fence_flag=False,
    fence_lx=0.0,
    fence_ly=0.0,
    fence_ux=0.0,
    fence_uy=0.0,
    fixed_file="",
    community_file="",
    group_file="",
    hypergraph_file="",
    hypergraph_int_weight_file="",
    solution_file="",
    net_timing_factor=1.0,
    path_timing_factor=1.0,
    path_snaking_factor=1.0,
    timing_exp_factor=1.0,
    extra_delay=1e-9,
    guardband_flag=False,
    e_wt_factors=None,
    v_wt_factors=None,
):
    """Evaluate a design partition solution using direct PartitionMgr APIs."""
    _require_block(design, utl.PAR, 104)
    _par_module().evaluate_part_design_solution_py(
        int(num_parts),
        float(balance_constraint),
        _par_float_list(base_balance, [1.0]),
        _par_float_list(scale_factor, [1.0]),
        _par_bool(timing_aware_flag),
        int(top_n),
        _par_bool(fence_flag),
        float(fence_lx),
        float(fence_ly),
        float(fence_ux),
        float(fence_uy),
        fixed_file or "",
        community_file or "",
        group_file or "",
        hypergraph_file or "",
        hypergraph_int_weight_file or "",
        solution_file or "",
        float(net_timing_factor),
        float(path_timing_factor),
        float(path_snaking_factor),
        float(timing_exp_factor),
        float(extra_delay),
        _par_bool(guardband_flag),
        _par_float_list(e_wt_factors, [1.0]),
        _par_float_list(v_wt_factors, [1.0]),
    )


def write_partition_verilog(
    design,
    file,
    *,
    port_prefix="partition_",
    module_suffix="_partition",
    partitioning_id=None,
):
    """Write partitioned Verilog using direct PartitionMgr APIs."""
    _par_module().write_partition_verilog_py(
        port_prefix or "partition_", module_suffix or "_partition", str(file)
    )


def read_partitioning(design, *, read_file=None, instance_map_file=""):
    """Read a partitioning file using direct PartitionMgr APIs."""
    if not read_file:
        utl.error(utl.PAR, 51, "Missing mandatory argument -read_file")
    _par_module().read_partitioning_py(str(read_file), str(instance_map_file or ""))


def write_artnet_spec(design, *, out_file="ArtNet.spec"):
    """Write ArtNet spec using direct PartitionMgr APIs."""
    _par_module().write_artnet_spec_py(str(out_file or "ArtNet.spec"))


def initialize_floorplan(
    design,
    *,
    utilization=None,
    aspect_ratio=1.0,
    core_space=None,
    die_area=None,
    core_area=None,
    additional_sites=None,
    site=None,
    row_parity="NONE",
    flip_sites=None,
    gap=None,
):
    """Initialize the floorplan and rows using direct Python/C++ APIs."""
    if utilization is not None and core_area is not None:
        utl.error(utl.IFP, 20, "core_area cannot be used with utilization.")
    if die_area is not None and core_space is not None:
        utl.error(utl.IFP, 24, "core_space cannot be used with die_area.")

    floorplan = design.getFloorplan()
    sites = _parse_ifp_sites(design, site, additional_sites, flip_sites)
    row_parity = _parse_row_parity(row_parity)
    gap = _parse_ifp_gap(design, gap)

    is_polygon_mode = (
        die_area is not None
        and len(_split_values(die_area)) > 4
        or core_area is not None
        and len(_split_values(core_area)) > 4
    )

    if is_polygon_mode:
        if die_area is None:
            utl.error(utl.IFP, 75, "no die_area specified for polygon floorplan.")
        if core_area is None:
            utl.error(utl.IFP, 85, "no core_area specified for polygonal floorplan.")
        floorplan.makePolygonDie(_parse_ifp_polygon(design, die_area, "die_area"))
        floorplan.makePolygonRows(
            _parse_ifp_polygon(design, core_area, "core_area"),
            sites["site"],
            sites["additional"],
            row_parity,
            sites["flipped"],
            gap,
        )
        return

    if utilization is not None:
        if die_area is not None:
            utl.error(utl.IFP, 14, "die_area cannot be used with utilization.")
        if core_space is None:
            utl.error(utl.IFP, 34, "no core_space specified.")
        core_space = _parse_core_space(design, core_space)
        floorplan.initFloorplan(
            float(utilization),
            float(aspect_ratio),
            core_space[0],
            core_space[1],
            core_space[2],
            core_space[3],
            sites["site"],
            sites["additional"],
            row_parity,
            sites["flipped"],
            gap,
        )
        return

    if die_area is None:
        utl.error(utl.IFP, 19, "no utilization or die_area specified.")
    if core_area is None:
        utl.error(utl.IFP, 62, "no core_area or core_space specified.")
    if aspect_ratio is not None and aspect_ratio != 1.0:
        utl.error(utl.IFP, 33, "aspect_ratio cannot be used with die_area.")

    floorplan.initFloorplan(
        _parse_ifp_rect(design, die_area, "die_area"),
        _parse_ifp_rect(design, core_area, "core_area"),
        sites["site"],
        sites["additional"],
        row_parity,
        sites["flipped"],
        gap,
    )


def make_rows(
    design,
    *,
    core_space=None,
    core_area=None,
    additional_sites=None,
    site=None,
    row_parity="NONE",
    flip_sites=None,
    gap=None,
):
    """Create placement rows using direct floorplan APIs."""
    if core_area is not None and core_space is not None:
        utl.error(utl.IFP, 60, "core_space cannot be used with core_area.")
    sites = _parse_ifp_sites(design, site, additional_sites, flip_sites)
    row_parity = _parse_row_parity(row_parity)
    gap = _parse_ifp_gap(design, gap)
    floorplan = design.getFloorplan()
    if core_area is not None:
        floorplan.makeRows(
            _parse_ifp_rect(design, core_area, "core_area"),
            sites["site"],
            sites["additional"],
            row_parity,
            sites["flipped"],
            gap,
        )
        return
    if core_space is not None:
        core_space = _parse_core_space(design, core_space)
        floorplan.makeRowsWithSpacing(
            core_space[0],
            core_space[1],
            core_space[2],
            core_space[3],
            sites["site"],
            sites["additional"],
            row_parity,
            sites["flipped"],
            gap,
        )
        return
    utl.error(utl.IFP, 62, "no core_area or core_space specified.")


def insert_tiecells(design, tie_pin, *, prefix="TIEOFF_"):
    """Insert tie cells for a master pin using direct floorplan APIs."""
    tie_cell, sep, port = tie_pin.rpartition("/")
    if not sep or not tie_cell or not port:
        utl.error(utl.IFP, 32, f"Unable to find master pin: {tie_pin}")
    master = design.getTech().getDB().findMaster(tie_cell)
    if master is None:
        utl.error(utl.IFP, 31, f"Unable to find master: {tie_cell}")
    mterm = master.findMTerm(port)
    if mterm is None:
        utl.error(utl.IFP, 32, f"Unable to find master pin: {tie_pin}")
    design.getFloorplan().insertTiecells(mterm, prefix)


def make_tracks(
    design,
    layer=None,
    *,
    x_pitch=None,
    y_pitch=None,
    x_offset=None,
    y_offset=None,
):
    """Create routing tracks using direct Python/C++ APIs."""
    floorplan = design.getFloorplan()
    if layer is None:
        floorplan.makeTracks()
        return

    db_layer = _find_tech_layer(design, layer, utl.IFP, 10)
    if db_layer.getType() != "ROUTING":
        utl.error(utl.IFP, 25, f"layer {layer} is not a routing layer.")

    if x_pitch is None:
        x_pitch = db_layer.getPitchX()
    else:
        x_pitch = _microns_to_mfg_grid(design, x_pitch)
    if x_offset is None:
        x_offset = db_layer.getOffsetX()
    else:
        x_offset = _microns_to_mfg_grid(design, x_offset, allow_zero=True)
    if y_pitch is None:
        y_pitch = db_layer.getPitchY()
    else:
        y_pitch = _microns_to_mfg_grid(design, y_pitch)
    if y_offset is None:
        y_offset = db_layer.getOffsetY()
    else:
        y_offset = _microns_to_mfg_grid(design, y_offset, allow_zero=True)

    floorplan.makeTracks(db_layer, int(x_offset), int(x_pitch), int(y_offset), int(y_pitch))


def define_process_corner(design, *, ext_model_index=0, filename=""):
    """Define an RCX process corner using direct Python/C++ APIs."""
    design.getOpenRCX().define_process_corner(ext_model_index, filename)


def define_rcx_corners(design, *, corner_list=""):
    """Define RCX corners using direct Python/C++ APIs."""
    _openroad_symbol("define_rcx_corners_py")(corner_list)


def get_model_corners(design, *, ext_model_file=""):
    """Report RCX model corners using direct Python/C++ APIs."""
    _openroad_symbol("get_model_corners_py")(ext_model_file)


def extract_parasitics(
    design,
    *,
    ext_model_file=None,
    corner_cnt=1,
    corner=-1,
    max_res=50.0,
    coupling_threshold=0.1,
    debug_net_id="",
    lef_res=False,
    cc_model=10,
    context_depth=5,
    no_merge_via_res=False,
    lef_rc=False,
    skip_over_cell=False,
    version=1.0,
    dbg=0,
):
    """Extract parasitics using direct Python/C++ APIs."""
    rcx = _rcx_module()
    opts = rcx.ExtractOptions()
    opts.ext_model_file = ext_model_file
    opts.corner_cnt = corner_cnt
    opts.corner = corner
    opts.max_res = max_res
    opts.coupling_threshold = coupling_threshold
    opts.signal_table = 3
    opts.cc_model = cc_model
    opts.context_depth = context_depth
    opts.lef_res = lef_res
    opts.lef_rc = lef_rc
    opts.debug_net = debug_net_id
    opts.no_merge_via_res = no_merge_via_res
    opts.over_cell = not skip_over_cell
    if version >= 2.0:
        opts._v2 = True
    opts._version = version
    opts._dbg = dbg
    design.getOpenRCX().extract(opts)


def write_spef(design, *, filename="", nets="", net_id=0, coordinates=False):
    """Write SPEF using direct Python/C++ APIs."""
    rcx = _rcx_module()
    opts = rcx.SpefOptions()
    opts.file = filename
    opts.nets = nets
    opts.net_id = net_id
    opts.coordinates = coordinates
    if coordinates:
        opts.N = "Y"
    design.getOpenRCX().write_spef(opts)


def bench_verilog(design, *, filename=""):
    """Write an RCX bench Verilog file using direct Python/C++ APIs."""
    design.getOpenRCX().bench_verilog(filename)


def bench_read_spef(design, filename):
    """Read a SPEF file for RCX bench flows using direct Python/C++ APIs."""
    read_spef(design, filename=filename)


def bench_wires(
    design,
    *,
    met_cnt=1000,
    cnt=5,
    length=100,
    over=False,
    diag=False,
    all=False,
    db_only=False,
    under_met=-1,
    w_list="1",
    s_list="1 2 2.5 3 3.5 4 4.5 5 6 8 10 12",
    over_dist=100,
    under_dist=100,
    v1=False,
):
    """Generate RCX bench wires using direct Python/C++ APIs."""
    rcx = _rcx_module()
    opts = rcx.BenchWiresOptions()
    opts.w_list = w_list
    opts.s_list = s_list
    opts.Over = over
    opts.diag = diag
    opts.gen_def_patterns = all
    opts.cnt = cnt
    opts.len = length
    opts.under_met = under_met
    opts.met_cnt = met_cnt
    opts.db_only = db_only
    opts.over_dist = over_dist
    opts.under_dist = under_dist
    opts.v1 = v1
    design.getOpenRCX().bench_wires(opts)


def bench_wires_gen(
    design,
    *,
    width="1",
    spacing="1 2 2.5 3 3.5 4 4.5 5 6 8 10 12",
    couple_width="1",
    couple_spacing="1 2 2.5 3 3.5 4 4.5 5 6 8 10 12",
    over_width="1",
    over_spacing="1 2 2.5 3 3.5 4 4.5 5 6 8 10 12",
    under_width="1",
    under_spacing="1 2 2.5 3 3.5 4 4.5 5 6 8 10 12",
    over2_width="1",
    over2_spacing="1 2 2.5 3 3.5 4 4.5 5 6 8 10 12",
    under2_width="1",
    under2_spacing="1 2 2.5 3 3.5 4 4.5 5 6 8 10 12",
    dbg=0,
    wire_cnt=5,
    mlist="",
    length=100,
    offset_over="0",
    offset_under="0",
    under_dist=1000,
    over_dist=1000,
    over=False,
    under=False,
    over_under=False,
    met=-1,
):
    """Generate RCX solver bench wires using direct Python/C++ APIs."""
    _openroad_symbol("bench_wires_gen_py")(
        width,
        spacing,
        couple_width,
        couple_spacing,
        over_width,
        over_spacing,
        under_width,
        under_spacing,
        over2_width,
        over2_spacing,
        under2_width,
        under2_spacing,
        int(dbg),
        int(wire_cnt),
        mlist,
        int(length),
        offset_over,
        offset_under,
        int(under_dist),
        int(over_dist),
        bool(over),
        bool(under),
        bool(over_under),
        int(met),
    )


def adjust_rc(design, *, res_factor=1.0, cc_factor=1.0, gndc_factor=1.0):
    """Adjust RC factors using direct Python/C++ APIs."""
    design.getOpenRCX().adjust_rc(res_factor, cc_factor, gndc_factor)


def diff_spef(
    design,
    *,
    filename="",
    r_conn=False,
    r_res=False,
    r_cap=False,
    r_cc_cap=False,
    spef_corner=-1,
    ext_corner=-1,
):
    """Diff SPEF data using direct Python/C++ APIs."""
    rcx = _rcx_module()
    opts = rcx.DiffOptions()
    opts.file = filename
    opts.r_res = r_res
    opts.r_cap = r_cap
    opts.r_cc_cap = r_cc_cap
    opts.r_conn = r_conn
    opts.spef_corner = spef_corner
    opts.ext_corner = ext_corner
    design.getOpenRCX().diff_spef(opts)


def write_rules(design, *, filename="extRules", dir=".", name="TYP"):
    """Write RCX rules using direct Python/C++ APIs."""
    design.getOpenRCX().write_rules(name, os.path.join(dir, filename))


def read_spef(design, *, filename):
    """Read SPEF using direct Python/C++ APIs."""
    rcx = _rcx_module()
    opts = rcx.ReadSpefOpts()
    opts.file = filename
    design.getOpenRCX().read_spef(opts)


def read_sta_spef(
    design,
    *,
    filename,
    name="",
    corner="",
    path="",
    min=False,
    max=False,
    pin_cap_included=False,
    keep_capacitive_coupling=False,
    coupling_reduction_factor=1.0,
    reduce=False,
):
    """Read SPEF through OpenSTA parasitic annotation, not OpenRCX bench SPEF."""
    return bool(
        _openroad_symbol("read_sta_spef_py")(
            filename,
            name,
            corner,
            path,
            bool(min),
            bool(max),
            bool(pin_cap_included),
            bool(keep_capacitive_coupling),
            float(coupling_reduction_factor),
            bool(reduce),
        )
    )


def gen_rcx_model(
    design,
    *,
    spef_file_list="",
    corner_list="",
    out_file="rcx.model",
    comment="RCX Model File",
    version="2.0",
    pattern=0,
):
    """Generate an RCX model using direct Python/C++ APIs."""
    _openroad_symbol("gen_rcx_model_py")(
        spef_file_list, corner_list, out_file, comment, version, int(pattern)
    )


def write_rcx_model(design, *, filename="rcx.model"):
    """Write an RCX model using direct Python/C++ APIs."""
    _openroad_symbol("write_rcx_model_py")(filename)


def init_rcx_model(design, *, corner_names="", met_cnt=0):
    """Initialize an RCX model using direct Python/C++ APIs."""
    _openroad_symbol("init_rcx_model_py")(corner_names, int(met_cnt))


def read_rcx_tables(
    design,
    *,
    corner_name="",
    filename="",
    wire_index=0,
    over=False,
    under=False,
    over_under=False,
    diag=False,
):
    """Read RCX tables using direct Python/C++ APIs."""
    _openroad_symbol("read_rcx_tables_py")(
        corner_name,
        filename,
        int(wire_index),
        bool(over),
        bool(under),
        bool(over_under),
        bool(diag),
    )


def gen_solver_patterns(
    design,
    *,
    process_file="MINTYPMAX",
    process_name="",
    version=1,
    wire_cnt=5,
    length=100,
    w_list="1",
    s_list="1 2 2.5 3 3.5 4 4.5 5 6 8 10 12",
    over_dist=100,
    under_dist=100,
):
    """Generate RCX solver patterns using direct Python/C++ APIs."""
    _openroad_symbol("gen_solver_patterns_py")(
        process_file,
        process_name,
        int(version),
        int(wire_cnt),
        int(length),
        int(over_dist),
        int(under_dist),
        w_list,
        s_list,
    )


def _placement_displacement(max_displacement):
    if max_displacement is None:
        return 0, 0

    if isinstance(max_displacement, int):
        return (
            _non_negative_int(max_displacement, "max_displacement"),
            _non_negative_int(max_displacement, "max_displacement"),
        )

    if len(max_displacement) != 2:
        utl.error(
            utl.DPL,
            101,
            "max_displacement must be an integer or a two-item sequence.",
        )

    return (
        _non_negative_int(max_displacement[0], "max_displacement"),
        _non_negative_int(max_displacement[1], "max_displacement"),
    )


def _non_negative_int(value, name):
    if isinstance(value, bool) or not isinstance(value, int) or value < 0:
        utl.error(utl.DPL, 106, f"{name} must be a non-negative integer.")
    return value


def _as_list(value):
    if isinstance(value, str):
        return [value]
    return list(value)


def _get_masters(design, names):
    patterns = _as_list(names)
    matched_masters = []
    db = design.getTech().getDB()

    for pattern in patterns:
        for lib in db.getLibs():
            for master in lib.getMasters():
                if re.fullmatch(pattern, master.getConstName()) is not None:
                    matched_masters.append(master)

    if len(matched_masters) == 0:
        utl.warn(utl.DPL, 105, f"{patterns} did not match any masters.")

    return matched_masters


def _get_instances(design, names):
    inst_names = _as_list(names)
    block = design.getBlock()
    if block is None:
        utl.error(utl.DPL, 102, "No design block found.")

    insts = []
    for name in inst_names:
        inst = block.findInst(name)
        if inst is None:
            utl.error(utl.DPL, 107, f"Instance {name} was not found.")
        insts.append(inst)

    return insts


def _find_inst(design, inst_name, tool, msg_id):
    _require_block(design, tool, msg_id)
    inst = design.getBlock().findInst(inst_name)
    if inst is None:
        utl.error(tool, msg_id, f"Cannot find instance {inst_name} in the design.")
    return inst


def _find_macro_inst(design, macro_name):
    _require_block(design, utl.MPL, 20)
    inst = design.getBlock().findInst(macro_name)
    if inst is None:
        utl.error(utl.MPL, 20, f"Couldn't find a macro named {macro_name}.")
    if not inst.isBlock():
        utl.error(utl.MPL, 21, f"{inst.getName()} is not a macro.")
    return inst


def _parse_mpl_halo(halo):
    values = [float(value) for value in _split_values(halo)]
    if len(values) not in (2, 4):
        utl.error(utl.MPL, 72, "Halo must have 2 or 4 values.")
    if len(values) == 2:
        left, bottom = values
        values = [left, bottom, left, bottom]
    if any(value < 0.0 for value in values):
        utl.error(utl.MPL, 73, "Halo values must be non-negative.")
    return values


def _pad_required(value, command, arg):
    if value is None:
        utl.error(utl.PAD, 104, f"{arg} is required for {command}")
    return value


def _upf_entries(value):
    if value is None:
        return []
    if isinstance(value, str):
        return [value]
    values = list(value)
    if not values:
        return []
    if all(not isinstance(item, (list, tuple)) for item in values):
        return [values]
    return values


def _upf_list_arg(value, max_len):
    values = _split_values(value)
    while len(values) < max_len:
        values.append("")
    return values[:max_len]


def _upf_exact_list_arg(value, length, tool, msg_id):
    values = _split_values(value)
    if len(values) != length:
        utl.error(tool, msg_id, f"The port map should be a list of exactly {length} elements")
    return values


def _required_ram_int(value, name, msg_id):
    if value is None:
        utl.error(utl.RAM, msg_id, f"The -{name} argument must be specified.")
    return int(value)


def _ram_layer_pair(value, name, missing_msg_id, length_msg_id):
    if value is None:
        utl.error(utl.RAM, missing_msg_id, f"The -{name} argument must be specified.")
    values = _split_values(value)
    if len(values) != 2:
        utl.error(utl.RAM, length_msg_id, f"-{name} is not a list of 2 values")
    return values[0], float(values[1])


def _ram_layer_triplet(value, name, missing_msg_id, length_msg_id):
    if value is None:
        utl.error(utl.RAM, missing_msg_id, f"The -{name} argument must be specified.")
    values = _split_values(value)
    if len(values) != 3:
        utl.error(utl.RAM, length_msg_id, f"-{name} is not a list of 3 values")
    return values[0], float(values[1]), float(values[2])


def _require_block(design, tool, msg_id):
    block = design.getBlock()
    if block is None:
        utl.error(tool, msg_id, "No design block found.")
    return block


def _require_tech(design, tool, msg_id):
    tech = design.getTech().getDB().getTech()
    if tech is None:
        utl.error(tool, msg_id, "Missing dbTech.")
    return tech


def _warn(tool, msg_id, msg):
    if os.environ.get("TEST_SRCDIR", ""):
        print(f"Warning: {msg}")
    else:
        utl.warn(tool, msg_id, msg)


def _error(tool, msg_id, msg):
    if os.environ.get("TEST_SRCDIR", ""):
        raise ValueError(msg)
    else:
        utl.error(tool, msg_id, msg)


def _find_single_liberty_cell(lib_cell, cmd_name):
    names = _split_values(lib_cell)
    if len(names) != 1:
        _error(utl.RSZ, 1057, f"{cmd_name} requires exactly one Liberty cell.")
    cell = _openroad_symbol("find_liberty_cell_py")(names[0])
    if cell is None:
        _error(utl.RSZ, 1058, f"Liberty cell {names[0]} not found.")
    return cell


def _find_liberty_port_object(design, lib_port, tool, msg_id):
    if not isinstance(lib_port, str):
        return lib_port

    find_port = _openroad_symbol("find_liberty_port_py")
    port = find_port(lib_port)
    if port is not None:
        return port

    matches = get_lib_pins(design, lib_port, quiet=True)
    if matches:
        port = find_port(matches[0])
        if port is not None:
            return port

    _error(tool, msg_id, f"Liberty port {lib_port} not found.")


def _default_manpath():
    try:
        docs_path = _openroad_symbol("get_docs_path_py")()
        return os.path.join(docs_path, "cat")
    except ImportError:
        repo_root = os.path.abspath(
            os.path.join(os.path.dirname(__file__), "..", "..")
        )
        return os.path.join(repo_root, "docs", "cat")


def _valid_manpath(path):
    return os.path.isdir(os.path.join(path, "cat1"))


def _print_man_page(content, *, no_pager):
    lines = content.splitlines()
    page_size = 40
    for start in range(0, len(lines), page_size):
        page = lines[start : start + page_size]
        print("\n".join(page))
        if no_pager or start + page_size >= len(lines):
            continue
        try:
            reply = input("---\nPress 'q' to quit or any other key to continue: \n---")
        except EOFError:
            break
        if reply == "q":
            break


def _par_bool(value):
    if isinstance(value, bool):
        return value
    if isinstance(value, str):
        lowered = value.strip().lower()
        if lowered in ("1", "true", "yes", "on"):
            return True
        if lowered in ("0", "false", "no", "off"):
            return False
    if isinstance(value, int):
        return bool(value)
    _error(utl.PAR, 1000, f"Cannot parse boolean value {value}.")


def _par_float_list(value, default):
    if value is None:
        return list(default)
    return [float(item) for item in _split_values(value)]


def _set_max_utilization(resizer, max_utilization):
    if max_utilization is None:
        resizer.setMaxUtilization(0.0)
        return
    if not (0.0 <= max_utilization <= 100.0):
        _error(utl.RSZ, 1050, "max_utilization must be between 0 and 100.")
    resizer.setMaxUtilization(max_utilization / 100.0)


def _parse_max_wire_length(max_wire_length):
    if max_wire_length is None:
        return 0.0
    if not isinstance(max_wire_length, (int, float)) or max_wire_length <= 0:
        _error(utl.RSZ, 1051, "max_wire_length must be a positive number.")
    return max_wire_length * 1e-6


def _percent(value, name, tool, msg_id):
    if not isinstance(value, (int, float)) or not (0 <= value <= 100):
        _error(tool, msg_id, f"{name} must be between 0 and 100.")
    return value


def _get_layer_idx(design, layer_name):
    layer = _find_tech_layer(design, layer_name, utl.GRT, 501)
    return layer.getRoutingLevel()


def _get_layer_range(design, layer_range):
    first, last = layer_range.split("-", 1)
    first_idx = _get_layer_idx(design, first)
    last_idx = _get_layer_idx(design, last)
    if first_idx > last_idx:
        utl.error(utl.GRT, 502, "Input format to define layer range is min-max.")
    return first_idx, last_idx


def _check_routing_layer_by_index(design, layer_idx):
    tech = design.getTech().getDB().getTech()
    if tech is None:
        utl.error(utl.GRT, 503, "No technology has been read.")
    if layer_idx < 0:
        utl.error(utl.GRT, 504, "Layer index must be non negative.")

    max_routing_layer = tech.getRoutingLayerCount()
    if layer_idx > max_routing_layer:
        max_layer = tech.findRoutingLayer(max_routing_layer)
        utl.error(
            utl.GRT,
            505,
            f"Layer index {layer_idx} is greater than the max routing layer "
            f"({max_layer.getConstName()}).",
        )


def _layer_has_tracks(design, layer, *, orient):
    if layer is None:
        return False
    _require_block(design, utl.GRT, 991)
    track_grid = design.getBlock().findTrackGrid(layer)
    if track_grid is None:
        return False
    if orient == _Orient.HORZ:
        return track_grid.getNumGridPatternsY() > 0
    if orient == _Orient.VERT:
        return track_grid.getNumGridPatternsX() > 0
    utl.error(utl.GRT, 508, f"Unknown routing orientation: {orient}.")


def _find_net(design, net_name, tool, msg_id):
    _require_block(design, tool, msg_id)
    net = design.getBlock().findNet(net_name)
    if net is None:
        utl.error(tool, msg_id, f"Cannot find net {net_name} in the design.")
    return net


def _decap_cell_pairs(cells):
    if isinstance(cells, dict):
        return list(cells.items())

    if isinstance(cells, str):
        values = cells.split()
    else:
        values = list(cells)

    if values and all(isinstance(item, (list, tuple)) and len(item) == 2 for item in values):
        return [(str(cell_name), decap) for cell_name, decap in values]

    if len(values) % 2 != 0:
        utl.error(utl.PSM, 181, "-cells must be a list of cell and decap pairs")

    pairs = []
    for idx in range(0, len(values), 2):
        pairs.append((str(values[idx]), values[idx + 1]))
    return pairs


def _db_nets_from_patterns(design, patterns):
    nets = []
    for name in get_nets(design, patterns):
        net = design.getBlock().findNet(name)
        if net is not None:
            nets.append(net)
    return nets


def _enum_name(value):
    if hasattr(value, "getString"):
        return value.getString()
    return str(value).split(".")[-1]


def _undefined_if_empty(value):
    return "undefined" if value is None or value == "" else value


def _find_master(design, master_name, tool, msg_id):
    master = design.getTech().getDB().findMaster(master_name)
    if master is None:
        utl.error(tool, msg_id, f"Master {master_name} not found.")
    return master


def _find_tap_master(design, master_name):
    master = design.getTech().getDB().findMaster(master_name)
    if master is None:
        utl.error(utl.TAP, 102, f"Unable to find {master_name}")
    return master


def _find_optional_tap_master(design, master_name):
    if master_name is None or master_name == "":
        return None
    return _find_tap_master(design, master_name)


def _find_optional_tap_masters(design, master_names):
    return [
        _find_tap_master(design, master_name)
        for master_name in _split_values(master_names or [])
    ]


def _find_corner(design, corner):
    timing = _timing_type()(design)
    if not corner:
        return timing.cmdCorner()
    return timing.findCorner(corner)


def _timing_type():
    try:
        from . import Timing
    except ImportError:
        from openroad import Timing
    return Timing


def _timing_minmax(setup):
    timing = _timing_type()
    if setup:
        return getattr(timing, "Max", 1)
    return getattr(timing, "Min", 0)


def _metric_minmax(
    command,
    setup,
    hold,
    *,
    setup_metric,
    hold_metric,
    error_id,
):
    if setup and hold:
        utl.error(utl.ORD, error_id, "both setup and hold specified.")
    if hold and not setup:
        return _timing_minmax(False), hold_metric
    return _timing_minmax(True), setup_metric


def _metric_setup_hold(
    command,
    setup,
    hold,
    *,
    setup_metric,
    hold_metric,
    error_id,
):
    if setup and hold:
        utl.error(utl.ORD, error_id, "both setup and hold specified.")
    if hold and not setup:
        return False, hold_metric
    return True, setup_metric


def _metric_float(name, value):
    if hasattr(utl, "metric_float"):
        utl.metric_float(name, value)
        return
    if hasattr(utl, "metric"):
        utl.metric(name, value)
        return
    _error(utl.UTL, 1050, "utl metric APIs are not available in this Python build.")


def _metric_integer(name, value):
    if hasattr(utl, "metric_integer"):
        utl.metric_integer(name, value)
        return
    if hasattr(utl, "metric_int"):
        utl.metric_int(name, value)
        return
    if hasattr(utl, "metric"):
        utl.metric(name, value)
        return
    _error(utl.UTL, 1050, "utl metric APIs are not available in this Python build.")


def _is_positive_int(value, name, tool, msg_id):
    if value is None:
        return False
    if isinstance(value, int) and not isinstance(value, bool) and value > 0:
        return True
    utl.error(tool, msg_id, f"TypeError: {name}={value} is not a positive integer.")
    return False


def _non_negative_cardinal(value, name, tool, msg_id):
    if isinstance(value, int) and not isinstance(value, bool) and value >= 0:
        return True
    utl.error(tool, msg_id, f"TypeError: {name}={value} is not a non-negative integer.")
    return False


def _is_positive_float(value, name, tool, msg_id):
    if value is None:
        return False
    if isinstance(value, (int, float)) and not isinstance(value, bool) and value > 0.0:
        return True
    utl.error(tool, msg_id, f"TypeError: {name}={value} is not a positive float.")
    return False


def _dst_port(value, command, msg_id):
    if value is None:
        utl.error(utl.DST, msg_id, f"-port is required in {command} cmd.")
    try:
        port = int(value)
    except (TypeError, ValueError):
        utl.error(utl.DST, msg_id, f"Port {value} is not an integer.")
        return 0
    if port < 0 or port > 65535:
        utl.error(utl.DST, msg_id, f"Port {port} is outside the unsigned short range.")
    return port


def _parse_ppl_layer_name(design, layer_name):
    return _find_tech_layer(design, layer_name, utl.PPL, 351)


def _db_layer_has_tracks(design, layer, *, horz=False):
    if layer is None:
        return False
    block = design.getBlock()
    track_grid = block.findTrackGrid(layer)
    if track_grid is None:
        return False
    if horz:
        return track_grid.getNumGridPatternsY() > 0
    return track_grid.getNumGridPatternsX() > 0


def _db_layer_has_hor_tracks(design, layer):
    return _db_layer_has_tracks(design, layer, horz=True)


def _db_layer_has_ver_tracks(design, layer):
    return _db_layer_has_tracks(design, layer, horz=False)


def _parse_ppl_edge(design, edge):
    if edge not in ["top", "bottom", "left", "right"]:
        utl.error(utl.PPL, 327, f"{edge} is an invalid edge.")
    return design.getIOPlacer().getEdge(edge)


def _get_edge_extreme(design, begin, edge):
    die_area = design.getBlock().getDieArea()
    if edge in ["top", "bottom"]:
        return die_area.xMin() if begin else die_area.xMax()
    if edge in ["left", "right"]:
        return die_area.yMin() if begin else die_area.yMax()
    utl.error(utl.PPL, 329 if begin else 330, f"Invalid edge {edge}.")


def _parse_edge_interval(design, edge, interval):
    if interval == "*":
        return _get_edge_extreme(design, True, edge), _get_edge_extreme(
            design, False, edge
        )
    if "-" not in interval:
        utl.error(utl.PPL, 325, f"{interval} is an invalid region.")
    begin, end = interval.split("-", 1)
    if begin == "*":
        begin = _get_edge_extreme(design, True, edge)
    else:
        begin = design.micronToDBU(float(begin))
    if end == "*":
        end = _get_edge_extreme(design, False, edge)
    else:
        end = design.micronToDBU(float(end))
    return begin, end


def _parse_pin_names(design, names):
    if names is None:
        utl.error(utl.PPL, 364, "pin_names is required.")
    if bool(re.findall(" ", names)):
        pattern = re.compile("|".join(names.split()))
    else:
        pattern = re.compile(names)

    pin_list = []
    for bterm in design.getBlock().getBTerms():
        if bool(pattern.match(bterm.getName())):
            pin_list.append(bterm)
    return pin_list


def _parse_ppl_rect(design, region):
    if region == "*":
        die_area = design.getBlock().getDieArea()
        return _odb_module().Rect(
            die_area.xMin(), die_area.yMin(), die_area.xMax(), die_area.yMax()
        )
    parts = region.split()
    if len(parts) != 4:
        utl.error(utl.PPL, 363, f"region should be a list of 4 values. It is {region}.")
    llx, lly, urx, ury = [design.micronToDBU(float(value)) for value in parts]
    return _odb_module().Rect(llx, lly, urx, ury)


def _find_tech_layer(design, layer_name, tool, msg_id):
    tech = design.getTech().getDB().getTech()
    if tech is None:
        utl.error(tool, msg_id, "No technology has been read.")
    layer = tech.findLayer(layer_name)
    if layer is None:
        utl.error(tool, msg_id, f"Layer {layer_name} not found.")
    return layer


def _pdn_layer(design, name):
    layer = design.getTech().getDB().getTech().findLayer(name)
    if layer is None:
        utl.error(utl.PDN, 1023, f"Unable to find {name} layer.")
    return layer


def _pdn_layers(design, names):
    return [_pdn_layer(design, name) for name in _split_values(names)]


def _pdn_routing_layers(design):
    layers = []
    for layer in design.getTech().getDB().getTech().getLayers():
        if layer.getRoutingLevel() > 0:
            layers.append(layer)
    return layers


def _pdn_domain_name(name):
    return "Core" if name == "CORE" else name


def _pdn_domains(design, names):
    pdngen = design.getPdnGen()
    if names is None:
        domain = pdngen.findDomain("Core")
        if domain is None:
            utl.error(utl.PDN, 1032, "Unable to find Core domain.")
        return [domain]
    domains = []
    for name in _split_values(names):
        domain = pdngen.findDomain(_pdn_domain_name(name))
        if domain is None:
            utl.error(utl.PDN, 1032, f"Unable to find {name} domain.")
        domains.append(domain)
    return domains


def _pdn_mterm(master, term):
    mterm = master.findMTerm(term)
    if mterm is None:
        utl.error(utl.PDN, 1047, f"Unable to find {term} on {master.getName()}")
    return mterm


def _pdn_starts_with(value, *, allow_grid=False, default_ground=False):
    pdn = _pdn_module()
    if value is None:
        if allow_grid:
            return pdn.kGrid
        return pdn.kGround if default_ground else pdn.kGround
    if str(value).upper() == "POWER":
        return pdn.kPower
    if str(value).upper() == "GROUND":
        return pdn.kGround
    utl.error(utl.PDN, 1035, f"Unknown -starts_with option: {value}")


def _pdn_extension(*, extend_to_core_ring=False, extend_to_boundary=False):
    pdn = _pdn_module()
    if extend_to_core_ring:
        return pdn.kRings
    if extend_to_boundary:
        return pdn.kBoundary
    return pdn.kCore


def _pdn_one_to_two(arg, values):
    values = _split_values(values)
    if len(values) == 1:
        return [values[0], values[0]]
    if len(values) == 2:
        return values
    utl.error(utl.PDN, 1033, f"Argument {arg} must consist of 1 or 2 entries.")


def _pdn_one_to_four(arg, values):
    values = _split_values(values)
    if len(values) == 1:
        return values * 4
    if len(values) == 2:
        return values * 2
    if len(values) == 4:
        return values
    utl.error(utl.PDN, 1034, f"Argument {arg} must consist of 1, 2 or 4 entries.")


def _pdn_nets(design, names, msg_id):
    nets = []
    block = design.getBlock()
    for net_name in _split_values(names):
        net = block.findNet(net_name)
        if net is None:
            utl.error(utl.PDN, msg_id, f"Unable to find net {net_name}.")
        nets.append(net)
    return nets


def _pdn_fixed_vias(design, via_names):
    tech = design.getTech().getDB().getTech()
    generate_vias = []
    tech_vias = []
    for via_name in _split_values(via_names):
        tech_via = tech.findVia(via_name)
        generate_via = tech.findViaGenerateRule(via_name)
        if tech_via is None and generate_via is None:
            utl.error(utl.PDN, 1021, f"Unable to find via: {via_name}")
        if tech_via is not None:
            tech_vias.append(tech_via)
        if generate_via is not None:
            generate_vias.append(generate_via)
    return generate_vias, tech_vias


def _pdn_orientations(orientations):
    if orientations is None:
        return []
    valid = ["R0", "R90", "R180", "R270", "MX", "MY", "MXR90", "MYR90"]
    lef = {
        "N": "R0",
        "FN": "MY",
        "S": "R180",
        "FS": "MX",
        "E": "R270",
        "FE": "MYR90",
        "W": "R90",
        "FW": "MXR90",
    }
    checked = []
    for orient in _split_values(orientations):
        if orient in valid:
            checked.append(orient)
        elif orient in lef:
            checked.append(lef[orient])
        else:
            utl.error(
                utl.PDN,
                1036,
                f"Invalid orientation {orient} specified, must be one of {' '.join(valid)}",
            )
    return checked


def _pdn_matches_orient(orients, orient):
    return not orients or _enum_name(orient) in orients


def _pdn_matching_insts(design, patterns):
    block = design.getBlock()
    matches = []
    for pattern in _split_values(patterns):
        sub_matches = []
        for inst in block.getInsts():
            if re.search(pattern, inst.getName()) is not None:
                sub_matches.append(inst)
        if not sub_matches:
            utl.error(utl.PDN, 1030, f"Unable to find instance: {pattern}")
        matches.extend(sub_matches)
    return _pdn_unique_by_name(matches)


def _pdn_matching_masters(design, patterns):
    db = design.getTech().getDB()
    matches = []
    for pattern in _split_values(patterns):
        sub_matches = []
        for lib in db.getLibs():
            for master in lib.getMasters():
                if re.search(pattern, master.getName()) is not None:
                    sub_matches.append(master)
        if not sub_matches:
            _warn(utl.PDN, 1031, f"Unable to find cells: {pattern}")
        matches.extend(sub_matches)
    return _pdn_unique_by_name(matches)


def _define_pdn_grid_macro(
    design,
    *,
    name,
    voltage_domains,
    orient,
    instances,
    cells,
    halo,
    starts_with,
    obstructions,
    grid_over_pg_pins,
    grid_over_boundary,
    default,
    is_bump,
):
    if grid_over_pg_pins and grid_over_boundary:
        utl.error(
            utl.PDN,
            1026,
            "Options -grid_over_pg_pins and -grid_over_boundary are mutually exclusive.",
        )
    exclusive = int(instances is not None) + int(cells is not None) + int(bool(default))
    if exclusive > 1:
        utl.error(
            utl.PDN,
            1027,
            "Options -instances, -cells, and -default are mutually exclusive.",
        )
    if exclusive == 0:
        utl.error(utl.PDN, 1028, "Either -instances, -cells, or -default must be specified.")
    if name is None:
        utl.error(utl.PDN, 1029, "-name is required")

    pdngen = design.getPdnGen()
    if pdngen.findGrid(name):
        utl.error(utl.PDN, 1044, f'Grid named "{name}" already defined.')

    halo_values = [
        _microns_to_dbu(design, value)
        for value in _pdn_one_to_four("-halo", [0, 0, 0, 0] if halo is None else halo)
    ]
    domains = _pdn_domains(design, voltage_domains)
    obstructions_list = _pdn_layers(design, obstructions)
    orients = _pdn_orientations(orient)
    starts = _pdn_starts_with(starts_with, default_ground=True)
    pg_pins_to_boundary = not bool(grid_over_pg_pins)

    if instances is not None:
        insts = []
        for inst in _pdn_matching_insts(design, instances):
            if hasattr(inst, "isFixed") and not inst.isFixed():
                _warn(
                    utl.PDN,
                    1050,
                    f"Ignoring non-fixed instance for grid ({name}): {inst.getName()}",
                )
                continue
            insts.append(inst)
    else:
        masters = []
        cell_patterns = ".*" if default else cells
        for master in _pdn_matching_masters(design, cell_patterns):
            if not master.isBlock():
                if not default:
                    _warn(
                        utl.PDN,
                        1041,
                        f"Ignoring non-block cell for grid ({name}): {master.getName()}",
                    )
                continue
            masters.append(master)
        master_set = set(masters)
        insts = [
            inst
            for inst in design.getBlock().getInsts()
            if inst.getMaster() in master_set
        ]

    for inst in _pdn_unique_by_name(insts):
        if not _pdn_matches_orient(orients, inst.getOrient()):
            continue
        for domain in domains:
            pdngen.makeInstanceGrid(
                domain,
                name,
                starts,
                inst,
                halo_values,
                pg_pins_to_boundary,
                bool(default),
                obstructions_list,
                bool(is_bump),
            )


def _pdn_unique_by_name(objects):
    unique = {}
    for obj in objects:
        unique[obj.getName()] = obj
    return [unique[name] for name in sorted(unique)]


def _parse_ifp_sites(design, site_name, additional_sites, flip_sites):
    if site_name is None:
        utl.error(utl.IFP, 35, "use site to add placement rows.")
    floorplan = design.getFloorplan()
    base_site = floorplan.findSite(site_name)
    additional = [floorplan.findSite(name) for name in _split_values(additional_sites or [])]
    flipped = [floorplan.findSite(name) for name in _split_values(flip_sites or [])]
    return {"site": base_site, "additional": additional, "flipped": flipped}


def _parse_row_parity(row_parity):
    row_parity = row_parity or "NONE"
    if row_parity not in ["NONE", "ODD", "EVEN"]:
        utl.error(utl.IFP, 57, "row_parity must be NONE, ODD or EVEN.")
    return row_parity


def _parse_ifp_gap(design, gap):
    if gap is None:
        return -(2**31)
    return design.micronToDBU(float(gap))


def _dbu_per_micron(design):
    tech = design.getTech().getDB().getTech()
    if tech is None:
        utl.error(utl.ORD, 50, "No tech is loaded")
    return tech.getDbUnitsPerMicron()


def _microns_to_dbu(design, microns):
    return round(float(microns) * _dbu_per_micron(design))


def _image_area(area):
    if area is None:
        return [0.0, 0.0, 0.0, 0.0]
    values = [float(value) for value in _split_values(area)]
    if len(values) != 4:
        utl.error(utl.WEB, 26, "Area must contain 4 elements.")
    return values


def _display_option_vectors(display_options):
    if display_options is None:
        return [], []
    if isinstance(display_options, dict):
        items = list(display_options.items())
    else:
        items = list(display_options)

    names = []
    values = []
    for item in items:
        if len(item) != 2:
            utl.error(utl.WEB, 28, "Display option must have 2 elements.")
        names.append(str(item[0]))
        values.append(1 if bool(item[1]) else 0)
    return names, values


def _parse_core_space(design, core_space):
    values = [float(value) for value in _split_values(core_space)]
    if len(values) == 1:
        values = values * 4
    elif len(values) != 4:
        utl.error(
            utl.IFP,
            13,
            "core_space is either a list of 4 margins or one value for all margins.",
        )
    for value in values:
        if value < 0:
            utl.error(utl.IFP, 14, "core_space must be non-negative.")
    return [design.micronToDBU(value) for value in values]


def _parse_ifp_rect(design, area, name):
    values = [float(value) for value in _split_values(area)]
    if len(values) != 4:
        utl.error(utl.IFP, 15, f"{name} is a list of 4 coordinates.")
    return _odb_module().Rect(
        design.micronToDBU(values[0]),
        design.micronToDBU(values[1]),
        design.micronToDBU(values[2]),
        design.micronToDBU(values[3]),
    )


def _parse_ifp_polygon(design, area, name):
    values = [float(value) for value in _split_values(area)]
    if len(values) % 2 != 0:
        utl.error(utl.IFP, 76, f"{name} must have an even number of coordinates.")
    if len(values) < 8:
        utl.error(utl.IFP, 77, f"{name} must have at least 4 vertices.")
    odb = _odb_module()
    points = []
    for index in range(0, len(values), 2):
        points.append(
            odb.Point(
                design.micronToDBU(values[index]),
                design.micronToDBU(values[index + 1]),
            )
        )
    return odb.Polygon(points)


def _microns_to_mfg_grid(design, microns, *, allow_zero=False):
    limit = 0 if allow_zero else 0.0
    if (
        not isinstance(microns, (int, float))
        or isinstance(microns, bool)
        or microns < limit
        or (not allow_zero and microns == 0)
    ):
        if allow_zero:
            utl.error(utl.IFP, 26, "track offset values must be non-negative.")
        utl.error(utl.IFP, 26, "track pitch values must be positive.")
    tech = design.getTech().getDB().getTech()
    if tech.hasManufacturingGrid():
        dbu = tech.getDbUnitsPerMicron()
        grid = tech.getManufacturingGrid()
        return round(round(float(microns) * dbu / grid) * grid)
    return design.micronToDBU(float(microns))


def _top_layer_constraint_rect(design, region):
    block = design.getBlock()
    match = re.fullmatch("(up):(.*)", region)
    if match is None:
        utl.error(utl.PPL, 359, f"Invalid top-layer region {region}.")
    body = match.group(2)
    if body == "*":
        top_grid_region = block.getBTermTopLayerGridRegion()
        if top_grid_region.isRect():
            return top_grid_region.getEnclosingRect()
        utl.error(utl.PPL, 359, "Top-layer grid region is not rectangular.")
    parts = body.split()
    if len(parts) != 4:
        utl.error(utl.PPL, 359, 'Box at top layer must have 4 values "llx lly urx ury".')
    llx, lly, urx, ury = [design.micronToDBU(float(value)) for value in parts]
    return _odb_module().Rect(llx, lly, urx, ury)


def _parse_odb_rect(
    design,
    region,
    *,
    invalid_msg_id,
    order_msg_id,
    command_name,
):
    values = _split_values(region)
    if len(values) != 4:
        utl.error(
            utl.ODB,
            invalid_msg_id,
            f"Invalid coordinates. region for {command_name} must be a list "
            "of 4 values {x1 y1 x2 y2}.",
        )
    x1, y1, x2, y2 = [_microns_to_dbu(design, value) for value in values]
    if x1 >= x2 or y1 >= y2:
        dbu = _dbu_per_micron(design)
        utl.error(
            utl.ODB,
            order_msg_id,
            "Invalid coordinates: "
            f"x1 ({x1 / dbu}) must be < x2 ({x2 / dbu}) and "
            f"y1 ({y1 / dbu}) must be < y2 ({y2 / dbu}).",
        )
    return x1, y1, x2, y2


def _check_rect_inside_die(design, block, rect, *, msg_id):
    x1, y1, x2, y2 = rect
    die = block.getDieArea()
    if (
        x1 < die.xMin()
        or y1 < die.yMin()
        or x2 > die.xMax()
        or y2 > die.yMax()
    ):
        dbu = _dbu_per_micron(design)
        utl.error(
            utl.ODB,
            msg_id,
            "Blockage coordinates "
            f"({x1 / dbu}, {y1 / dbu}, {x2 / dbu}, {y2 / dbu}) are outside "
            "die area "
            f"({die.xMin() / dbu}, {die.yMin() / dbu}, "
            f"{die.xMax() / dbu}, {die.yMax() / dbu}).",
        )


def _set_ndr_layer_rule(design, tech, ndr, layer_name, value, *, is_spacing):
    layer = tech.findLayer(layer_name)
    if layer is None:
        _warn(utl.ODB, 1000, f"Layer {layer_name} not found, skipping NDR for this layer.")
        return
    if _enum_name(layer.getType()) != "ROUTING":
        return

    rule = ndr.getLayerRule(layer)
    if rule is None:
        rule = _odb_module().dbTechLayerRule_create(ndr, layer)

    text = str(value).strip()
    if text.startswith("*"):
        scale = float(text[1:])
        dbu_value = round(scale * (layer.getSpacing() if is_spacing else layer.getWidth()))
    else:
        try:
            dbu_value = _microns_to_dbu(design, float(text))
        except ValueError:
            _warn(utl.ODB, 1009, "Invalid input in create_ndr cmd.")
            return

    if is_spacing:
        rule.setSpacing(dbu_value)
    else:
        rule.setWidth(dbu_value)


def _set_ndr_rules(design, tech, ndr, values, *, is_spacing):
    if len(values) == 1:
        for layer in tech.getLayers():
            if _enum_name(layer.getType()) == "ROUTING":
                _set_ndr_layer_rule(
                    design, tech, ndr, layer.getName(), values[0], is_spacing=is_spacing
                )
        return

    for index in range(0, len(values), 2):
        layers = str(values[index])
        value = values[index + 1]
        if ":" not in layers:
            _set_ndr_layer_rule(design, tech, ndr, layers, value, is_spacing=is_spacing)
            continue

        first_layer, last_layer = layers.split(":", 1)
        found_first = False
        found_last = False
        for layer in tech.getLayers():
            if _enum_name(layer.getType()) != "ROUTING":
                continue
            if not found_first:
                if layer.getName() == first_layer:
                    found_first = True
                else:
                    continue
            _set_ndr_layer_rule(
                design, tech, ndr, layer.getName(), value, is_spacing=is_spacing
            )
            if layer.getName() == last_layer:
                found_last = True
                break
        if not found_first:
            _warn(utl.ODB, 1001, f"Layer {first_layer} not found.")
        if not found_last:
            _warn(utl.ODB, 1002, f"Layer {last_layer} not found.")


def _find_odb_group(block, name, msg_id, message="group does not exist."):
    group = block.findGroup(name)
    if group is None:
        utl.error(utl.ODB, msg_id, message)
    return group


def _odb_group_type(group):
    return _enum_name(group.getType())


def _is_voltage_domain_group(group):
    return _odb_group_type(group) == "VOLTAGE_DOMAIN"


def _is_physical_cluster_group(group):
    return _odb_group_type(group) == "PHYSICAL_CLUSTER"


def _assign_domain_net(design, domain, net, *, power):
    if domain is None:
        utl.error(utl.ODB, 326 if power else 332, "define domain name.")
    if net is None:
        utl.error(utl.ODB, 327 if power else 333, "define net name.")
    block = _require_block(design, utl.ODB, 328 if power else 334)
    group = _find_odb_group(block, domain, 329 if power else 335)
    if _is_physical_cluster_group(group):
        utl.error(utl.ODB, 330 if power else 336, "group is not of voltage domain type.")
    db_net = block.findNet(net)
    if db_net is None:
        utl.error(utl.ODB, 331 if power else 337, "net does not exist.")
    if power:
        group.addPowerNet(db_net)
    else:
        group.addGroundNet(db_net)


def _report_group_items(title, items, name_method):
    items = list(items)
    if not items:
        return
    utl.report(f"  * {title}: ")
    for item in items:
        utl.report(f"    * {getattr(item, name_method)()}")


def _odb_module():
    try:
        import odb
        return odb
    except ImportError:
        pass
    try:
        from . import odb
        return odb
    except ImportError:
        pass
    try:
        from . import odb_py
        return odb_py
    except ImportError:
        import odb_py
        return odb_py


def _rcx_module():
    try:
        import rcx
        return rcx
    except ImportError:
        pass
    try:
        import rcx_py
        return rcx_py
    except ImportError:
        pass
    try:
        from . import rcx_py
        return rcx_py
    except ImportError:
        pass
    try:
        from . import rcx
        return rcx
    except ImportError:
        pass
    raise ImportError("OpenROAD RCX Python module is not available.")


def _grt_module():
    try:
        import grt
        return grt
    except ImportError:
        pass
    try:
        import grt_py
        return grt_py
    except ImportError:
        pass
    try:
        from . import grt_py
        return grt_py
    except ImportError:
        pass
    try:
        from . import grt
        return grt
    except ImportError:
        pass
    raise ImportError("OpenROAD GRT Python module is not available.")


def _gpl_module():
    try:
        import gpl
        return gpl
    except ImportError:
        pass
    try:
        import gpl_py
        return gpl_py
    except ImportError:
        pass
    try:
        from . import gpl_py
        return gpl_py
    except ImportError:
        pass
    try:
        from . import gpl
        return gpl
    except ImportError:
        pass
    raise ImportError("OpenROAD GPL Python module is not available.")


def _par_module():
    try:
        import par
        return par
    except ImportError:
        pass
    try:
        import par_py
        return par_py
    except ImportError:
        pass
    try:
        from . import par_py
        return par_py
    except ImportError:
        pass
    try:
        from . import par
        return par
    except ImportError:
        pass
    raise ImportError("OpenROAD PAR Python module is not available.")


def _tap_module():
    try:
        import tap
        return tap
    except ImportError:
        pass
    try:
        import tap_py
        return tap_py
    except ImportError:
        pass
    try:
        from . import tap_py
        return tap_py
    except ImportError:
        pass
    try:
        from . import tap
        return tap
    except ImportError:
        pass
    raise ImportError("OpenROAD TAP Python module is not available.")


def _pdn_module():
    try:
        import pdn
        return pdn
    except ImportError:
        pass
    try:
        from . import pdngen
        return pdngen
    except ImportError:
        pass
    try:
        from . import pdngen_py
        return pdngen_py
    except ImportError:
        pass
    try:
        import pdngen
        return pdngen
    except ImportError:
        pass
    try:
        import pdngen_py
        return pdngen_py
    except ImportError:
        pass
    import openroad as pdngen
    return pdngen


def _drt_module():
    try:
        import drt
        return drt
    except ImportError:
        pass
    try:
        import drt_py
        return drt_py
    except ImportError:
        pass
    try:
        from . import drt_py
        return drt_py
    except ImportError:
        pass
    try:
        from . import drt
        return drt
    except ImportError:
        pass
    raise ImportError("OpenROAD DRT Python module is not available.")


def _openroad_symbol(name):
    try:
        from . import openroadpy
        return getattr(openroadpy, name)
    except (ImportError, AttributeError):
        pass
    try:
        import openroadpy
        return getattr(openroadpy, name)
    except (ImportError, AttributeError):
        pass
    try:
        import openroad
        return getattr(openroad, name)
    except (ImportError, AttributeError):
        pass
    raise ImportError(f"OpenROAD Python symbol {name} is not available.")


def _thread_count():
    try:
        from . import thread_count
        return thread_count()
    except ImportError:
        pass
    try:
        from openroad import thread_count
        return thread_count()
    except ImportError:
        return 1


def _set_option(options, name, value):
    if value is not None:
        setattr(options, name, value)


def _split_values(values):
    if values is None:
        return []
    if isinstance(values, str):
        return values.split()
    return list(values)


def _flatten_values(values):
    flat = []
    for value in values:
        if isinstance(value, str):
            flat.extend(value.split())
        elif isinstance(value, (list, tuple, set)):
            flat.extend(value)
        else:
            flat.append(value)
    return flat
