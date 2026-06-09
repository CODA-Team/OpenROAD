// SPDX-License-Identifier: BSD-3-Clause
// Copyright (c) 2022-2025, The OpenROAD Authors

%ignore drt::TritonRoute::init;

%{

#include "drt/TritonRoute.h"
#include "ord/OpenRoad.hh"
#include "utl/Logger.h"
%}

%ignore drt::TritonRoute::initGraphics;

%include <std_string.i>
%include "../../Exception-py.i"
%include "drt/TritonRoute.h"

%inline %{

namespace drt {

int detailed_route_num_drvs_py()
{
  auto* router = ord::OpenRoad::openRoad()->getTritonRoute();
  return router->getNumDRVs();
}

void detailed_route_distributed_py(const char* remote_ip,
                                   unsigned short remote_port,
                                   const char* shared_volume,
                                   unsigned int cloud_size)
{
  auto* router = ord::OpenRoad::openRoad()->getTritonRoute();
  router->setDistributed(true);
  router->setWorkerIpPort(remote_ip, remote_port);
  router->setSharedVolume(shared_volume);
  router->setCloudSize(cloud_size);
}

void detailed_route_cmd_py(const char* output_maze_file,
                           const char* output_drc_file,
                           const char* output_guide_coverage_file,
                           const char* db_process_node,
                           bool enable_via_gen,
                           int droute_end_iter,
                           const char* via_in_pin_bottom_layer,
                           const char* via_in_pin_top_layer,
                           const char* via_access_layer,
                           int or_seed,
                           double or_k,
                           int verbose,
                           bool clean_patches,
                           bool no_pa,
                           bool single_step_dr,
                           int min_access_points,
                           bool save_guide_updates,
                           const char* repair_pdn_layer_name,
                           int drc_report_iter_step)
{
  auto* router = ord::OpenRoad::openRoad()->getTritonRoute();
  const int num_threads = ord::OpenRoad::openRoad()->getThreadCount();
  router->setParams({output_maze_file,
                     output_drc_file,
                     drc_report_iter_step,
                     output_guide_coverage_file,
                     db_process_node,
                     enable_via_gen,
                     droute_end_iter,
                     via_in_pin_bottom_layer,
                     via_in_pin_top_layer,
                     via_access_layer,
                     or_seed,
                     or_k,
                     verbose,
                     clean_patches,
                     !no_pa,
                     single_step_dr,
                     min_access_points,
                     save_guide_updates,
                     repair_pdn_layer_name,
                     num_threads});
  router->main();
  router->setDistributed(false);
}

void pin_access_cmd_py(const char* db_process_node,
                       const char* via_access_layer,
                       int verbose,
                       int min_access_points,
                       const char* via_in_pin_bottom_layer,
                       const char* via_in_pin_top_layer)
{
  auto* router = ord::OpenRoad::openRoad()->getTritonRoute();
  drt::ParamStruct params;
  params.dbProcessNode = db_process_node;
  params.verbose = verbose;
  params.viaAccessLayer = via_access_layer;
  params.minAccessPoints = min_access_points;
  params.viaInPinBottomLayer = via_in_pin_bottom_layer;
  params.viaInPinTopLayer = via_in_pin_top_layer;
  params.num_threads = ord::OpenRoad::openRoad()->getThreadCount();
  router->setParams(params);
  router->pinAccess();
  router->setDistributed(false);
}

}  // namespace drt

%}
