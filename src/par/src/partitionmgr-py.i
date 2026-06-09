// SPDX-License-Identifier: BSD-3-Clause
// Copyright (c) 2022-2025, The OpenROAD Authors

%{
#include "par/PartitionMgr.h"
#include "ord/OpenRoad.hh"
%}

%include "../../Exception-py.i"

%include <std_vector.i>
%include <std_string.i>

namespace std
{
#ifndef SWIG_VECTOR_INT
#define SWIG_VECTOR_INT
  %template(vector_int) std::vector<int>;
#endif
#ifndef SWIG_VECTOR_FLOAT
#define SWIG_VECTOR_FLOAT
  %template(vector_float) std::vector<float>;
#endif
}

%include "par/PartitionMgr.h"

%inline %{

namespace par {

PartitionMgr* partition_mgr_py()
{
  return ord::OpenRoad::openRoad()->getPartitionMgr();
}

void triton_part_hypergraph_py(unsigned int num_parts,
                               float balance_constraint,
                               const std::vector<float>& base_balance,
                               const std::vector<float>& scale_factor,
                               unsigned int seed,
                               int vertex_dimension,
                               int hyperedge_dimension,
                               int placement_dimension,
                               const char* hypergraph_file,
                               const char* fixed_file,
                               const char* community_file,
                               const char* group_file,
                               const char* placement_file,
                               const std::vector<float>& e_wt_factors,
                               const std::vector<float>& v_wt_factors,
                               const std::vector<float>& placement_wt_factors,
                               int thr_coarsen_hyperedge_size_skip,
                               int thr_coarsen_vertices,
                               int thr_coarsen_hyperedges,
                               float coarsening_ratio,
                               int max_coarsen_iters,
                               float adj_diff_ratio,
                               int min_num_vertices_each_part,
                               int num_initial_solutions,
                               int num_best_initial_solutions,
                               int refiner_iters,
                               int max_moves,
                               float early_stop_ratio,
                               int total_corking_passes,
                               bool v_cycle_flag,
                               int max_num_vcycle,
                               int num_coarsen_solutions,
                               int num_vertices_threshold_ilp,
                               int global_net_threshold)
{
  partition_mgr_py()->tritonPartHypergraph(
      num_parts,
      balance_constraint,
      base_balance,
      scale_factor,
      seed,
      vertex_dimension,
      hyperedge_dimension,
      placement_dimension,
      hypergraph_file,
      fixed_file,
      community_file,
      group_file,
      placement_file,
      e_wt_factors,
      v_wt_factors,
      placement_wt_factors,
      thr_coarsen_hyperedge_size_skip,
      thr_coarsen_vertices,
      thr_coarsen_hyperedges,
      coarsening_ratio,
      max_coarsen_iters,
      adj_diff_ratio,
      min_num_vertices_each_part,
      num_initial_solutions,
      num_best_initial_solutions,
      refiner_iters,
      max_moves,
      early_stop_ratio,
      total_corking_passes,
      v_cycle_flag,
      max_num_vcycle,
      num_coarsen_solutions,
      num_vertices_threshold_ilp,
      global_net_threshold);
}

void evaluate_hypergraph_solution_py(
    unsigned int num_parts,
    float balance_constraint,
    const std::vector<float>& base_balance,
    const std::vector<float>& scale_factor,
    int vertex_dimension,
    int hyperedge_dimension,
    const char* hypergraph_file,
    const char* fixed_file,
    const char* group_file,
    const char* solution_file,
    const std::vector<float>& e_wt_factors,
    const std::vector<float>& v_wt_factors)
{
  partition_mgr_py()->evaluateHypergraphSolution(num_parts,
                                                 balance_constraint,
                                                 base_balance,
                                                 scale_factor,
                                                 vertex_dimension,
                                                 hyperedge_dimension,
                                                 hypergraph_file,
                                                 fixed_file,
                                                 group_file,
                                                 solution_file,
                                                 e_wt_factors,
                                                 v_wt_factors);
}

void triton_part_design_py(unsigned int num_parts,
                           float balance_constraint,
                           const std::vector<float>& base_balance,
                           const std::vector<float>& scale_factor,
                           unsigned int seed,
                           bool timing_aware_flag,
                           int top_n,
                           bool placement_flag,
                           bool fence_flag,
                           float fence_lx,
                           float fence_ly,
                           float fence_ux,
                           float fence_uy,
                           const char* fixed_file,
                           const char* community_file,
                           const char* group_file,
                           const char* solution_file,
                           float net_timing_factor,
                           float path_timing_factor,
                           float path_snaking_factor,
                           float timing_exp_factor,
                           float extra_delay,
                           bool guardband_flag,
                           const std::vector<float>& e_wt_factors,
                           const std::vector<float>& v_wt_factors,
                           const std::vector<float>& placement_wt_factors,
                           int thr_coarsen_hyperedge_size_skip,
                           int thr_coarsen_vertices,
                           int thr_coarsen_hyperedges,
                           float coarsening_ratio,
                           int max_coarsen_iters,
                           float adj_diff_ratio,
                           int min_num_vertices_each_part,
                           int num_initial_solutions,
                           int num_best_initial_solutions,
                           int refiner_iters,
                           int max_moves,
                           float early_stop_ratio,
                           int total_corking_passes,
                           bool v_cycle_flag,
                           int max_num_vcycle,
                           int num_coarsen_solutions,
                           int num_vertices_threshold_ilp,
                           int global_net_threshold)
{
  partition_mgr_py()->tritonPartDesign(num_parts,
                                       balance_constraint,
                                       base_balance,
                                       scale_factor,
                                       seed,
                                       timing_aware_flag,
                                       top_n,
                                       placement_flag,
                                       fence_flag,
                                       fence_lx,
                                       fence_ly,
                                       fence_ux,
                                       fence_uy,
                                       fixed_file,
                                       community_file,
                                       group_file,
                                       solution_file,
                                       net_timing_factor,
                                       path_timing_factor,
                                       path_snaking_factor,
                                       timing_exp_factor,
                                       extra_delay,
                                       guardband_flag,
                                       e_wt_factors,
                                       v_wt_factors,
                                       placement_wt_factors,
                                       thr_coarsen_hyperedge_size_skip,
                                       thr_coarsen_vertices,
                                       thr_coarsen_hyperedges,
                                       coarsening_ratio,
                                       max_coarsen_iters,
                                       adj_diff_ratio,
                                       min_num_vertices_each_part,
                                       num_initial_solutions,
                                       num_best_initial_solutions,
                                       refiner_iters,
                                       max_moves,
                                       early_stop_ratio,
                                       total_corking_passes,
                                       v_cycle_flag,
                                       max_num_vcycle,
                                       num_coarsen_solutions,
                                       num_vertices_threshold_ilp,
                                       global_net_threshold);
}

void evaluate_part_design_solution_py(
    unsigned int num_parts,
    float balance_constraint,
    const std::vector<float>& base_balance,
    const std::vector<float>& scale_factor,
    bool timing_aware_flag,
    int top_n,
    bool fence_flag,
    float fence_lx,
    float fence_ly,
    float fence_ux,
    float fence_uy,
    const char* fixed_file,
    const char* community_file,
    const char* group_file,
    const char* hypergraph_file,
    const char* hypergraph_int_weight_file,
    const char* solution_file,
    float net_timing_factor,
    float path_timing_factor,
    float path_snaking_factor,
    float timing_exp_factor,
    float extra_delay,
    bool guardband_flag,
    const std::vector<float>& e_wt_factors,
    const std::vector<float>& v_wt_factors)
{
  partition_mgr_py()->evaluatePartDesignSolution(num_parts,
                                                 balance_constraint,
                                                 base_balance,
                                                 scale_factor,
                                                 timing_aware_flag,
                                                 top_n,
                                                 fence_flag,
                                                 fence_lx,
                                                 fence_ly,
                                                 fence_ux,
                                                 fence_uy,
                                                 fixed_file,
                                                 community_file,
                                                 group_file,
                                                 hypergraph_file,
                                                 hypergraph_int_weight_file,
                                                 solution_file,
                                                 net_timing_factor,
                                                 path_timing_factor,
                                                 path_snaking_factor,
                                                 timing_exp_factor,
                                                 extra_delay,
                                                 guardband_flag,
                                                 e_wt_factors,
                                                 v_wt_factors);
}

void write_partition_verilog_py(const char* port_prefix,
                                const char* module_suffix,
                                const char* file_name)
{
  partition_mgr_py()->writePartitionVerilog(
      file_name, port_prefix, module_suffix);
}

void read_partitioning_py(const char* file_name, const char* instance_map_file)
{
  partition_mgr_py()->readPartitioningFile(file_name, instance_map_file);
}

void write_artnet_spec_py(const char* file_name)
{
  partition_mgr_py()->writeArtNetSpec(file_name);
}

}  // namespace par

%}
