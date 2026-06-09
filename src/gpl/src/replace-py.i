// SPDX-License-Identifier: BSD-3-Clause
// Copyright (c) 2022-2025, The OpenROAD Authors

#ifdef BAZEL
%module(package="src.gpl") gpl
#else
%module gpl
#endif

%{
#include "gpl/Replace.h"
#include "odb/db.h"
#include "ord/OpenRoad.hh"
#include <string>
#include <vector>

namespace ord {
gpl::Replace*
getReplace();

}

using ord::getReplace;
using gpl::Replace;

%}

%include "typemaps.i"
%include "std_string.i"
%include "std_vector.i"
%include "../../Exception-py.i"
%include "gpl/Replace.h"

namespace std {
#ifndef SWIG_VECTOR_INT
#define SWIG_VECTOR_INT
    %template(IntVector) vector<int>;
#endif
#ifndef SWIG_VECTOR_STRING
#define SWIG_VECTOR_STRING
    %template(StringVector) vector<string>;
#endif
}

%inline %{

namespace gpl {

int placement_cluster_names_py(const std::vector<std::string>& inst_names)
{
  auto* block = ord::OpenRoad::openRoad()->getDb()->getChip()->getBlock();
  Cluster cluster;
  for (const std::string& inst_name : inst_names) {
    odb::dbInst* inst = block->findInst(inst_name.c_str());
    if (inst != nullptr) {
      cluster.push_back(inst);
    }
  }
  getReplace()->addPlacementCluster(cluster);
  return cluster.size();
}

void set_debug_py(int pause_iterations,
                  int update_iterations,
                  bool draw_bins,
                  bool initial,
                  const char* inst_name,
                  int start_iter,
                  int start_rudy,
                  int rudy_stride,
                  bool generate_images,
                  const char* images_path)
{
  odb::dbInst* inst = nullptr;
  if (inst_name != nullptr && *inst_name != '\0') {
    auto* block = ord::OpenRoad::openRoad()->getDb()->getChip()->getBlock();
    inst = block->findInst(inst_name);
  }

  std::string resolved_path = (images_path != nullptr && *images_path != '\0')
                                  ? images_path
                                  : "REPORTS_DIR";
  getReplace()->setDebug(pause_iterations,
                         update_iterations,
                         draw_bins,
                         initial,
                         inst,
                         start_iter,
                         start_rudy,
                         rudy_stride,
                         generate_images,
                         resolved_path);
}

}  // namespace gpl

%}
