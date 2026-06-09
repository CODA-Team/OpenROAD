// SPDX-License-Identifier: BSD-3-Clause
// Copyright (c) 2021-2025, The OpenROAD Authors

%include <std_string.i>
%include <std_vector.i>
%include <std_pair.i>
%include <stdint.i>

%{

#include <algorithm>
#include <cctype>
#include <cmath>
#include <cstdlib>
#include <cstring>
#include <fstream>
#include <iomanip>
#include <map>
#include <optional>
#include <utility>
#include <set>
#include <sstream>

#include "db_sta/dbSta.hh"
#include "odb/db.h"
#include "db_sta/dbNetwork.hh"
#include "db_sta/IpChecker.hh"
#include "dft/Dft.hh"
#include "dft/src/config/DftConfig.hh"
#include "dft/src/config/ScanArchitectConfig.hh"
#include "dft/src/config/ScanStitchConfig.hh"
#include "drt/TritonRoute.h"
#include "dst/Distributed.h"
#include "est/EstimateParasitics.h"
#include "grt/GlobalRouter.h"
#include "ord/Tech.h"
#include "ord/Design.h"
#include "ord/Timing.h"
#include "ord/OpenRoad.hh"
#include "ifp/InitFloorplan.hh"
#include "mpl/rtl_mp.h"
#include "odb/util.h"
#include "pad/ICeWall.h"
#include "pdn/PdnGen.hh"
#include "psm/pdnsim.h"
#include "ram/ram.h"
#include "rcx/ext.h"
#include "sta/Clock.hh"
#include "sta/Delay.hh"
#include "sta/EquivCells.hh"
#include "sta/Error.hh"
#include "sta/FuncExpr.hh"
#include "sta/Graph.hh"
#include "gui/gui.h"
#include "rsz/Resizer.hh"
#include "sta/Liberty.hh"
#include "sta/MinMax.hh"
#include "sta/Mode.hh"
#include "sta/Network.hh"
#include "sta/Path.hh"
#include "sta/PathEnd.hh"
#include "sta/PatternMatch.hh"
#include "sta/Parasitics.hh"
#include "power/Power.hh"
#include "power/SaifReader.hh"
#include "power/VcdReader.hh"
#include "sta/PortDirection.hh"
#include "sta/PowerClass.hh"
#include "sta/Property.hh"
#include "sta/Report.hh"
#include "sta/Search.hh"
#include "sta/Sdc.hh"
#include "sta/Scene.hh"
#include "sta/Sta.hh"
#include "sta/TimingArc.hh"
#include "sta/TimingRole.hh"
#include "sta/Transition.hh"
#include "sta/Units.hh"
#include "sta/VerilogWriter.hh"
#include "sta/Wireload.hh"
#include "spice/WriteSpice.hh"
#include "stt/SteinerTreeBuilder.h"
#include "tap/tapcell.h"
#include "tcl.h"
#include "upf/upf.h"
#include "utl/Logger.h"
#include "web/web.h"

using odb::dbDatabase;
using odb::dbBlock;
using odb::dbTech;

// Defined by OpenRoad.i inlines
const char *
openroad_version();

const char *
openroad_git_describe();

bool
openroad_gpu_compiled();

bool 
openroad_python_compiled();

bool
openroad_gui_compiled();

odb::dbDatabase *
get_db();

odb::dbTech *
get_db_tech();

bool
db_has_tech();

odb::dbBlock *
get_db_block();

%}

%include "Exception-py.i"

%template(Corners) std::vector<sta::Scene*>;
%template(MTerms) std::vector<odb::dbMTerm*>;
%template(Masters) std::vector<odb::dbMaster*>;
%template(Strings) std::vector<std::string>;
%template(Ints) std::vector<int>;
%template(Doubles) std::vector<double>;
%template(Floats) std::vector<float>;
%template(ITerms) std::vector<odb::dbITerm*>;
%template(BTerms) std::vector<odb::dbBTerm*>;
%template(EndpointSlacks) std::vector<ord::EndpointSlack>;
%include "ord/Tech.h"
%include "ord/Design.h"

%include "ord/Timing.h"
%template(ClockInfos) std::vector<ord::ClockInfo>;
%template(TimingArcInfos) std::vector<ord::TimingArcInfo>;
%template(TimingPathInfos) std::vector<ord::TimingPathInfo>;

#ifdef BAZEL
%include "src/gpl/src/replace-py.i"
%include "src/ifp/src/InitFloorplan-py.i"
%include "src/ant/src/AntennaChecker-py.i"
%include "src/cgt/src/cgt-py.i"
%include "src/cts/src/TritonCTS-py.i"
%include "src/dpl/src/Opendp-py.i"
%include "src/drt/src/TritonRoute-py.i"
%include "src/exa/src/example-py.i"
%include "src/fin/src/finale-py.i"
%include "src/grt/src/GlobalRouter-py.i"
%include "src/par/src/partitionmgr-py.i"
%include "src/pdn/src/PdnGen-py.i"
%include "src/ppl/src/IOPlacer-py.i"
%include "src/psm/src/pdnsim-py.i"
%include "src/rcx/src/ext-py.i"
%include "src/rsz/src/Resizer-py.i"
%include "src/stt/src/SteinerTreeBuilder-py.i"
%include "src/tap/src/tapcell-py.i"
%import "src/odb/src/swig/common/odb.i"
%import "src/utl/src/Logger-py.i"
#endif

%newobject Design::getFloorplan();

const char *
openroad_version();

const char *
openroad_git_describe();

odb::dbDatabase *
get_db();

odb::dbTech *
get_db_tech();

bool
db_has_tech();

odb::dbBlock *
get_db_block();

%inline %{

namespace ord {
  void set_thread_count(int threads);
  int thread_count();
  const sta::RiseFallBoth* rise_fall_py(bool rise, bool fall);
  const sta::MinMaxAll* min_max_all_py(bool min, bool max);

  std::string get_docs_path_py()
  {
    return ord::OpenRoad::openRoad()->getDocsPath();
  }

  void set_debug_level_py(const char* tool_name, const char* group, int level)
  {
    auto* openroad = ord::OpenRoad::openRoad();
    auto* logger = openroad->getLogger();

    auto id = utl::Logger::findToolId(tool_name);
    if (id == utl::UKN) {
      logger->error(utl::ORD, 15, "Unknown tool name {}", tool_name);
    }
    if (id == utl::STA) {
      openroad->getSta()->setDebugLevel(group, level);
    }
    logger->setDebugLevel(id, group, level);
  }

  void suppress_message_py(const char* tool_name, int id)
  {
    auto* logger = ord::OpenRoad::openRoad()->getLogger();
    auto tool = utl::Logger::findToolId(tool_name);
    if (tool == utl::UKN) {
      logger->error(utl::ORD, 15, "Unknown tool name {}", tool_name);
    }
    logger->suppressMessage(tool, id);
  }

  void unsuppress_message_py(const char* tool_name, int id)
  {
    auto* logger = ord::OpenRoad::openRoad()->getLogger();
    auto tool = utl::Logger::findToolId(tool_name);
    if (tool == utl::UKN) {
      logger->error(utl::ORD, 15, "Unknown tool name {}", tool_name);
    }
    logger->unsuppressMessage(tool, id);
  }

  dft::ScanArchitectConfig::ClockMixing dft_clock_mixing_py(
      const char* clock_mixing)
  {
    auto* logger = ord::OpenRoad::openRoad()->getLogger();
    std::string value = clock_mixing != nullptr ? clock_mixing : "";
    std::transform(value.begin(), value.end(), value.begin(), [](unsigned char c) {
      return std::toupper(c);
    });
    if (value == "NO_MIX") {
      return dft::ScanArchitectConfig::ClockMixing::NoMix;
    }
    if (value == "CLOCK_MIX") {
      return dft::ScanArchitectConfig::ClockMixing::ClockMix;
    }
    logger->error(
        utl::DFT, 14, "-clock_mixing must be one of NO_MIX or CLOCK_MIX.");
    return dft::ScanArchitectConfig::ClockMixing::NoMix;
  }

  void report_dft_plan_py(bool verbose)
  {
    ord::OpenRoad::openRoad()->getDft()->reportDftPlan(verbose);
  }

  void scan_replace_py()
  {
    ord::OpenRoad::openRoad()->getDft()->scanReplace();
  }

  void execute_dft_plan_py()
  {
    ord::OpenRoad::openRoad()->getDft()->executeDftPlan();
  }

  void report_dft_config_py()
  {
    ord::OpenRoad::openRoad()->getDft()->reportDftConfig();
  }

  void scan_opt_py()
  {
    ord::OpenRoad::openRoad()->getDft()->scanOpt();
  }

  void run_worker_py(const char* host, unsigned short port, bool interactive)
  {
    auto* distributed = ord::OpenRoad::openRoad()->getDistributed();
    distributed->runWorker(host, port, interactive);
  }

  void run_load_balancer_py(const char* host,
                            unsigned short port,
                            const char* workers_domain)
  {
    auto* distributed = ord::OpenRoad::openRoad()->getDistributed();
    distributed->runLoadBalancer(host, port, workers_domain);
  }

  void add_worker_address_py(const char* host, unsigned short port)
  {
    auto* distributed = ord::OpenRoad::openRoad()->getDistributed();
    distributed->addWorkerAddress(host, port);
  }

  int pad_microns_to_dbu_py(double value)
  {
    auto* openroad = ord::OpenRoad::openRoad();
    auto* db = openroad->getDb();
    if (db == nullptr) {
      openroad->getLogger()->error(utl::PAD, 3, "No database loaded");
    }
    return std::lround(value * db->getDbuPerMicron());
  }

  odb::dbMaster* pad_find_master_py(const char* name)
  {
    auto* openroad = ord::OpenRoad::openRoad();
    odb::dbMaster* master = openroad->getDb()->findMaster(name);
    if (master == nullptr) {
      openroad->getLogger()->error(
          utl::PAD, 101, "Unable to find master: {}", name);
    }
    return master;
  }

  odb::dbSite* pad_find_site_py(const char* name)
  {
    auto* openroad = ord::OpenRoad::openRoad();
    for (odb::dbLib* lib : openroad->getDb()->getLibs()) {
      odb::dbSite* site = lib->findSite(name);
      if (site != nullptr) {
        return site;
      }
    }
    openroad->getLogger()->error(
        utl::PAD, 100, "Unable to find site: {}", name);
    return nullptr;
  }

  odb::dbInst* pad_find_instance_py(const char* name)
  {
    auto* openroad = ord::OpenRoad::openRoad();
    odb::dbInst* inst = get_db_block()->findInst(name);
    if (inst == nullptr) {
      openroad->getLogger()->error(
          utl::PAD, 102, "Unable to find instance: {}", name);
    }
    return inst;
  }

  odb::dbNet* pad_find_net_py(const char* name)
  {
    auto* openroad = ord::OpenRoad::openRoad();
    odb::dbNet* net = get_db_block()->findNet(name);
    if (net == nullptr) {
      openroad->getLogger()->error(
          utl::PAD, 103, "Unable to find net: {}", name);
    }
    return net;
  }

  odb::dbITerm* pad_find_terminal_py(const char* name)
  {
    if (name == nullptr || std::strlen(name) == 0) {
      return nullptr;
    }
    auto* openroad = ord::OpenRoad::openRoad();
    odb::dbITerm* iterm = get_db_block()->findITerm(name);
    if (iterm == nullptr) {
      openroad->getLogger()->error(utl::PAD, 113, "Unable to find {}", name);
    }
    return iterm;
  }

  odb::dbRow* pad_find_row_py(const char* name)
  {
    auto* openroad = ord::OpenRoad::openRoad();
    odb::dbRow* row = openroad->getICeWall()->findRow(name);
    if (row == nullptr) {
      openroad->getLogger()->error(
          utl::PAD, 106, "Unable to find row: {}", name);
    }
    return row;
  }

  pad::PlacementStrategy pad_placement_strategy_py(const char* mode)
  {
    std::string value = mode != nullptr ? mode : "default";
    std::transform(value.begin(), value.end(), value.begin(), [](unsigned char c) {
      return std::tolower(c);
    });
    if (value == "bump_aligned") {
      return pad::PlacementStrategy::BUMP_ALIGNED;
    }
    if (value == "uniform") {
      return pad::PlacementStrategy::UNIFORM;
    }
    if (value == "linear") {
      return pad::PlacementStrategy::LINEAR;
    }
    if (value == "placer") {
      return pad::PlacementStrategy::PLACER;
    }
    return pad::PlacementStrategy::DEFAULT;
  }

  void make_io_bump_array_py(const char* master_name,
                             double x,
                             double y,
                             int rows,
                             int columns,
                             double xpitch,
                             double ypitch,
                             const char* prefix)
  {
    ord::OpenRoad::openRoad()->getICeWall()->makeBumpArray(
        pad_find_master_py(master_name),
        odb::Point(pad_microns_to_dbu_py(x), pad_microns_to_dbu_py(y)),
        rows,
        columns,
        pad_microns_to_dbu_py(xpitch),
        pad_microns_to_dbu_py(ypitch),
        prefix != nullptr ? prefix : "BUMP_");
  }

  void remove_io_bump_array_py(const char* master_name)
  {
    ord::OpenRoad::openRoad()->getICeWall()->removeBumpArray(
        pad_find_master_py(master_name));
  }

  void remove_io_bump_py(const char* inst_name)
  {
    ord::OpenRoad::openRoad()->getICeWall()->removeBump(
        pad_find_instance_py(inst_name));
  }

  void assign_io_bump_py(const char* inst_name,
                         const char* net_name,
                         const char* terminal_name,
                         bool dont_route)
  {
    ord::OpenRoad::openRoad()->getICeWall()->assignBump(
        pad_find_instance_py(inst_name),
        pad_find_net_py(net_name),
        pad_find_terminal_py(terminal_name),
        dont_route);
  }

  void make_io_sites_py(const char* horizontal_site,
                        const char* vertical_site,
                        const char* corner_site,
                        double offset,
                        const char* rotation_horizontal,
                        const char* rotation_vertical,
                        const char* rotation_corner,
                        int ring_index)
  {
    const int offset_dbu = pad_microns_to_dbu_py(offset);
    ord::OpenRoad::openRoad()->getICeWall()->makeIORow(
        pad_find_site_py(horizontal_site),
        pad_find_site_py(vertical_site),
        pad_find_site_py(corner_site),
        offset_dbu,
        offset_dbu,
        offset_dbu,
        offset_dbu,
        odb::dbOrientType(rotation_horizontal),
        odb::dbOrientType(rotation_vertical),
        odb::dbOrientType(rotation_corner),
        ring_index);
  }

  void remove_io_rows_py()
  {
    ord::OpenRoad::openRoad()->getICeWall()->removeIORows();
  }

  void place_corners_py(const char* master_name, int ring_index)
  {
    ord::OpenRoad::openRoad()->getICeWall()->placeCorner(
        pad_find_master_py(master_name), ring_index);
  }

  void place_pad_py(bool has_master,
                    const char* master_name,
                    const char* name,
                    const char* row_name,
                    double location,
                    bool mirror)
  {
    odb::dbMaster* master
        = has_master ? pad_find_master_py(master_name) : nullptr;
    ord::OpenRoad::openRoad()->getICeWall()->placePad(
        master,
        name != nullptr ? name : "",
        pad_find_row_py(row_name),
        pad_microns_to_dbu_py(location),
        mirror);
  }

  void place_pads_py(const std::vector<std::string>& inst_names,
                     const char* row_name,
                     const char* mode)
  {
    std::vector<odb::dbInst*> insts;
    for (const std::string& inst_name : inst_names) {
      insts.push_back(pad_find_instance_py(inst_name.c_str()));
    }
    ord::OpenRoad::openRoad()->getICeWall()->placePads(
        insts, pad_find_row_py(row_name), pad_placement_strategy_py(mode));
  }

  void place_io_fill_py(const std::vector<std::string>& master_names,
                        const char* row_name,
                        const std::vector<std::string>& overlap_master_names)
  {
    std::vector<odb::dbMaster*> masters;
    for (const std::string& master_name : master_names) {
      masters.push_back(pad_find_master_py(master_name.c_str()));
    }
    std::vector<odb::dbMaster*> overlap_masters;
    for (const std::string& master_name : overlap_master_names) {
      overlap_masters.push_back(pad_find_master_py(master_name.c_str()));
    }
    ord::OpenRoad::openRoad()->getICeWall()->placeFiller(
        masters, pad_find_row_py(row_name), overlap_masters);
  }

  void place_bondpad_py(const char* master_name,
                        const std::vector<std::string>& inst_names,
                        const char* rotation,
                        double x_offset,
                        double y_offset)
  {
    std::vector<odb::dbInst*> insts;
    for (const std::string& inst_name : inst_names) {
      insts.push_back(pad_find_instance_py(inst_name.c_str()));
    }
    ord::OpenRoad::openRoad()->getICeWall()->placeBondPads(
        pad_find_master_py(master_name),
        insts,
        odb::dbOrientType(rotation != nullptr ? rotation : "R0"),
        odb::Point(pad_microns_to_dbu_py(x_offset),
                   pad_microns_to_dbu_py(y_offset)));
  }

  odb::dbITerm* pad_find_iterm_from_pin_name_py(const std::string& pin_name)
  {
    auto* openroad = ord::OpenRoad::openRoad();
    auto* block = get_db_block();
    odb::dbITerm* iterm = block->findITerm(pin_name.c_str());
    if (iterm != nullptr) {
      return iterm;
    }
    auto* network = openroad->getSta()->getDbNetwork();
    sta::Pin* pin = network->findPin(pin_name);
    if (pin != nullptr) {
      odb::dbBTerm* bterm = nullptr;
      odb::dbModITerm* mod_iterm = nullptr;
      network->staToDb(pin, iterm, bterm, mod_iterm);
      if (iterm != nullptr) {
        return iterm;
      }
    }
    openroad->getLogger()->error(
        utl::PAD, 102, "Unable to find instance terminal: {}", pin_name);
    return nullptr;
  }

  void place_io_terminals_py(const std::vector<std::string>& pin_names,
                             bool allow_non_top_layer)
  {
    std::vector<odb::dbITerm*> iterms;
    for (const std::string& pin_name : pin_names) {
      iterms.push_back(pad_find_iterm_from_pin_name_py(pin_name));
    }
    ord::OpenRoad::openRoad()->getICeWall()->placeTerminals(
        iterms, allow_non_top_layer);
  }

  odb::dbTechLayer* pad_find_layer_py(const char* layer_name)
  {
    auto* openroad = ord::OpenRoad::openRoad();
    odb::dbTechLayer* layer = openroad->getDb()->getTech()->findLayer(layer_name);
    if (layer == nullptr) {
      openroad->getLogger()->error(
          utl::PAD, 105, "Unable to find layer: {}", layer_name);
    }
    return layer;
  }

  odb::dbTechVia* pad_find_tech_via_py(const char* via_name, int error_id)
  {
    if (via_name == nullptr || std::strlen(via_name) == 0) {
      return nullptr;
    }
    auto* openroad = ord::OpenRoad::openRoad();
    odb::dbTechVia* via = openroad->getDb()->getTech()->findVia(via_name);
    if (via == nullptr) {
      openroad->getLogger()->error(
          utl::PAD, error_id, "Unable to find techvia: {}", via_name);
    }
    return via;
  }

  void rdl_route_py(const std::vector<std::string>& net_or_port_names,
                    const char* layer_name,
                    const char* bump_via_name,
                    const char* pad_via_name,
                    double width,
                    double spacing,
                    bool allow45,
                    float turn_penalty,
                    int max_iterations)
  {
    auto* openroad = ord::OpenRoad::openRoad();
    auto* block = get_db_block();
    std::vector<odb::dbNet*> nets;
    for (const std::string& name : net_or_port_names) {
      odb::dbNet* net = block->findNet(name.c_str());
      if (net == nullptr) {
        odb::dbBTerm* bterm = block->findBTerm(name.c_str());
        if (bterm != nullptr) {
          net = bterm->getNet();
        }
      }
      if (net != nullptr) {
        nets.push_back(net);
      }
    }
    if (nets.empty()) {
      openroad->getLogger()->error(utl::PAD, 42, "No nets found to route");
    }
    openroad->getICeWall()->routeRDL(pad_find_layer_py(layer_name),
                                     pad_find_tech_via_py(bump_via_name, 107),
                                     pad_find_tech_via_py(pad_via_name, 108),
                                     nets,
                                     pad_microns_to_dbu_py(width),
                                     pad_microns_to_dbu_py(spacing),
                                     allow45,
                                     turn_penalty,
                                     max_iterations);
  }

  void connect_by_abutment_py()
  {
    ord::OpenRoad::openRoad()->getICeWall()->connectByAbutment();
  }

  void make_fake_io_site_py(const char* name, double width, double height)
  {
    ord::OpenRoad::openRoad()->getICeWall()->makeFakeSite(
        name != nullptr ? name : "",
        pad_microns_to_dbu_py(width),
        pad_microns_to_dbu_py(height));
  }

  odb::dbBlock* upf_block_py()
  {
    auto* openroad = ord::OpenRoad::openRoad();
    auto* db = openroad->getDb();
    odb::dbChip* chip = db->getChip();
    if (chip == nullptr) {
      openroad->getLogger()->error(utl::UPF, 33, "No Chip exists");
    }
    odb::dbBlock* block = chip->getBlock();
    if (block == nullptr) {
      openroad->getLogger()->error(utl::UPF, 34, "No block exists");
    }
    return block;
  }

  void upf_write_upf_py(const char* file)
  {
    upf::write_upf(ord::OpenRoad::openRoad()->getLogger(), upf_block_py(), file);
  }

  void upf_create_power_domain_py(const char* name)
  {
    upf::create_power_domain(
        ord::OpenRoad::openRoad()->getLogger(), upf_block_py(), name);
  }

  void upf_update_power_domain_py(const char* name, const char* element)
  {
    upf::update_power_domain(
        ord::OpenRoad::openRoad()->getLogger(), upf_block_py(), name, element);
  }

  void upf_create_logic_port_py(const char* name, const char* direction)
  {
    upf::create_logic_port(
        ord::OpenRoad::openRoad()->getLogger(), upf_block_py(), name, direction);
  }

  void upf_create_power_switch_py(const char* name, const char* domain)
  {
    upf::create_power_switch(
        ord::OpenRoad::openRoad()->getLogger(), upf_block_py(), name, domain);
  }

  void upf_update_power_switch_control_py(const char* name,
                                          const char* port,
                                          const char* net)
  {
    upf::update_power_switch_control(
        ord::OpenRoad::openRoad()->getLogger(), upf_block_py(), name, port, net);
  }

  void upf_update_power_switch_ack_py(const char* name,
                                      const char* port,
                                      const char* net,
                                      const char* boolean)
  {
    upf::update_power_switch_acknowledge(
        ord::OpenRoad::openRoad()->getLogger(),
        upf_block_py(),
        name,
        port,
        net,
        boolean);
  }

  void upf_update_power_switch_on_py(const char* name,
                                     const char* state,
                                     const char* port,
                                     const char* boolean)
  {
    upf::update_power_switch_on(
        ord::OpenRoad::openRoad()->getLogger(),
        upf_block_py(),
        name,
        state,
        port,
        boolean);
  }

  void upf_update_power_switch_input_py(const char* name,
                                        const char* port,
                                        const char* net)
  {
    upf::update_power_switch_input(
        ord::OpenRoad::openRoad()->getLogger(), upf_block_py(), name, port, net);
  }

  void upf_update_power_switch_output_py(const char* name,
                                         const char* port,
                                         const char* net)
  {
    upf::update_power_switch_output(
        ord::OpenRoad::openRoad()->getLogger(), upf_block_py(), name, port, net);
  }

  void upf_set_isolation_py(const char* name,
                            const char* domain,
                            bool update,
                            const char* applies_to,
                            const char* clamp_value,
                            const char* isolation_signal,
                            const char* isolation_sense,
                            const char* location)
  {
    upf::set_isolation(ord::OpenRoad::openRoad()->getLogger(),
                       upf_block_py(),
                       name,
                       domain,
                       update,
                       applies_to,
                       clamp_value,
                       isolation_signal,
                       isolation_sense,
                       location);
  }

  void upf_use_interface_cell_py(const char* domain,
                                 const char* strategy,
                                 const char* lib_cell)
  {
    upf::use_interface_cell(
        ord::OpenRoad::openRoad()->getLogger(), upf_block_py(), domain, strategy, lib_cell);
  }

  void upf_set_domain_area_py(const char* domain,
                              double lx,
                              double ly,
                              double ux,
                              double uy)
  {
    auto* block = upf_block_py();
    odb::Rect area(block->micronsToDbu(lx),
                   block->micronsToDbu(ly),
                   block->micronsToDbu(ux),
                   block->micronsToDbu(uy));
    upf::set_domain_area(
        ord::OpenRoad::openRoad()->getLogger(), block, domain, area);
  }

  odb::dbMaster* upf_find_master_py(const char* cell)
  {
    auto* openroad = ord::OpenRoad::openRoad();
    odb::dbMaster* master = openroad->getDb()->findMaster(cell);
    if (master == nullptr) {
      openroad->getLogger()->error(utl::UPF, 43, "Cannot find master {}", cell);
    }
    return master;
  }

  void upf_set_power_switch_cell_py(const char* name, const char* cell)
  {
    upf::update_power_switch_cell(ord::OpenRoad::openRoad()->getLogger(),
                                  upf_block_py(),
                                  name,
                                  upf_find_master_py(cell));
  }

  void upf_set_power_switch_port_map_py(const char* name,
                                        const char* model_port,
                                        const char* switch_port)
  {
    upf::update_power_switch_port_map(ord::OpenRoad::openRoad()->getLogger(),
                                      upf_block_py(),
                                      name,
                                      model_port,
                                      switch_port);
  }

  bool upf_create_or_update_level_shifter_py(
      const char* name,
      const char* domain,
      const char* source,
      const char* sink,
      const char* use_functional_equivalence,
      const char* applies_to,
      const char* applies_to_boundary,
      const char* rule,
      const char* threshold,
      const char* no_shift,
      const char* force_shift,
      const char* location,
      const char* input_supply,
      const char* output_supply,
      const char* internal_supply,
      const char* name_prefix,
      const char* name_suffix,
      bool update)
  {
    return upf::create_or_update_level_shifter(
        ord::OpenRoad::openRoad()->getLogger(),
        upf_block_py(),
        name,
        domain,
        source,
        sink,
        use_functional_equivalence,
        applies_to,
        applies_to_boundary,
        rule,
        threshold,
        no_shift,
        force_shift,
        location,
        input_supply,
        output_supply,
        internal_supply,
        name_prefix,
        name_suffix,
        update);
  }

  void upf_add_level_shifter_element_py(const char* level_shifter_name,
                                        const char* element)
  {
    upf::add_level_shifter_element(ord::OpenRoad::openRoad()->getLogger(),
                                   upf_block_py(),
                                   level_shifter_name,
                                   element);
  }

  void upf_exclude_level_shifter_element_py(const char* level_shifter_name,
                                            const char* exclude_element)
  {
    upf::exclude_level_shifter_element(ord::OpenRoad::openRoad()->getLogger(),
                                       upf_block_py(),
                                       level_shifter_name,
                                       exclude_element);
  }

  void upf_handle_level_shifter_instance_py(const char* level_shifter_name,
                                            const char* instance_name,
                                            const char* port_name)
  {
    upf::handle_level_shifter_instance(ord::OpenRoad::openRoad()->getLogger(),
                                       upf_block_py(),
                                       level_shifter_name,
                                       instance_name,
                                       port_name);
  }

  void upf_set_domain_voltage_py(const char* domain, float voltage)
  {
    upf::set_domain_voltage(
        ord::OpenRoad::openRoad()->getLogger(), upf_block_py(), domain, voltage);
  }

  void upf_set_level_shifter_cell_py(const char* shifter,
                                     const char* cell,
                                     const char* input,
                                     const char* output)
  {
    upf::set_level_shifter_cell(ord::OpenRoad::openRoad()->getLogger(),
                                upf_block_py(),
                                shifter,
                                cell,
                                input,
                                output);
  }

  void set_dft_config_py(bool has_max_length,
                         int max_length,
                         bool has_max_chains,
                         int max_chains,
                         const char* clock_mixing,
                         const char* scan_enable_name_pattern,
                         const char* scan_in_name_pattern,
                         const char* scan_out_name_pattern)
  {
    dft::Dft* dft = ord::OpenRoad::openRoad()->getDft();
    dft::DftConfig* config = dft->getMutableDftConfig();
    dft::ScanArchitectConfig* architect_config
        = config->getMutableScanArchitectConfig();
    dft::ScanStitchConfig* stitch_config
        = config->getMutableScanStitchConfig();

    if (has_max_length) {
      architect_config->setMaxLength(max_length);
    }
    if (has_max_chains) {
      architect_config->setMaxChains(max_chains);
    }
    if (clock_mixing != nullptr && std::strlen(clock_mixing) > 0) {
      architect_config->setClockMixing(dft_clock_mixing_py(clock_mixing));
    }
    if (scan_enable_name_pattern != nullptr
        && std::strlen(scan_enable_name_pattern) > 0) {
      stitch_config->setEnableNamePattern(scan_enable_name_pattern);
    }
    if (scan_in_name_pattern != nullptr
        && std::strlen(scan_in_name_pattern) > 0) {
      stitch_config->setInNamePattern(scan_in_name_pattern);
    }
    if (scan_out_name_pattern != nullptr
        && std::strlen(scan_out_name_pattern) > 0) {
      stitch_config->setOutNamePattern(scan_out_name_pattern);
    }
  }

  odb::dbMaster* find_ram_master_py(odb::dbDatabase* db,
                                    const char* master_name,
                                    int error_id,
                                    const char* description)
  {
    if (master_name == nullptr || std::strlen(master_name) == 0) {
      return nullptr;
    }
    odb::dbMaster* master = db->findMaster(master_name);
    if (master == nullptr) {
      ord::OpenRoad::openRoad()->getLogger()->error(
          utl::RAM, error_id, "{} {} can't be found", description, master_name);
    }
    return master;
  }

  void generate_ram_netlist_py(int mask_size,
                               int word_size,
                               int num_words,
                               int column_mux_ratio,
                               const char* storage_cell_name,
                               const char* tristate_cell_name,
                               const char* inv_cell_name,
                               int read_ports,
                               const char* tapcell_name,
                               int max_tap_dist,
                               const char* behavioral_verilog_filename)
  {
    auto* openroad = ord::OpenRoad::openRoad();
    auto* db = openroad->getDb();
    auto* ram_gen = openroad->getRamGen();

    odb::dbMaster* storage_cell = find_ram_master_py(
        db, storage_cell_name, 4, "Storage cell");
    odb::dbMaster* tristate_cell = find_ram_master_py(
        db, tristate_cell_name, 7, "Tristate cell");
    odb::dbMaster* inv_cell
        = find_ram_master_py(db, inv_cell_name, 8, "Inv cell");
    odb::dbMaster* tapcell
        = find_ram_master_py(db, tapcell_name, 19, "Tapcell");

    if (behavioral_verilog_filename != nullptr
        && std::strlen(behavioral_verilog_filename) > 0) {
      ram_gen->setBehavioralVerilogFilename(behavioral_verilog_filename);
    }

    ram_gen->generate(mask_size,
                      word_size,
                      num_words,
                      column_mux_ratio,
                      read_ports,
                      storage_cell,
                      tristate_cell,
                      inv_cell,
                      tapcell,
                      max_tap_dist);
  }

  void design_created_py()
  {
    ord::OpenRoad::openRoad()->designCreated();
  }

  void ram_pdngen_py(const char* power_pin,
                     const char* ground_pin,
                     const char* route_name,
                     int route_width,
                     const char* ver_name,
                     int ver_width,
                     int ver_pitch,
                     const char* hor_name,
                     int hor_width,
                     int hor_pitch)
  {
    ord::OpenRoad::openRoad()->getRamGen()->ramPdngen(power_pin,
                                                       ground_pin,
                                                       route_name,
                                                       route_width,
                                                       ver_name,
                                                       ver_width,
                                                       ver_pitch,
                                                       hor_name,
                                                       hor_width,
                                                       hor_pitch);
  }

  void ram_pinplacer_py(const char* ver_name, const char* hor_name)
  {
    ord::OpenRoad::openRoad()->getRamGen()->ramPinplacer(ver_name, hor_name);
  }

  void ram_filler_py(const std::vector<std::string>& filler_cells)
  {
    ord::OpenRoad::openRoad()->getRamGen()->ramFiller(filler_cells);
  }

  void ram_routing_py()
  {
    auto* openroad = ord::OpenRoad::openRoad();
    openroad->getRamGen()->ramRouting(openroad->getThreadCount());
  }

  odb::dbTechLayer* find_pdn_layer_py(odb::dbTech* tech,
                                      const std::string& layer_name)
  {
    odb::dbTechLayer* layer = tech->findLayer(layer_name.c_str());
    if (layer == nullptr) {
      ord::OpenRoad::openRoad()->getLogger()->error(
          utl::PDN, 1023, "Unable to find {} layer.", layer_name);
    }
    return layer;
  }

  void add_sroute_connect_py(const char* net,
                             const char* outer_net,
                             const char* layer0_name,
                             const char* layer1_name,
                             int cut_pitch_x,
                             int cut_pitch_y,
                             const std::vector<std::string>& fixed_vias,
                             int max_rows,
                             int max_columns,
                             const std::vector<std::string>& ongrid_names,
                             const std::vector<int>& metalwidths,
                             const std::vector<int>& metalspaces,
                             const std::vector<std::string>& inst_names)
  {
    auto* openroad = ord::OpenRoad::openRoad();
    auto* db = openroad->getDb();
    auto* tech = db->getTech();
    auto* block = get_db_block();
    auto* pdngen = openroad->getPdnGen();

    std::vector<odb::dbTechViaGenerateRule*> fixed_generate_vias;
    std::vector<odb::dbTechVia*> fixed_tech_vias;
    for (const std::string& via_name : fixed_vias) {
      odb::dbTechVia* tech_via = tech->findVia(via_name.c_str());
      odb::dbTechViaGenerateRule* generate_via
          = tech->findViaGenerateRule(via_name.c_str());
      if (tech_via != nullptr) {
        fixed_tech_vias.push_back(tech_via);
      }
      if (generate_via != nullptr) {
        fixed_generate_vias.push_back(generate_via);
      }
    }

    std::vector<odb::dbTechLayer*> ongrid;
    for (const std::string& layer_name : ongrid_names) {
      ongrid.push_back(find_pdn_layer_py(tech, layer_name));
    }

    std::vector<odb::dbInst*> insts;
    if (block != nullptr) {
      for (const std::string& inst_name : inst_names) {
        odb::dbInst* inst = block->findInst(inst_name.c_str());
        if (inst != nullptr) {
          insts.push_back(inst);
        }
      }
    }

    pdngen->createSrouteWires(net,
                              outer_net,
                              find_pdn_layer_py(tech, layer0_name),
                              find_pdn_layer_py(tech, layer1_name),
                              cut_pitch_x,
                              cut_pitch_y,
                              fixed_generate_vias,
                              fixed_tech_vias,
                              max_rows,
                              max_columns,
                              ongrid,
                              metalwidths,
                              metalspaces,
                              insts);
  }

  void place_inst_py(const char* inst_name,
                     double x_microns,
                     double y_microns,
                     bool use_origin,
                     const char* orientation,
                     const char* cell_name,
                     const char* status)
  {
    auto* openroad = ord::OpenRoad::openRoad();
    auto* logger = openroad->getLogger();
    dbBlock* block = get_db_block();
    if (block == nullptr) {
      logger->error(
          utl::ORD, 55, "Design must be loaded before calling place_cell.");
    }
    auto* db = openroad->getDb();
    const bool has_cell = cell_name != nullptr && std::strlen(cell_name) > 0;
    odb::dbMaster* cell_master = nullptr;
    if (has_cell) {
      cell_master = db->findMaster(cell_name);
      if (cell_master == nullptr) {
        logger->error(
            utl::ORD, 56, "Cell {} not loaded into design.", cell_name);
      }
    }

    if (inst_name == nullptr || std::strlen(inst_name) == 0) {
      logger->error(utl::ORD,
                    57,
                    "-name is a required argument to the place_cell command.");
    }

    odb::dbInst* inst = block->findInst(inst_name);
    if (inst == nullptr) {
      if (has_cell) {
        inst = odb::dbInst::create(block, cell_master, inst_name);
      } else {
        logger->error(
            utl::ORD,
            63,
            "Instance {} not in the design, -cell must be specified to create "
            "a new instance.",
            inst_name);
      }
    } else if (has_cell) {
      const char* master_name = inst->getMaster()->getConstName();
      if (std::strcmp(master_name, cell_name) != 0) {
        logger->error(utl::ORD,
                      64,
                      "Instance {} expected to be {}, but is actually {}.",
                      inst_name,
                      cell_name,
                      master_name);
      }
    }

    if (inst == nullptr) {
      logger->error(
          utl::ORD, 65, "Cannot create instance {} of {}.", inst_name, cell_name);
    }

    const int x = block->micronsToDbu(x_microns);
    const int y = block->micronsToDbu(y_microns);
    inst->setOrient(odb::dbOrientType(orientation));
    if (use_origin) {
      inst->setOrigin(x, y);
    } else {
      inst->setLocation(x, y);
    }
    inst->setPlacementStatus(odb::dbPlacementStatus(status));
  }

  odb::dbObject* find_pin_db_object_py(dbBlock* block,
                                       const char* pin_name,
                                       int error_id)
  {
    auto* logger = ord::OpenRoad::openRoad()->getLogger();
    odb::dbITerm* iterm = block->findITerm(pin_name);
    if (iterm != nullptr) {
      return static_cast<odb::dbObject*>(iterm);
    }
    odb::dbBTerm* bterm = block->findBTerm(pin_name);
    if (bterm != nullptr) {
      return static_cast<odb::dbObject*>(bterm);
    }
    logger->error(utl::GRT, error_id, "Pin {} not found.", pin_name);
    return nullptr;
  }

  float estimate_path_resistance_py(const char* pin1_name,
                                    const char* pin2_name,
                                    const char* layer1_name,
                                    const char* layer2_name,
                                    bool verbose)
  {
    auto* openroad = ord::OpenRoad::openRoad();
    auto* logger = openroad->getLogger();
    dbBlock* block = get_db_block();
    if (block == nullptr) {
      logger->error(utl::GRT, 290, "Missing dbBlock.");
    }

    odb::dbObject* pin1 = find_pin_db_object_py(block, pin1_name, 291);
    odb::dbObject* pin2 = find_pin_db_object_py(block, pin2_name, 292);
    const bool has_layer1 = layer1_name != nullptr && std::strlen(layer1_name) > 0;
    const bool has_layer2 = layer2_name != nullptr && std::strlen(layer2_name) > 0;
    if (has_layer1 != has_layer2) {
      logger->error(utl::GRT,
                    288,
                    "Both or neither -layer1 and -layer2 must be provided.");
    }
    if (has_layer1) {
      odb::dbTech* tech = openroad->getDb()->getTech();
      odb::dbTechLayer* layer1 = tech != nullptr ? tech->findLayer(layer1_name)
                                                 : nullptr;
      if (layer1 == nullptr) {
        logger->error(utl::GRT, 293, "Layer {} not found.", layer1_name);
      }
      odb::dbTechLayer* layer2 = tech != nullptr ? tech->findLayer(layer2_name)
                                                 : nullptr;
      if (layer2 == nullptr) {
        logger->error(utl::GRT, 287, "Layer {} not found.", layer2_name);
      }
      return openroad->getGlobalRouter()->estimatePathResistance(
          pin1, pin2, layer1, layer2, verbose);
    }
    return openroad->getGlobalRouter()->estimatePathResistance(
        pin1, pin2, verbose);
  }

  void place_endcaps_py(odb::dbMaster* left_top_corner,
                        odb::dbMaster* right_top_corner,
                        odb::dbMaster* left_bottom_corner,
                        odb::dbMaster* right_bottom_corner,
                        odb::dbMaster* left_top_edge,
                        odb::dbMaster* right_top_edge,
                        odb::dbMaster* left_bottom_edge,
                        odb::dbMaster* right_bottom_edge,
                        const std::vector<odb::dbMaster*>& top_edge,
                        const std::vector<odb::dbMaster*>& bottom_edge,
                        odb::dbMaster* left_edge,
                        odb::dbMaster* right_edge,
                        const char* prefix)
  {
    tap::EndcapCellOptions options;
    options.left_top_corner = left_top_corner;
    options.right_top_corner = right_top_corner;
    options.left_bottom_corner = left_bottom_corner;
    options.right_bottom_corner = right_bottom_corner;
    options.left_top_edge = left_top_edge;
    options.right_top_edge = right_top_edge;
    options.left_bottom_edge = left_bottom_edge;
    options.right_bottom_edge = right_bottom_edge;
    options.top_edge = top_edge;
    options.bottom_edge = bottom_edge;
    options.left_edge = left_edge;
    options.right_edge = right_edge;
    options.prefix = prefix;
    options.tapcell_cmd = false;
    ord::OpenRoad::openRoad()->getTapcell()->placeEndcaps(options);
  }

  void define_rcx_corners_py(const char* corner_list)
  {
    ord::OpenRoad::openRoad()->getOpenRCX()->define_rcx_corners(
        corner_list != nullptr ? corner_list : "");
  }

  void get_model_corners_py(const char* ext_model_file)
  {
    rcx::Ext::get_model_corners(ext_model_file != nullptr ? ext_model_file : "",
                                ord::OpenRoad::openRoad()->getLogger());
  }

  void gen_rcx_model_py(const char* spef_file_list,
                        const char* corner_list,
                        const char* out_file,
                        const char* comment,
                        const char* version,
                        int pattern)
  {
    ord::OpenRoad::openRoad()->getOpenRCX()->gen_rcx_model(
        spef_file_list != nullptr ? spef_file_list : "",
        corner_list != nullptr ? corner_list : "",
        out_file != nullptr ? out_file : "rcx.model",
        comment != nullptr ? comment : "RCX Model File",
        version != nullptr ? version : "2.0",
        pattern);
  }

  void init_rcx_model_py(const char* corner_names, int metal_cnt)
  {
    ord::OpenRoad::openRoad()->getOpenRCX()->init_rcx_model(
        corner_names != nullptr ? corner_names : "", metal_cnt);
  }

  void read_rcx_tables_py(const char* corner,
                          const char* filename,
                          int wire,
                          bool over,
                          bool under,
                          bool over_under,
                          bool diag)
  {
    ord::OpenRoad::openRoad()->getOpenRCX()->read_rcx_tables(
        corner != nullptr ? corner : "",
        filename != nullptr ? filename : "",
        wire,
        over,
        under,
        over_under,
        diag);
  }

  void write_rcx_model_py(const char* filename)
  {
    ord::OpenRoad::openRoad()->getOpenRCX()->write_rcx_model(
        filename != nullptr ? filename : "rcx.model");
  }

  void gen_solver_patterns_py(const char* process_file,
                              const char* process_name,
                              int version,
                              int wire_cnt,
                              int len,
                              int over_dist,
                              int under_dist,
                              const char* w_list,
                              const char* s_list)
  {
    ord::OpenRoad::openRoad()->getOpenRCX()->gen_solver_patterns(
        process_file != nullptr ? process_file : "MINTYPMAX",
        process_name != nullptr ? process_name : "",
        version,
        wire_cnt,
        len,
        over_dist,
        under_dist,
        w_list != nullptr ? w_list : "",
        s_list != nullptr ? s_list : "");
  }

  void bench_wires_gen_py(const char* width,
                          const char* spacing,
                          const char* couple_width,
                          const char* couple_spacing,
                          const char* over_width,
                          const char* over_spacing,
                          const char* under_width,
                          const char* under_spacing,
                          const char* over2_width,
                          const char* over2_spacing,
                          const char* under2_width,
                          const char* under2_spacing,
                          int dbg,
                          int wire_cnt,
                          const char* mlist,
                          int len,
                          const char* offset_over,
                          const char* offset_under,
                          int under_dist,
                          int over_dist,
                          bool over,
                          bool under,
                          bool over_under,
                          int met)
  {
    PatternOptions options;
    options.width = width;
    options.spacing = spacing;
    options.couple_width = couple_width;
    options.couple_spacing = couple_spacing;
    options.over_width = over_width;
    options.over_spacing = over_spacing;
    options.under_width = under_width;
    options.under_spacing = under_spacing;
    options.over2_width = over2_width;
    options.over2_spacing = over2_spacing;
    options.under2_width = under2_width;
    options.under2_spacing = under2_spacing;
    options.dbg = dbg;
    options.wire_cnt = wire_cnt;
    options.mlist = mlist;
    options.len = len;
    options.offset_over = offset_over;
    options.offset_under = offset_under;
    options.under_dist = under_dist;
    options.over_dist = over_dist;
    options.over = over;
    options.under = under;
    options.over_under = over_under;
    options.met = met;
    ord::OpenRoad::openRoad()->getOpenRCX()->bench_wires_gen(options);
  }

  void write_abstract_lef_py(const char* filename,
                             int bloat_factor,
                             bool bloat_occupied_layers)
  {
    ord::OpenRoad::openRoad()->writeAbstractLef(
        filename, bloat_factor, bloat_occupied_layers);
  }

  void write_lef_py(const char* filename)
  {
    ord::OpenRoad::openRoad()->writeLef(filename);
  }

  void read_3dbv_py(const char* filename)
  {
    ord::OpenRoad::openRoad()->read3Dbv(filename);
  }

  void write_3dbv_py(const char* filename)
  {
    ord::OpenRoad::openRoad()->write3Dbv(filename);
  }

  void read_3dbx_py(const char* filename)
  {
    ord::OpenRoad::openRoad()->read3Dbx(filename);
  }

  void write_3dbx_py(const char* filename)
  {
    ord::OpenRoad::openRoad()->write3Dbx(filename);
  }

  void read_3dblox_bmap_py(const char* filename)
  {
    ord::OpenRoad::openRoad()->read3DBloxBMap(filename);
  }

  void check_3dblox_py()
  {
    ord::OpenRoad::openRoad()->check3DBlox();
  }

  void write_cdl_py(const char* out_filename,
                    const std::vector<std::string>& masters_filenames,
                    bool include_fillers)
  {
    std::vector<const char*> masters;
    masters.reserve(masters_filenames.size());
    for (const auto& master : masters_filenames) {
      masters.push_back(master.c_str());
    }
    ord::OpenRoad::openRoad()->writeCdl(
        out_filename, masters, include_fillers);
  }

  void write_verilog_py(const char* filename,
                        bool include_pwr_gnd,
                        const std::vector<std::string>& remove_cell_patterns)
  {
    auto* openroad = ord::OpenRoad::openRoad();
    auto* sta = openroad->getSta();
    auto* network = sta->network();
    auto* remove_cells = new sta::CellSeq;

    for (const std::string& pattern : remove_cell_patterns) {
      if (pattern.empty()) {
        continue;
      }

      sta::PatternMatch matcher(pattern);
      bool found = false;
      sta::LibraryIterator* lib_iter = network->libraryIterator();
      while (lib_iter->hasNext()) {
        sta::Library* lib = lib_iter->next();
        sta::CellSeq matches = network->findCellsMatching(lib, &matcher);
        for (sta::Cell* match : matches) {
          remove_cells->push_back(match);
          found = true;
        }
      }
      delete lib_iter;

      if (!found) {
        openroad->getLogger()->warn(
            utl::STA, 101, "object '{}' not found.", pattern);
      }
    }

    sta::writeVerilog(filename, include_pwr_gnd, remove_cells, network);
    delete remove_cells;
  }

  void report_cell_usage_py(const char* module_inst_name,
                            bool verbose,
                            const char* file_name,
                            const char* stage_name)
  {
    auto* openroad = ord::OpenRoad::openRoad();
    auto* logger = openroad->getLogger();
    odb::dbBlock* block = get_db_block();
    if (block == nullptr) {
      logger->error(utl::STA, 1001, "No design block found.");
    }

    odb::dbModule* module = block->getTopModule();
    if (module_inst_name != nullptr && std::strlen(module_inst_name) > 0) {
      odb::dbModInst* mod_inst = block->findModInst(module_inst_name);
      if (mod_inst == nullptr) {
        logger->error(utl::STA, 1002, "Unable to find {}", module_inst_name);
      }
      module = mod_inst->getMaster();
    }

    auto* sta = openroad->getSta();
    sta->ensureLinked();
    sta->reportCellUsage(module,
                         verbose,
                         file_name != nullptr ? file_name : "",
                         stage_name != nullptr ? stage_name : "");
  }

  void report_timing_histogram_py(int num_bins,
                                  const char* min_max_name,
                                  float bin_size)
  {
    auto* openroad = ord::OpenRoad::openRoad();
    auto* sta = openroad->getSta();
    sta->ensureLinked();
    const sta::MinMax* min_max
        = std::strcmp(min_max_name, "min") == 0 ? sta::MinMax::min()
                                                : sta::MinMax::max();
    sta->reportTimingHistogram(num_bins, min_max, bin_size);
  }

  void report_logic_depth_histogram_py(int num_bins,
                                       bool exclude_buffers,
                                       bool exclude_inverters)
  {
    auto* sta = ord::OpenRoad::openRoad()->getSta();
    sta->ensureLinked();
    sta->reportLogicDepthHistogram(
        num_bins, exclude_buffers, exclude_inverters);
  }

  odb::dbModule* get_hier_module_py(const char* module_name)
  {
    auto* openroad = ord::OpenRoad::openRoad();
    auto* logger = openroad->getLogger();
    odb::dbBlock* block = get_db_block();
    if (block == nullptr) {
      logger->error(utl::STA, 202, "database block cannot be found.");
    }

    odb::dbModule* module = block->findModule(module_name);
    if (module == nullptr) {
      odb::dbBlock* child_block = block->findChild(module_name);
      if (child_block != nullptr) {
        module = child_block->findModule(module_name);
      }
    }
    if (module == nullptr) {
      logger->error(utl::STA, 201, "module {} cannot be found.", module_name);
    }
    return module;
  }

  bool replace_hier_module_py(const char* instance_name,
                              const char* module_name)
  {
    auto* openroad = ord::OpenRoad::openRoad();
    auto* logger = openroad->getLogger();
    odb::dbBlock* block = get_db_block();
    if (block == nullptr) {
      logger->error(utl::STA, 202, "database block cannot be found.");
    }

    odb::dbModule* module = get_hier_module_py(module_name);
    if (module == nullptr) {
      return false;
    }
    odb::dbModInst* mod_inst = block->findModInst(instance_name);
    if (mod_inst == nullptr) {
      logger->error(utl::STA, 1003, "Unable to find {}", instance_name);
    }
    openroad->getDbNetwork()->replaceHierModule(mod_inst, module);
    return true;
  }

  void check_axioms_py()
  {
    auto* sta = ord::OpenRoad::openRoad()->getSta();
    sta->ensureLinked();
    sta->getDbNetwork()->checkAxioms();
    sta->checkSanity();
  }

  bool check_ip_py(const char* master_name,
                   bool check_all,
                   int max_polygons,
                   bool verbose)
  {
    auto* openroad = ord::OpenRoad::openRoad();
    sta::IpChecker checker(
        openroad->getDb(), openroad->getSta(), openroad->getLogger());
    checker.setMaxPolygons(max_polygons);
    checker.setVerbose(verbose);
    if (check_all) {
      return checker.checkAll();
    }
    return checker.checkMaster(master_name);
  }

  void db_layer_wire_rc_py(odb::dbTechLayer* layer,
                           double dbu_per_micron,
                           double& wire_res,
                           double& wire_cap)
  {
    const double layer_width_micron = layer->getWidth() / dbu_per_micron;
    const double res_ohm_per_sq = layer->getResistance();
    const double res_ohm_per_micron
        = layer_width_micron != 0.0 ? res_ohm_per_sq / layer_width_micron : 0.0;
    const double cap_area_pf_per_sq_micron = layer->getCapacitance();
    const double cap_edge_pf_per_micron = layer->getEdgeCapacitance();
    const double cap_pf_per_micron
        = layer_width_micron * cap_area_pf_per_sq_micron
          + cap_edge_pf_per_micron * 2;
    wire_res = res_ohm_per_micron * 1e6;
    wire_cap = cap_pf_per_micron * 1e-12 * 1e6;
  }

  double capacitance_per_distance_ui_to_sta_py(double value)
  {
    auto* openroad = ord::OpenRoad::openRoad();
    auto* logger = openroad->getLogger();
    if (!openroad->unitsInitialized()) {
      logger->error(utl::ORD,
                    13,
                    "Command units uninitialized. Use the read_liberty or "
                    "set_cmd_units command to set units.");
    }

    auto* units = openroad->getSta()->units();
    return units->capacitanceUnit()->userToSta(value)
           / units->distanceUnit()->userToSta(1.0);
  }

  void set_pdnsim_source_settings_py(int bump_dx,
                                     int bump_dy,
                                     int bump_size,
                                     int bump_interval,
                                     int track_pitch,
                                     float resistance)
  {
    psm::PDNSim::GeneratedSourceSettings settings;
    settings.bump_dx = bump_dx;
    settings.bump_dy = bump_dy;
    settings.bump_size = bump_size;
    settings.bump_interval = bump_interval;
    settings.strap_track_pitch = track_pitch;
    settings.resistance = resistance;

    ord::OpenRoad::openRoad()->getPDNSim()->setGeneratedSourceSettings(settings);
  }

  void report_layer_rc_py(const sta::Scene* corner)
  {
    auto* openroad = ord::OpenRoad::openRoad();
    auto* logger = openroad->getLogger();
    if (!openroad->unitsInitialized()) {
      logger->error(utl::ORD,
                    13,
                    "Command units uninitialized. Use the read_liberty or "
                    "set_cmd_units command to set units.");
    }

    odb::dbTech* tech = openroad->getDb()->getTech();
    if (tech == nullptr) {
      logger->error(utl::EST, 20, "No technology has been read.");
    }

    auto* sta = openroad->getSta();
    auto* units = sta->units();
    auto* estimate_parasitics = openroad->getEstimateParasitics();
    const int routing_layer_count = tech->getRoutingLayerCount();
    const double dbu_per_micron = openroad->getDb()->getDbuPerMicron();

    const std::string res_unit = units->resistanceUnit()->scaleAbbrevSuffix()
                                 + "/" + units->distanceUnit()->scaleAbbrevSuffix();
    const std::string cap_unit = units->capacitanceUnit()->scaleAbbrevSuffix()
                                 + "/" + units->distanceUnit()->scaleAbbrevSuffix();
    const double res_convert = units->resistanceUnit()->staToUser(1.0)
                               / units->distanceUnit()->staToUser(1.0);
    const double cap_convert = units->capacitanceUnit()->staToUser(1.0)
                               / units->distanceUnit()->staToUser(1.0);

    logger->report("   Layer   | Unit Resistance | Unit Capacitance ");
    logger->report("           | {:>15} | {:>16}",
                   fmt::format("({})", res_unit),
                   fmt::format("({})", cap_unit));
    logger->report("------------------------------------------------");
    for (int i = 1; i <= routing_layer_count; i++) {
      odb::dbTechLayer* layer = tech->findRoutingLayer(i);
      double layer_wire_res = 0.0;
      double layer_wire_cap = 0.0;
      if (corner == nullptr) {
        db_layer_wire_rc_py(
            layer, dbu_per_micron, layer_wire_res, layer_wire_cap);
      } else {
        estimate_parasitics->layerRC(
            layer, corner, layer_wire_res, layer_wire_cap);
      }
      logger->report("{:>10} | {:15.2e} | {:16.2e}",
                     layer->getName(),
                     layer_wire_res * res_convert,
                     layer_wire_cap * cap_convert);
    }
    logger->report("------------------------------------------------");

    const std::string via_res_unit = units->resistanceUnit()->scaleAbbrevSuffix();
    const double via_res_convert = units->resistanceUnit()->staToUser(1.0);
    logger->report("");
    logger->report("   Layer   | Via Resistance ");
    logger->report("           | {:>14} ", fmt::format("({})", via_res_unit));
    logger->report("----------------------------");
    for (int i = 1; i < routing_layer_count; i++) {
      odb::dbTechLayer* layer = tech->findRoutingLayer(i)->getUpperLayer();
      double layer_via_res = 0.0;
      if (corner == nullptr) {
        layer_via_res = layer->getResistance();
      } else {
        double unused_cap = 0.0;
        estimate_parasitics->layerRC(layer, corner, layer_via_res, unused_cap);
      }
      logger->report("{:>10} | {:14.2e} ",
                     layer->getName(),
                     layer_via_res * via_res_convert);
    }
    logger->report("----------------------------");
  }

  void save_clocktree_image_py(const char* filename,
                               const char* clock_name,
                               const char* scene,
                               int width,
                               int height)
  {
    if (clock_name == nullptr || std::strlen(clock_name) == 0) {
      ord::OpenRoad::openRoad()->getLogger()->error(
          utl::GUI, 88, "-clock is required");
    }
    gui::Gui::get()->saveClockTreeImage(clock_name,
                                        filename,
                                        scene != nullptr ? scene : "",
                                        width,
                                        height);
  }

  gui::Gui* require_gui_py(const char* command)
  {
    if (!gui::Gui::enabled() || gui::Gui::get() == nullptr) {
      ord::OpenRoad::openRoad()->getLogger()->error(
          utl::GUI, 200, "{} requires the GUI or headless viewer", command);
    }
    return gui::Gui::get();
  }

  void gui_fit_py()
  {
    require_gui_py("fit")->fit();
  }

  void gui_clear_selections_py()
  {
    require_gui_py("clear_selections")->clearSelections();
  }

  void gui_clear_highlights_py(int highlight_group)
  {
    require_gui_py("clear_highlights")->clearHighlights(highlight_group);
  }

  void gui_set_display_controls_py(const char* name,
                                   const char* display_type,
                                   const char* value)
  {
    auto* gui = require_gui_py("set_display_controls");
    auto* logger = ord::OpenRoad::openRoad()->getLogger();
    std::string type = display_type != nullptr ? display_type : "";
    std::string setting = value != nullptr ? value : "";
    std::transform(type.begin(), type.end(), type.begin(), [](char c) {
      return std::tolower(c);
    });
    if (type == "visible") {
      gui->setDisplayControlsVisible(
          name, setting == "true" || setting == "1");
    } else if (type == "selectable") {
      gui->setDisplayControlsSelectable(
          name, setting == "true" || setting == "1");
    } else if (type == "color") {
      if (setting.empty()) {
        logger->error(utl::GUI, 41, "Color is required");
      }
      gui->setDisplayControlsColor(
          name, gui::Painter::stringToColor(setting, logger));
    } else {
      logger->error(
          utl::GUI, 7, "Unknown display control type: {}", display_type);
    }
  }

  void gui_save_display_controls_py()
  {
    require_gui_py("save_display_controls")->saveDisplayControls();
  }

  void gui_restore_display_controls_py()
  {
    require_gui_py("restore_display_controls")->restoreDisplayControls();
  }

  void gui_show_widget_py(const char* name)
  {
    require_gui_py("show_widget")->showWidget(name, true);
  }

  void gui_hide_widget_py(const char* name)
  {
    require_gui_py("hide_widget")->showWidget(name, false);
  }

  void gui_select_clockviewer_clock_py(const char* clock_name, int depth)
  {
    std::optional<int> clock_depth;
    if (depth > 0) {
      clock_depth = depth;
    }
    require_gui_py("select_clockviewer_clock")
        ->selectClockviewerClock(clock_name, clock_depth);
  }

  void gui_show_worst_path_py(bool setup)
  {
    require_gui_py("show_worst_path")->showWorstTimingPath(setup);
  }

  void gui_select_marker_category_py(const char* name)
  {
    odb::dbBlock* block = get_db_block();
    if (block == nullptr) {
      return;
    }
    odb::dbMarkerCategory* category = block->findMarkerCategory(name);
    if (category != nullptr && category->getMarkerCount() > 0) {
      require_gui_py("select_marker_category")->selectMarkers(category);
    }
  }

  void gui_set_heatmap_number_py(const char* name,
                                 const char* option,
                                 double value)
  {
    require_gui_py("set_heatmap")->setHeatMapSetting(name, option, value);
  }

  void gui_set_heatmap_string_py(const char* name,
                                 const char* option,
                                 const char* value)
  {
    require_gui_py("set_heatmap")
        ->setHeatMapSetting(name, option, std::string(value != nullptr ? value : ""));
  }

  void save_histogram_image_py(const char* filename,
                               const char* mode,
                               int width,
                               int height)
  {
    gui::Gui::get()->saveHistogramImage(filename,
                                        mode != nullptr ? mode : "setup",
                                        width,
                                        height);
  }

  int gif_start_py(const char* filename)
  {
    return gui::Gui::get()->gifStart(filename);
  }

  void gif_add_py(int key,
                  double xlo,
                  double ylo,
                  double xhi,
                  double yhi,
                  int width,
                  double dbu_per_pixel,
                  int delay)
  {
    std::optional<int> gif_key;
    if (key >= 0) {
      gif_key = key;
    }
    std::optional<int> gif_delay;
    if (delay > 0) {
      gif_delay = delay;
    }
    auto* db = ord::OpenRoad::openRoad()->getDb();
    const int dbu_per_micron = db->getDbuPerMicron();
    odb::Rect area(xlo * dbu_per_micron,
                   ylo * dbu_per_micron,
                   xhi * dbu_per_micron,
                   yhi * dbu_per_micron);
    gui::Gui::get()->gifAddFrame(
        gif_key, area, width, dbu_per_pixel, gif_delay);
  }

  void gif_end_py(int key)
  {
    std::optional<int> gif_key;
    if (key >= 0) {
      gif_key = key;
    }
    gui::Gui::get()->gifEnd(gif_key);
  }

  void focus_net_py(odb::dbNet* net, bool remove)
  {
    auto* gui = gui::Gui::get();
    if (remove) {
      gui->removeFocusNet(net);
    } else {
      gui->addFocusNet(net);
    }
  }

  void clear_focus_nets_py()
  {
    gui::Gui::get()->clearFocusNets();
  }

  void display_timing_cone_clear_py()
  {
    gui::Gui::get()->timingCone(static_cast<odb::dbITerm*>(nullptr), false, false);
  }

  void display_timing_cone_py(const char* object_name, bool fanin, bool fanout)
  {
    auto* openroad = ord::OpenRoad::openRoad();
    auto* logger = openroad->getLogger();
    auto* network = openroad->getSta()->getDbNetwork();
    gui::Gui::get()->timingCone(
        static_cast<odb::dbITerm*>(nullptr), false, false);

    std::vector<sta::Pin*> pins;
    sta::Pin* pin = network->findPin(object_name);
    if (pin != nullptr) {
      pins.push_back(pin);
    } else {
      sta::Net* net = network->findNet(object_name);
      if (net != nullptr) {
        sta::NetConnectedPinIterator* pin_iter
            = network->connectedPinIterator(net);
        while (pin_iter->hasNext()) {
          sta::Pin* net_pin = const_cast<sta::Pin*>(pin_iter->next());
          if (network->isLoad(net_pin)) {
            pins.push_back(net_pin);
          }
        }
        delete pin_iter;
      }
    }
    if (pins.empty()) {
      logger->error(utl::GUI, 68, "Pin not found.");
    }
    if (pins.size() != 1) {
      logger->error(utl::GUI, 69, "Multiple pin timing cones are not supported.");
    }

    odb::dbITerm* iterm = nullptr;
    odb::dbBTerm* bterm = nullptr;
    odb::dbModITerm* mod_iterm = nullptr;
    network->staToDb(pins[0], iterm, bterm, mod_iterm);
    if (iterm != nullptr) {
      gui::Gui::get()->timingCone(iterm, fanin, fanout);
    } else {
      gui::Gui::get()->timingCone(bterm, fanin, fanout);
    }
  }

  std::string add_label_py(double x,
                           double y,
                           const char* text,
                           const char* anchor,
                           const char* color,
                           int size,
                           const char* name)
  {
    auto* logger = ord::OpenRoad::openRoad()->getLogger();
    std::optional<int> label_size;
    if (size > 0) {
      label_size = size;
    }
    std::optional<std::string> label_name;
    if (name != nullptr && std::strlen(name) > 0) {
      label_name = name;
    }
    std::optional<gui::Painter::Color> label_color;
    if (color != nullptr && std::strlen(color) > 0) {
      label_color = gui::Painter::stringToColor(color, logger);
    }
    std::optional<gui::Painter::Anchor> label_anchor;
    if (anchor != nullptr && std::strlen(anchor) > 0) {
      label_anchor = gui::Painter::stringToAnchor(anchor, logger);
    }
    auto* db = ord::OpenRoad::openRoad()->getDb();
    const int dbu_per_micron = db->getDbuPerMicron();
    return gui::Gui::get()->addLabel(x * dbu_per_micron,
                                     y * dbu_per_micron,
                                     text != nullptr ? text : "",
                                     label_color,
                                     label_size,
                                     label_anchor,
                                     label_name);
  }

  int select_py(const char* type,
                const char* name,
                const char* attribute,
                const char* value,
                bool case_sensitive,
                int highlight)
  {
    auto* logger = ord::OpenRoad::openRoad()->getLogger();
    if (type == nullptr || std::strlen(type) == 0) {
      logger->error(utl::GUI, 38, "Must specify -type.");
    }
    if (!case_sensitive && (name == nullptr || std::strlen(name) == 0)) {
      logger->warn(utl::GUI, 39, "Cannot use case insensitivity without a name.");
    }
    return gui::Gui::get()->select(type,
                                   name != nullptr ? name : "",
                                   attribute != nullptr ? attribute : "",
                                   value != nullptr ? value : "",
                                   case_sensitive,
                                   highlight);
  }

  bool rtl_macro_placer_py(int max_num_macro,
                           int min_num_macro,
                           int max_num_inst,
                           int min_num_inst,
                           float tolerance,
                           int max_num_level,
                           float coarsening_ratio,
                           int large_net_threshold,
                           bool has_halo,
                           float halo_width,
                           float halo_height,
                           float fence_lx,
                           float fence_ly,
                           float fence_ux,
                           float fence_uy,
                           float area_weight,
                           float outline_weight,
                           float wirelength_weight,
                           float guidance_weight,
                           float fence_weight,
                           float boundary_weight,
                           float notch_weight,
                           float soft_blockage_weight,
                           float target_util,
                           float min_ar,
                           const char* report_directory,
                           const char* macro_placement_file,
                           bool keep_clustering_data)
  {
    auto* openroad = ord::OpenRoad::openRoad();
    auto* block = get_db_block();
    if (block == nullptr) {
      openroad->getLogger()->error(
          utl::MPL, 1, "No block found for Macro Placement.");
    }
    if (macro_placement_file != nullptr
        && std::strlen(macro_placement_file) > 0) {
      openroad->getMacroPlacer()->setMacroPlacementFile(macro_placement_file);
    }
    if (has_halo) {
      openroad->getLogger()->warn(
          utl::MPL,
          74,
          "-halo_width/-halo_height are deprecated, use the "
          "set_macro_base_halo command instead.");
      openroad->getMacroPlacer()->setBaseHalo(block->micronsToDbu(halo_width),
                                              block->micronsToDbu(halo_height),
                                              block->micronsToDbu(halo_width),
                                              block->micronsToDbu(halo_height));
    }

    odb::Rect global_fence(block->micronsToDbu(fence_lx),
                           block->micronsToDbu(fence_ly),
                           block->micronsToDbu(fence_ux),
                           block->micronsToDbu(fence_uy));
    return openroad->getMacroPlacer()->place(openroad->getThreadCount(),
                                             max_num_macro,
                                             min_num_macro,
                                             max_num_inst,
                                             min_num_inst,
                                             tolerance,
                                             max_num_level,
                                             coarsening_ratio,
                                             large_net_threshold,
                                             global_fence,
                                             area_weight,
                                             outline_weight,
                                             wirelength_weight,
                                             guidance_weight,
                                             fence_weight,
                                             boundary_weight,
                                             notch_weight,
                                             soft_blockage_weight,
                                             target_util,
                                             min_ar,
                                             report_directory,
                                             keep_clustering_data);
  }

  void place_macro_py(odb::dbInst* macro,
                      float x_origin,
                      float y_origin,
                      const char* orientation_string,
                      bool exact,
                      bool allow_overlap)
  {
    odb::dbOrientType orientation(orientation_string);
    ord::OpenRoad::openRoad()->getMacroPlacer()->placeMacro(
        macro, x_origin, y_origin, orientation, exact, allow_overlap);
  }

  void set_macro_guidance_region_py(odb::dbInst* macro,
                                    float x1,
                                    float y1,
                                    float x2,
                                    float y2)
  {
    auto* openroad = ord::OpenRoad::openRoad();
    auto* block = get_db_block();
    odb::Rect region(block->micronsToDbu(x1),
                     block->micronsToDbu(y1),
                     block->micronsToDbu(x2),
                     block->micronsToDbu(y2));
    openroad->getMacroPlacer()->addGuidanceRegion(macro, region);
  }

  void set_macro_base_halo_py(float left,
                              float bottom,
                              float right,
                              float top)
  {
    auto* openroad = ord::OpenRoad::openRoad();
    auto* block = get_db_block();
    openroad->getMacroPlacer()->setBaseHalo(block->micronsToDbu(left),
                                            block->micronsToDbu(bottom),
                                            block->micronsToDbu(right),
                                            block->micronsToDbu(top));
  }

  void set_macro_halo_py(odb::dbInst* macro,
                         float left,
                         float bottom,
                         float right,
                         float top)
  {
    auto* openroad = ord::OpenRoad::openRoad();
    auto* block = get_db_block();
    openroad->getMacroPlacer()->setMacroHalo(macro,
                                             block->micronsToDbu(left),
                                             block->micronsToDbu(bottom),
                                             block->micronsToDbu(right),
                                             block->micronsToDbu(top));
  }

  void block_macro_channels_py()
  {
    ord::OpenRoad::openRoad()->getMacroPlacer()->blockMacroChannels();
  }

  void define_corners_py(const std::vector<std::string>& corner_names)
  {
    auto* openroad = ord::OpenRoad::openRoad();
    auto* sta = openroad->getSta();
    auto* network = sta->getDbNetwork();
    auto* logger = openroad->getLogger();
    sta::LibertyLibraryIterator* lib_iter = network->libertyLibraryIterator();
    const bool has_libs = lib_iter->hasNext();
    delete lib_iter;
    if (has_libs) {
      logger->error(utl::STA,
                    482,
                    "define_corners must be called before read_liberty.");
    }
    if (corner_names.empty()) {
      logger->error(
          utl::STA, 577, "define_corners must define at least one corner.");
    }
    sta->makeScenes(corner_names);
  }

  std::vector<std::string> get_scenes_py()
  {
    auto* sta = ord::OpenRoad::openRoad()->getSta();
    std::vector<std::string> names;
    for (sta::Scene* scene : sta->scenes()) {
      names.push_back(scene->name());
    }
    return names;
  }

  std::string define_scene_py(const std::string& name,
                              const std::string& mode_name,
                              const std::vector<std::string>& liberty_min_files,
                              const std::vector<std::string>& liberty_max_files,
                              const std::string& spef_min_file,
                              const std::string& spef_max_file)
  {
    auto* sta = ord::OpenRoad::openRoad()->getSta();
    const std::string resolved_mode
        = mode_name.empty() ? sta->cmdMode()->name() : mode_name;
    sta->makeScene(name,
                   resolved_mode,
                   liberty_min_files,
                   liberty_max_files,
                   spef_min_file,
                   spef_max_file);
    return name;
  }

  std::vector<std::string> get_modes_py(const std::string& pattern)
  {
    auto* sta = ord::OpenRoad::openRoad()->getSta();
    std::vector<std::string> names;
    for (sta::Mode* mode : sta->findModes(pattern)) {
      names.push_back(mode->name());
    }
    return names;
  }

  void set_mode_py(const std::string& mode_name)
  {
    ord::OpenRoad::openRoad()->getSta()->setCmdMode(mode_name);
  }

  void set_scene_py(const std::string& scene_name)
  {
    auto* openroad = ord::OpenRoad::openRoad();
    sta::Scene* scene = openroad->getSta()->findScene(scene_name);
    if (scene == nullptr) {
      openroad->getLogger()->error(
          utl::STA, 576, "scene '{}' not found.", scene_name);
    }
    openroad->getSta()->setCmdScene(scene);
  }

  std::string current_design_py(const std::string& design_name)
  {
    auto* openroad = ord::OpenRoad::openRoad();
    auto* sta = openroad->getSta();
    auto* network = sta->ensureLinked();
    if (design_name.empty()) {
      return network->name(network->cell(network->topInstance()));
    }
    const std::string top_name = network->name(network->cell(network->topInstance()));
    if (design_name != top_name) {
      openroad->getLogger()->warn(
          utl::STA, 347, "current_design for other than top cell not supported.");
    }
    return design_name;
  }

  ord::Design* current_design_handle_py()
  {
    auto* openroad = ord::OpenRoad::openRoad();
    Tcl_Interp* interp = openroad->tclInterp();
    if (interp == nullptr) {
      openroad->getLogger()->error(
          utl::ORD, 40, "No Tcl interpreter is available for current design.");
    }
    auto* design = static_cast<ord::Design*>(
        Tcl_GetAssocData(interp, "design", nullptr));
    if (design == nullptr) {
      openroad->getLogger()->error(
          utl::ORD, 41, "No current design is associated with the Tcl interpreter.");
    }
    return design;
  }

  std::string current_instance_py(const std::string& inst_name)
  {
    auto* openroad = ord::OpenRoad::openRoad();
    auto* sta = openroad->getSta();
    auto* network = sta->ensureLinked();
    sta::Instance* inst = nullptr;
    if (inst_name.empty()) {
      inst = network->topInstance();
    } else {
      inst = network->findInstance(inst_name);
      if (inst == nullptr) {
        openroad->getLogger()->error(
            utl::STA, 404, "instance '{}' not found.", inst_name);
      }
    }
    sta->setCurrentInstance(inst);
    return network->pathName(inst);
  }

  std::string set_hierarchy_separator_py(const std::string& separator)
  {
    static const std::string allowed = "/@^#.|";
    if (separator.size() != 1
        || allowed.find(separator[0]) == std::string::npos) {
      ord::OpenRoad::openRoad()->getLogger()->error(
          utl::STA,
          342,
          "hierarchy separator must be one of '{}'.",
          allowed);
    }
    auto* network = ord::OpenRoad::openRoad()->getSta()->ensureLinked();
    network->setPathDivider(separator[0]);
    return separator;
  }

  std::vector<std::string> all_inputs_py(bool no_clocks)
  {
    auto* sta = ord::OpenRoad::openRoad()->getSta();
    auto* network = sta->ensureLinked();
    const sta::Sdc* sdc = sta->cmdSdc();
    std::vector<std::string> names;
    for (const sta::Port* port : sdc->allInputs(no_clocks)) {
      names.push_back(network->name(port));
    }
    return names;
  }

  std::vector<std::string> all_outputs_py()
  {
    auto* sta = ord::OpenRoad::openRoad()->getSta();
    auto* network = sta->ensureLinked();
    const sta::Sdc* sdc = sta->cmdSdc();
    std::vector<std::string> names;
    for (const sta::Port* port : sdc->allOutputs()) {
      names.push_back(network->name(port));
    }
    return names;
  }

  void report_units_py()
  {
    auto* sta = ord::OpenRoad::openRoad()->getSta();
    auto* logger = ord::OpenRoad::openRoad()->getLogger();
    for (const char* unit_name : {"time",
                                  "capacitance",
                                  "resistance",
                                  "voltage",
                                  "current",
                                  "power",
                                  "distance"}) {
      sta::Unit* unit = sta->units()->find(unit_name);
      if (unit != nullptr) {
        logger->report(" {} {}", unit_name, unit->scaleSuffix());
      }
    }
  }

  float cmd_unit_scale_py(const char* unit_name)
  {
    sta::Unit* unit = ord::OpenRoad::openRoad()->getSta()->units()->find(unit_name);
    if (unit == nullptr) {
      ord::OpenRoad::openRoad()->getLogger()->error(
          utl::STA, 2207, "unknown unit '{}'.", unit_name);
    }
    return unit->scale();
  }

  void set_cmd_unit_py(const char* unit_name,
                       float scale,
                       const char* suffix,
                       bool has_digits,
                       int digits,
                       bool has_suffix,
                       const char* custom_suffix)
  {
    sta::Unit* unit = ord::OpenRoad::openRoad()->getSta()->units()->find(unit_name);
    if (unit == nullptr) {
      ord::OpenRoad::openRoad()->getLogger()->error(
          utl::STA, 2208, "unknown unit '{}'.", unit_name);
    }
    unit->setScale(scale);
    if (has_digits) {
      unit->setDigits(digits);
    }
    if (has_suffix) {
      unit->setSuffix(custom_suffix);
    } else {
      unit->setSuffix(suffix);
    }
  }

  void log_begin_py(const char* filename)
  {
    ord::OpenRoad::openRoad()->getSta()->report()->logBegin(filename);
  }

  void log_end_py()
  {
    ord::OpenRoad::openRoad()->getSta()->report()->logEnd();
  }

  void write_sdc_py(const char* filename,
                    bool map_hpins,
                    bool compatible,
                    int digits,
                    bool gzip,
                    bool no_timestamp)
  {
    if (digits <= 0) {
      ord::OpenRoad::openRoad()->getLogger()->error(
          utl::STA, 76, "-digits must be a positive integer.");
    }
    auto* sta = ord::OpenRoad::openRoad()->getSta();
    const sta::Sdc* sdc = sta->cmdSdc();
    sta->writeSdc(sdc, filename, map_hpins, compatible, digits, gzip, no_timestamp);
  }

  sta::PinSet find_port_pins_matching_py(sta::dbSta* sta,
                                         const std::string& pattern)
  {
    auto* network = sta->ensureLinked();
    sta::PatternMatch matcher(pattern, false, false, sta->tclInterp());
    sta::Instance* top_inst = network->topInstance();
    sta::Cell* top_cell = network->cell(top_inst);
    sta::PinSet pins(network);

    sta::PortSeq ports = network->findPortsMatching(top_cell, &matcher);
    for (const sta::Port* port : ports) {
      if (network->isBus(port) || network->isBundle(port)) {
        sta::PortMemberIterator* member_iter = network->memberIterator(port);
        while (member_iter->hasNext()) {
          sta::Port* member = member_iter->next();
          sta::Pin* pin = network->findPin(top_inst, member);
          if (pin != nullptr) {
            pins.insert(pin);
          }
        }
        delete member_iter;
      } else {
        sta::Pin* pin = network->findPin(top_inst, port);
        if (pin != nullptr) {
          pins.insert(pin);
        }
      }
    }

    if (!pins.empty()) {
      return pins;
    }

    sta::PinSeq pin_matches
        = network->findPinsMatching(sta->currentInstance(), &matcher);
    for (const sta::Pin* pin : pin_matches) {
      pins.insert(pin);
    }
    return pins;
  }

  sta::PinSet find_port_pins_py(sta::dbSta* sta,
                                const std::vector<std::string>& names)
  {
    auto* network = sta->ensureLinked();
    auto* logger = ord::OpenRoad::openRoad()->getLogger();
    sta::PinSet pins(network);
    for (const std::string& name : names) {
      if (name.empty()) {
        continue;
      }
      sta::PinSet matches = find_port_pins_matching_py(sta, name);
      if (matches.empty()) {
        logger->error(utl::STA, 132, "pin '{}' not found.", name);
      }
      pins.insert(matches.begin(), matches.end());
    }
    return pins;
  }

  sta::PinSeq trace_pin_targets_py(const std::vector<std::string>& objects,
                                   bool fanout)
  {
    auto* openroad = ord::OpenRoad::openRoad();
    auto* logger = openroad->getLogger();
    auto* sta = openroad->getSta();
    auto* network = sta->ensureLinked();
    sta::Cell* top_cell = network->cell(network->topInstance());
    sta::PinSet pins(network);

    for (const std::string& object : objects) {
      if (object.empty()) {
        continue;
      }

      sta::PatternMatch matcher(object, false, false, sta->tclInterp());
      sta::PortSeq ports = network->findPortsMatching(top_cell, &matcher);
      if (!ports.empty()) {
        sta::Instance* top_inst = network->topInstance();
        for (const sta::Port* port : ports) {
          if (network->isBus(port) || network->isBundle(port)) {
            sta::PortMemberIterator* member_iter
                = network->memberIterator(port);
            while (member_iter->hasNext()) {
              sta::Port* member = member_iter->next();
              sta::Pin* pin = network->findPin(top_inst, member);
              if (pin != nullptr) {
                pins.insert(pin);
              }
            }
            delete member_iter;
          } else {
            sta::Pin* pin = network->findPin(top_inst, port);
            if (pin != nullptr) {
              pins.insert(pin);
            }
          }
        }
        continue;
      }

      sta::PinSeq pin_matches
          = network->findPinsMatching(sta->currentInstance(), &matcher);
      if (!pin_matches.empty()) {
        for (const sta::Pin* pin : pin_matches) {
          pins.insert(pin);
        }
        continue;
      }

      sta::NetSeq nets = network->findNetsMatching(sta->currentInstance(),
                                                   &matcher);
      if (!nets.empty()) {
        for (const sta::Net* net : nets) {
          bool found_net_pin = false;
          sta::NetConnectedPinIterator* pin_iter
              = network->connectedPinIterator(net);
          while (pin_iter->hasNext()) {
            const sta::Pin* pin = pin_iter->next();
            if (!fanout || network->isLoad(pin)) {
              pins.insert(pin);
              found_net_pin = true;
            }
          }
          delete pin_iter;
          if (!fanout && !found_net_pin) {
            logger->warn(utl::STA,
                         541,
                         "No load pins connected to net {}.",
                         network->pathName(net));
          }
        }
        continue;
      }

      logger->warn(utl::STA, 101, "object '{}' not found.", object);
    }

    sta::PinSeq pin_seq;
    for (const sta::Pin* pin : pins) {
      pin_seq.push_back(pin);
    }
    return pin_seq;
  }

  std::vector<std::string> get_fanin_py(
      const std::vector<std::string>& to,
      bool flat,
      bool only_cells,
      bool startpoints_only,
      int inst_levels,
      int pin_levels,
      bool thru_disabled,
      bool thru_constants)
  {
    auto* sta = ord::OpenRoad::openRoad()->getSta();
    auto* network = sta->ensureLinked();
    sta::PinSeq pins = trace_pin_targets_py(to, false);
    std::vector<std::string> names;
    if (only_cells) {
      sta::InstanceSet instances = sta->findFaninInstances(&pins,
                                                           flat,
                                                           startpoints_only,
                                                           inst_levels,
                                                           pin_levels,
                                                           thru_disabled,
                                                           thru_constants,
                                                           sta->cmdMode());
      for (const sta::Instance* inst : instances) {
        names.push_back(network->pathName(inst));
      }
    } else {
      sta::PinSet fanin = sta->findFaninPins(&pins,
                                             flat,
                                             startpoints_only,
                                             inst_levels,
                                             pin_levels,
                                             thru_disabled,
                                             thru_constants,
                                             sta->cmdMode());
      for (const sta::Pin* pin : fanin) {
        names.push_back(network->pathName(pin));
      }
    }
    return names;
  }

  std::vector<std::string> get_fanout_py(
      const std::vector<std::string>& from,
      bool flat,
      bool only_cells,
      bool endpoints_only,
      int inst_levels,
      int pin_levels,
      bool thru_disabled,
      bool thru_constants)
  {
    auto* sta = ord::OpenRoad::openRoad()->getSta();
    auto* network = sta->ensureLinked();
    sta::PinSeq pins = trace_pin_targets_py(from, true);
    std::vector<std::string> names;
    if (only_cells) {
      sta::InstanceSet instances = sta->findFanoutInstances(&pins,
                                                            flat,
                                                            endpoints_only,
                                                            inst_levels,
                                                            pin_levels,
                                                            thru_disabled,
                                                            thru_constants,
                                                            sta->cmdMode());
      for (const sta::Instance* inst : instances) {
        names.push_back(network->pathName(inst));
      }
    } else {
      sta::PinSet fanout = sta->findFanoutPins(&pins,
                                               flat,
                                               endpoints_only,
                                               inst_levels,
                                               pin_levels,
                                               thru_disabled,
                                               thru_constants,
                                               sta->cmdMode());
      for (const sta::Pin* pin : fanout) {
        names.push_back(network->pathName(pin));
      }
    }
    return names;
  }

  sta::LogicValue parse_logic_value_py(const std::string& value,
                                       bool case_analysis)
  {
    auto* logger = ord::OpenRoad::openRoad()->getLogger();
    if (value == "0" || value == "zero") {
      return sta::LogicValue::zero;
    }
    if (value == "1" || value == "one") {
      return sta::LogicValue::one;
    }
    if (case_analysis) {
      if (value == "rise" || value == "rising") {
        return sta::LogicValue::rise;
      }
      if (value == "fall" || value == "falling") {
        return sta::LogicValue::fall;
      }
      logger->error(
          utl::STA,
          451,
          "value must be 0, zero, 1, one, rise, rising, fall, or falling.");
      return sta::LogicValue::unknown;
    } else if (value == "X" || value == "x") {
      return sta::LogicValue::unknown;
    }
    logger->error(utl::STA, 451, "logic value must be 0, 1, or X.");
    return sta::LogicValue::unknown;
  }

  void set_case_analysis_py(const std::string& value,
                            const std::vector<std::string>& pin_names)
  {
    auto* sta = ord::OpenRoad::openRoad()->getSta();
    sta::LogicValue logic_value = parse_logic_value_py(value, true);
    sta::PinSet pins = find_port_pins_py(sta, pin_names);
    for (const sta::Pin* pin : pins) {
      sta->setCaseAnalysis(
          const_cast<sta::Pin*>(pin), logic_value, sta->cmdMode());
    }
  }

  void unset_case_analysis_py(const std::vector<std::string>& pin_names)
  {
    auto* sta = ord::OpenRoad::openRoad()->getSta();
    sta::PinSet pins = find_port_pins_py(sta, pin_names);
    for (const sta::Pin* pin : pins) {
      sta->removeCaseAnalysis(const_cast<sta::Pin*>(pin), sta->cmdMode());
    }
  }

  void set_logic_value_py(const std::string& value,
                          const std::vector<std::string>& pin_names)
  {
    auto* sta = ord::OpenRoad::openRoad()->getSta();
    sta::LogicValue logic_value = parse_logic_value_py(value, false);
    sta::PinSet pins = find_port_pins_py(sta, pin_names);
    for (const sta::Pin* pin : pins) {
      sta->setLogicValue(
          const_cast<sta::Pin*>(pin), logic_value, sta->cmdMode());
    }
  }

  sta::CellSeq find_cells_matching_py(sta::Network* network,
                                      sta::dbSta* sta,
                                      const std::string& pattern)
  {
    sta::PatternMatch matcher(pattern, false, false, sta->tclInterp());
    sta::CellSeq matches;
    sta::LibraryIterator* lib_iter = network->libraryIterator();
    while (lib_iter->hasNext()) {
      sta::Library* lib = lib_iter->next();
      sta::CellSeq lib_matches = network->findCellsMatching(lib, &matcher);
      for (sta::Cell* match : lib_matches) {
        matches.push_back(match);
      }
    }
    delete lib_iter;
    return matches;
  }

  void set_max_area_py(double area)
  {
    auto* sta = ord::OpenRoad::openRoad()->getSta();
    sta->setMaxArea(area, sta->cmdSdc());
  }

  void set_capacitance_limit_py(double capacitance,
                                const std::vector<std::string>& objects,
                                bool min_limit)
  {
    auto* openroad = ord::OpenRoad::openRoad();
    auto* logger = openroad->getLogger();
    auto* sta = openroad->getSta();
    auto* network = sta->ensureLinked();
    sta::Cell* top_cell = network->cell(network->topInstance());
    const sta::MinMax* min_max
        = min_limit ? sta::MinMax::min() : sta::MinMax::max();

    for (const std::string& object : objects) {
      if (object.empty()) {
        continue;
      }
      sta::CellSeq cells = find_cells_matching_py(network, sta, object);
      if (!cells.empty()) {
        for (sta::Cell* cell : cells) {
          sta->setCapacitanceLimit(cell, min_max, capacitance, sta->cmdSdc());
        }
        continue;
      }

      sta::PatternMatch matcher(object, false, false, sta->tclInterp());
      sta::PortSeq ports = network->findPortsMatching(top_cell, &matcher);
      if (!ports.empty()) {
        for (const sta::Port* port : ports) {
          sta->setCapacitanceLimit(const_cast<sta::Port*>(port),
                                   min_max,
                                   capacitance,
                                   sta->cmdSdc());
        }
        continue;
      }

      sta::PinSeq pins
          = network->findPinsMatching(sta->currentInstance(), &matcher);
      if (!pins.empty()) {
        for (const sta::Pin* pin : pins) {
          sta->setCapacitanceLimit(const_cast<sta::Pin*>(pin),
                                   min_max,
                                   capacitance,
                                   sta->cmdSdc());
        }
        continue;
      }

      logger->warn(utl::STA, 101, "object '{}' not found.", object);
    }
  }

  void set_max_fanout_py(double fanout,
                         const std::vector<std::string>& objects)
  {
    auto* openroad = ord::OpenRoad::openRoad();
    auto* logger = openroad->getLogger();
    auto* sta = openroad->getSta();
    auto* network = sta->ensureLinked();
    sta::Cell* top_cell = network->cell(network->topInstance());

    for (const std::string& object : objects) {
      if (object.empty()) {
        continue;
      }
      sta::CellSeq cells = find_cells_matching_py(network, sta, object);
      if (!cells.empty()) {
        for (sta::Cell* cell : cells) {
          sta->setFanoutLimit(cell, sta::MinMax::max(), fanout, sta->cmdSdc());
        }
        continue;
      }

      sta::PatternMatch matcher(object, false, false, sta->tclInterp());
      sta::PortSeq ports = network->findPortsMatching(top_cell, &matcher);
      if (!ports.empty()) {
        for (const sta::Port* port : ports) {
          if (!network->direction(port)->isAnyInput()) {
            logger->error(utl::STA,
                          467,
                          "port '{}' is not an input.",
                          network->name(port));
          }
          sta->setFanoutLimit(const_cast<sta::Port*>(port),
                              sta::MinMax::max(),
                              fanout,
                              sta->cmdSdc());
        }
        continue;
      }

      logger->warn(utl::STA, 101, "object '{}' not found.", object);
    }
  }

  std::vector<sta::Port*> resolve_top_ports_py(
      sta::dbSta* sta,
      const std::vector<std::string>& names,
      bool quiet)
  {
    auto* openroad = ord::OpenRoad::openRoad();
    auto* network = sta->ensureLinked();
    sta::Cell* top_cell = network->cell(network->topInstance());
    std::vector<sta::Port*> ports;
    for (const std::string& name : names) {
      if (name.empty()) {
        continue;
      }
      sta::PatternMatch matcher(name, false, false, sta->tclInterp());
      sta::PortSeq matches = network->findPortsMatching(top_cell, &matcher);
      if (matches.empty() && !quiet) {
        openroad->getLogger()->warn(
            utl::STA, 101, "port '{}' not found.", name);
      }
      for (const sta::Port* port : matches) {
        ports.push_back(const_cast<sta::Port*>(port));
      }
    }
    return ports;
  }

  std::vector<sta::Net*> resolve_nets_py(
      sta::dbSta* sta,
      const std::vector<std::string>& names,
      bool quiet)
  {
    auto* openroad = ord::OpenRoad::openRoad();
    auto* network = sta->ensureLinked();
    std::vector<sta::Net*> nets;
    for (const std::string& name : names) {
      if (name.empty()) {
        continue;
      }
      sta::PatternMatch matcher(name, false, false, sta->tclInterp());
      sta::NetSeq matches
          = network->findNetsMatching(sta->currentInstance(), &matcher);
      if (matches.empty() && !quiet) {
        openroad->getLogger()->warn(
            utl::STA, 101, "net '{}' not found.", name);
      }
      for (const sta::Net* net : matches) {
        nets.push_back(const_cast<sta::Net*>(net));
      }
    }
    return nets;
  }

  std::vector<sta::Clock*> resolve_clocks_py(
      sta::dbSta* sta,
      const std::vector<std::string>& names,
      bool quiet)
  {
    auto* openroad = ord::OpenRoad::openRoad();
    sta::Sdc* sdc = sta->cmdSdc();
    std::vector<sta::Clock*> clocks;
    for (const std::string& name : names) {
      if (name.empty()) {
        continue;
      }
      sta::PatternMatch matcher(name, false, false, sta->tclInterp());
      sta::ClockSeq matches = sdc->findClocksMatching(&matcher);
      if (matches.empty() && !quiet) {
        openroad->getLogger()->warn(
            utl::STA, 351, "clock '{}' not found.", name);
      }
      for (sta::Clock* clk : matches) {
        clocks.push_back(clk);
      }
    }
    return clocks;
  }

  std::vector<sta::Instance*> resolve_instances_py(
      sta::dbSta* sta,
      const std::vector<std::string>& names,
      bool quiet)
  {
    auto* openroad = ord::OpenRoad::openRoad();
    auto* network = sta->ensureLinked();
    std::vector<sta::Instance*> instances;
    for (const std::string& name : names) {
      if (name.empty()) {
        continue;
      }
      sta::PatternMatch matcher(name, false, false, sta->tclInterp());
      sta::InstanceSeq matches
          = network->findInstancesMatching(sta->currentInstance(), &matcher);
      if (matches.empty() && !quiet) {
        openroad->getLogger()->warn(
            utl::STA, 101, "instance '{}' not found.", name);
      }
      for (const sta::Instance* inst : matches) {
        instances.push_back(const_cast<sta::Instance*>(inst));
      }
    }
    return instances;
  }

  void set_disable_inferred_clock_gating_py(
      const std::vector<std::string>& objects,
      bool disable)
  {
    auto* openroad = ord::OpenRoad::openRoad();
    auto* logger = openroad->getLogger();
    auto* sta = openroad->getSta();
    auto* network = sta->ensureLinked();
    sta::Sdc* sdc = sta->cmdSdc();

    for (const std::string& object : objects) {
      if (object.empty()) {
        continue;
      }

      sta::PatternMatch matcher(object, false, false, sta->tclInterp());
      sta::InstanceSeq instances
          = network->findInstancesMatching(sta->currentInstance(), &matcher);
      sta::PinSet pins = find_port_pins_matching_py(sta, object);
      if (instances.empty() && pins.empty()) {
        logger->error(utl::STA, 101, "object '{}' not found.", object);
      }

      for (const sta::Instance* inst : instances) {
        if (disable) {
          sta->disableClockGatingCheck(const_cast<sta::Instance*>(inst), sdc);
        } else {
          sta->removeDisableClockGatingCheck(const_cast<sta::Instance*>(inst),
                                             sdc);
        }
      }

      for (const sta::Pin* pin : pins) {
        auto* mutable_pin = const_cast<sta::Pin*>(pin);
        if (disable) {
          sta->disableClockGatingCheck(mutable_pin, sdc);
        } else {
          sta->removeDisableClockGatingCheck(mutable_pin, sdc);
        }
      }
    }
  }

  void set_drive_resistance_py(double resistance,
                               const std::vector<std::string>& port_names,
                               bool rise,
                               bool fall,
                               bool min,
                               bool max)
  {
    auto* sta = ord::OpenRoad::openRoad()->getSta();
    const sta::RiseFallBoth* rf = rise_fall_py(rise, fall);
    const sta::MinMaxAll* min_max = min_max_all_py(min, max);
    for (sta::Port* port : resolve_top_ports_py(sta, port_names, false)) {
      sta->setDriveResistance(port, rf, min_max, resistance, sta->cmdSdc());
    }
  }

  void set_input_transition_py(double slew,
                               const std::vector<std::string>& port_names,
                               bool rise,
                               bool fall,
                               bool min,
                               bool max)
  {
    auto* sta = ord::OpenRoad::openRoad()->getSta();
    const sta::RiseFallBoth* rf = rise_fall_py(rise, fall);
    const sta::MinMaxAll* min_max = min_max_all_py(min, max);
    for (sta::Port* port : resolve_top_ports_py(sta, port_names, false)) {
      sta->setInputSlew(port, rf, min_max, slew, sta->cmdSdc());
    }
  }

  void set_port_fanout_number_py(int fanout,
                                 const std::vector<std::string>& port_names,
                                 bool min,
                                 bool max)
  {
    auto* sta = ord::OpenRoad::openRoad()->getSta();
    const sta::MinMaxAll* min_max = min_max_all_py(min, max);
    for (sta::Port* port : resolve_top_ports_py(sta, port_names, false)) {
      sta->setPortExtFanout(port, fanout, min_max, sta->cmdSdc());
    }
  }

  void set_resistance_py(double resistance,
                         const std::vector<std::string>& net_names,
                         bool min,
                         bool max)
  {
    auto* sta = ord::OpenRoad::openRoad()->getSta();
    const sta::MinMaxAll* min_max = min_max_all_py(min, max);
    for (sta::Net* net : resolve_nets_py(sta, net_names, false)) {
      sta->setResistance(net, min_max, resistance, sta->cmdSdc());
    }
  }

  const sta::MinMax* min_max_py(bool min)
  {
    return min ? sta::MinMax::min() : sta::MinMax::max();
  }

  void set_voltage_py(double voltage,
                      bool min,
                      const std::vector<std::string>& net_names)
  {
    auto* sta = ord::OpenRoad::openRoad()->getSta();
    const sta::MinMax* min_max = min_max_py(min);
    sta->setVoltage(min_max, voltage, sta->cmdSdc());
    for (sta::Net* net : resolve_nets_py(sta, net_names, false)) {
      sta->setVoltage(net, min_max, voltage, sta->cmdSdc());
    }
  }

  void set_wire_load_mode_py(const std::string& mode_name)
  {
    auto* openroad = ord::OpenRoad::openRoad();
    auto* sta = openroad->getSta();
    sta::WireloadMode mode = sta::stringWireloadMode(mode_name);
    if (mode == sta::WireloadMode::unknown) {
      openroad->getLogger()->error(
          utl::STA, 478, "mode must be top, enclosed or segmented.");
    }
    sta->setWireloadMode(mode, sta->cmdSdc());
  }

  const sta::Wireload* find_wireload_py(sta::dbSta* sta,
                                        const std::string& model_name,
                                        const std::string& library_name)
  {
    auto* network = sta->ensureLinked();
    sta::LibertyLibraryIterator* iter = network->libertyLibraryIterator();
    while (iter->hasNext()) {
      sta::LibertyLibrary* lib = iter->next();
      if (!library_name.empty() && lib->name() != library_name) {
        continue;
      }
      const sta::Wireload* wireload = lib->findWireload(model_name);
      if (wireload != nullptr) {
        delete iter;
        return wireload;
      }
      if (!library_name.empty()) {
        break;
      }
    }
    delete iter;
    return nullptr;
  }

  const sta::WireloadSelection* find_wireload_selection_py(
      sta::dbSta* sta,
      const std::string& selection_name,
      const std::string& library_name)
  {
    auto* network = sta->ensureLinked();
    sta::LibertyLibraryIterator* iter = network->libertyLibraryIterator();
    while (iter->hasNext()) {
      sta::LibertyLibrary* lib = iter->next();
      if (!library_name.empty() && lib->name() != library_name) {
        continue;
      }
      const sta::WireloadSelection* selection
          = lib->findWireloadSelection(selection_name);
      if (selection != nullptr) {
        delete iter;
        return selection;
      }
      if (!library_name.empty()) {
        break;
      }
    }
    delete iter;
    return nullptr;
  }

  void set_wire_load_model_py(const std::string& model_name,
                              const std::string& library_name,
                              bool min,
                              bool max)
  {
    auto* openroad = ord::OpenRoad::openRoad();
    auto* logger = openroad->getLogger();
    auto* sta = openroad->getSta();
    const sta::Wireload* wireload
        = find_wireload_py(sta, model_name, library_name);
    if (wireload == nullptr) {
      logger->error(
          utl::STA, 480, "wire load model '{}' not found.", model_name);
    }
    const sta::MinMaxAll* min_max = sta::MinMaxAll::all();
    if (min && !max) {
      min_max = sta::MinMaxAll::min();
    } else if (max && !min) {
      min_max = sta::MinMaxAll::max();
    }
    sta->setWireload(const_cast<sta::Wireload*>(wireload),
                     min_max,
                     sta->cmdSdc());
  }

  void set_wire_load_selection_group_py(const std::string& selection_name,
                                        const std::string& library_name,
                                        bool min,
                                        bool max)
  {
    auto* openroad = ord::OpenRoad::openRoad();
    auto* logger = openroad->getLogger();
    auto* sta = openroad->getSta();
    const sta::WireloadSelection* selection
        = find_wireload_selection_py(sta, selection_name, library_name);
    if (selection == nullptr) {
      logger->error(utl::STA,
                    481,
                    "wire load selection group '{}' not found.",
                    selection_name);
    }
    const sta::MinMaxAll* min_max = sta::MinMaxAll::all();
    if (min && !max) {
      min_max = sta::MinMaxAll::min();
    } else if (max && !min) {
      min_max = sta::MinMaxAll::max();
    }
    sta->setWireloadSelection(const_cast<sta::WireloadSelection*>(selection),
                              min_max,
                              sta->cmdSdc());
  }

  sta::OperatingConditions* find_operating_conditions_py(
      sta::dbSta* sta,
      const std::string& condition_name,
      const std::string& library_name)
  {
    auto* network = sta->ensureLinked();
    sta::LibertyLibraryIterator* iter = network->libertyLibraryIterator();
    while (iter->hasNext()) {
      sta::LibertyLibrary* lib = iter->next();
      if (!library_name.empty() && lib->name() != library_name) {
        continue;
      }
      sta::OperatingConditions* op_cond
          = lib->findOperatingConditions(condition_name);
      if (op_cond != nullptr) {
        delete iter;
        return op_cond;
      }
      if (!library_name.empty()) {
        break;
      }
    }
    delete iter;
    return nullptr;
  }

  void set_analysis_type_py(sta::dbSta* sta,
                            const std::string& analysis_type)
  {
    sta::AnalysisType type;
    if (analysis_type == "single") {
      type = sta::AnalysisType::single;
    } else if (analysis_type == "bc_wc") {
      type = sta::AnalysisType::bc_wc;
    } else if (analysis_type == "on_chip_variation") {
      type = sta::AnalysisType::ocv;
    } else {
      ord::OpenRoad::openRoad()->getLogger()->error(
          utl::STA, 476, "-analysis_type must be single, bc_wc or on_chip_variation.");
    }
    sta->setAnalysisType(type, sta->cmdSdc());
  }

  void set_operating_condition_one_py(sta::dbSta* sta,
                                      const std::string& condition_name,
                                      const std::string& library_name,
                                      const sta::MinMaxAll* min_max,
                                      int msg_id)
  {
    sta::OperatingConditions* op_cond
        = find_operating_conditions_py(sta, condition_name, library_name);
    if (op_cond == nullptr) {
      ord::OpenRoad::openRoad()->getLogger()->error(
          utl::STA, msg_id, "operating condition '{}' not found.", condition_name);
    }
    sta->setOperatingConditions(op_cond, min_max, sta->cmdSdc());
  }

  void set_operating_conditions_py(const std::string& analysis_type,
                                   const std::string& condition_name,
                                   const std::string& library_name,
                                   const std::string& min_condition_name,
                                   const std::string& max_condition_name,
                                   const std::string& min_library_name,
                                   const std::string& max_library_name)
  {
    auto* sta = ord::OpenRoad::openRoad()->getSta();
    if (!analysis_type.empty()) {
      set_analysis_type_py(sta, analysis_type);
    } else if (!min_condition_name.empty() && !max_condition_name.empty()) {
      set_analysis_type_py(sta, "bc_wc");
    }

    if (!condition_name.empty()) {
      set_operating_condition_one_py(
          sta, condition_name, library_name, sta::MinMaxAll::all(), 475);
    }
    if (!min_condition_name.empty()) {
      set_operating_condition_one_py(
          sta, min_condition_name, min_library_name, sta::MinMaxAll::min(), 475);
    }
    if (!max_condition_name.empty()) {
      set_operating_condition_one_py(
          sta, max_condition_name, max_library_name, sta::MinMaxAll::max(), 475);
    }
  }

  sta::OperatingConditions* default_operating_conditions_py(sta::dbSta* sta)
  {
    auto* network = sta->ensureLinked();
    sta::LibertyLibraryIterator* iter = network->libertyLibraryIterator();
    while (iter->hasNext()) {
      sta::LibertyLibrary* lib = iter->next();
      sta::OperatingConditions* op_cond = lib->defaultOperatingConditions();
      if (op_cond != nullptr) {
        delete iter;
        return op_cond;
      }
    }
    delete iter;
    ord::OpenRoad::openRoad()->getLogger()->error(
        utl::STA, 500, "no default operating conditions found.");
    return nullptr;
  }

  void set_pvt_one_py(sta::dbSta* sta,
                      const std::vector<sta::Instance*>& instances,
                      const sta::MinMax* min_max,
                      bool has_process,
                      double process,
                      bool has_voltage,
                      double voltage,
                      bool has_temperature,
                      double temperature)
  {
    sta::Sdc* sdc = sta->cmdSdc();
    sta::OperatingConditions* op_cond = sta->operatingConditions(min_max, sdc);
    if (op_cond == nullptr) {
      op_cond = default_operating_conditions_py(sta);
    }
    const double process_value = has_process ? process : op_cond->process();
    const double voltage_value = has_voltage ? voltage : op_cond->voltage();
    const double temperature_value
        = has_temperature ? temperature : op_cond->temperature();

    for (sta::Instance* inst : instances) {
      sta->setPvt(inst,
                  min_max->asMinMaxAll(),
                  process_value,
                  voltage_value,
                  temperature_value,
                  sdc);
    }
  }

  void set_pvt_py(const std::vector<std::string>& instance_names,
                  bool min,
                  bool max,
                  bool has_process,
                  double process,
                  bool has_voltage,
                  double voltage,
                  bool has_temperature,
                  double temperature)
  {
    auto* sta = ord::OpenRoad::openRoad()->getSta();
    std::vector<sta::Instance*> instances
        = resolve_instances_py(sta, instance_names, false);
    if (min) {
      set_pvt_one_py(sta,
                     instances,
                     sta::MinMax::min(),
                     has_process,
                     process,
                     has_voltage,
                     voltage,
                     has_temperature,
                     temperature);
    } else if (max) {
      set_pvt_one_py(sta,
                     instances,
                     sta::MinMax::max(),
                     has_process,
                     process,
                     has_voltage,
                     voltage,
                     has_temperature,
                     temperature);
    } else {
      set_pvt_one_py(sta,
                     instances,
                     sta::MinMax::min(),
                     has_process,
                     process,
                     has_voltage,
                     voltage,
                     has_temperature,
                     temperature);
      set_pvt_one_py(sta,
                     instances,
                     sta::MinMax::max(),
                     has_process,
                     process,
                     has_voltage,
                     voltage,
                     has_temperature,
                     temperature);
    }
  }

  std::vector<sta::LibertyCell*> find_liberty_cells_for_derate_py(
      sta::dbSta* sta,
      const std::string& pattern)
  {
    auto* network = sta->ensureLinked();
    std::string lib_pattern = "*";
    std::string cell_pattern = pattern;
    const size_t slash = pattern.find('/');
    if (slash != std::string::npos) {
      lib_pattern = pattern.substr(0, slash);
      cell_pattern = pattern.substr(slash + 1);
    }

    std::vector<sta::LibertyCell*> cells;
    sta::PatternMatch lib_matcher(lib_pattern, false, false, sta->tclInterp());
    sta::PatternMatch cell_matcher(cell_pattern, false, false, sta->tclInterp());
    sta::LibertyLibraryIterator* iter = network->libertyLibraryIterator();
    while (iter->hasNext()) {
      sta::LibertyLibrary* lib = iter->next();
      if (!lib_matcher.match(lib->name())) {
        continue;
      }
      sta::LibertyCellSeq matches = lib->findLibertyCellsMatching(&cell_matcher);
      for (sta::LibertyCell* cell : matches) {
        cells.push_back(cell);
      }
    }
    delete iter;
    return cells;
  }

  const sta::RiseFallBoth* timing_derate_rise_fall_py(bool rise, bool fall)
  {
    if (rise && !fall) {
      return sta::RiseFallBoth::rise();
    }
    if (fall && !rise) {
      return sta::RiseFallBoth::fall();
    }
    return sta::RiseFallBoth::riseFall();
  }

  const sta::EarlyLate* timing_derate_early_late_py(bool early)
  {
    return early ? sta::MinMax::min() : sta::MinMax::max();
  }

  std::vector<sta::PathClkOrData> timing_derate_path_types_py(bool clock,
                                                              bool data)
  {
    std::vector<sta::PathClkOrData> path_types;
    if (!clock && !data) {
      path_types.push_back(sta::PathClkOrData::clk);
      path_types.push_back(sta::PathClkOrData::data);
      return path_types;
    }
    if (clock) {
      path_types.push_back(sta::PathClkOrData::clk);
    }
    if (data) {
      path_types.push_back(sta::PathClkOrData::data);
    }
    return path_types;
  }

  void set_timing_derate_py(double derate,
                            const std::vector<std::string>& objects,
                            bool has_objects,
                            bool rise,
                            bool fall,
                            bool early,
                            bool clock,
                            bool data,
                            bool net_delay,
                            bool cell_delay,
                            bool cell_check)
  {
    auto* openroad = ord::OpenRoad::openRoad();
    auto* logger = openroad->getLogger();
    auto* sta = openroad->getSta();
    auto* network = sta->ensureLinked();
    sta::Sdc* sdc = sta->cmdSdc();
    const sta::RiseFallBoth* rf = timing_derate_rise_fall_py(rise, fall);
    const sta::EarlyLate* early_late = timing_derate_early_late_py(early);
    std::vector<sta::PathClkOrData> path_types
        = timing_derate_path_types_py(clock, data);

    std::vector<sta::TimingDerateType> global_types;
    if (net_delay) {
      global_types.push_back(sta::TimingDerateType::net_delay);
    }
    if (cell_delay) {
      global_types.push_back(sta::TimingDerateType::cell_delay);
    }
    if (cell_check) {
      global_types.push_back(sta::TimingDerateType::cell_check);
    }

    if (!has_objects) {
      if (global_types.empty()) {
        global_types.push_back(sta::TimingDerateType::net_delay);
        global_types.push_back(sta::TimingDerateType::cell_delay);
      }
      for (sta::TimingDerateType type : global_types) {
        for (sta::PathClkOrData path_type : path_types) {
          sta->setTimingDerate(type, path_type, rf, early_late, derate, sdc);
        }
      }
      return;
    }

    std::vector<sta::TimingDerateCellType> cell_types;
    if (cell_delay) {
      cell_types.push_back(sta::TimingDerateCellType::cell_delay);
    }
    if (cell_check) {
      cell_types.push_back(sta::TimingDerateCellType::cell_check);
    }
    if (cell_types.empty()) {
      cell_types.push_back(sta::TimingDerateCellType::cell_delay);
    }

    bool warned_net_flags = false;
    for (const std::string& object : objects) {
      if (object.empty()) {
        continue;
      }
      sta::PatternMatch matcher(object, false, false, sta->tclInterp());
      sta::NetSeq nets = network->findNetsMatching(sta->currentInstance(), &matcher);
      sta::InstanceSeq instances
          = network->findInstancesMatching(sta->currentInstance(), &matcher);
      std::vector<sta::LibertyCell*> libcells
          = find_liberty_cells_for_derate_py(sta, object);

      if (nets.empty() && instances.empty() && libcells.empty()) {
        logger->warn(utl::STA, 101, "object '{}' not found.", object);
      }

      if (!nets.empty() && (cell_delay || cell_check) && !warned_net_flags) {
        logger->warn(
            utl::STA, 470, "-cell_delay and -cell_check flags ignored for net objects.");
        warned_net_flags = true;
      }
      for (const sta::Net* net : nets) {
        for (sta::PathClkOrData path_type : path_types) {
          sta->setTimingDerate(net, path_type, rf, early_late, derate, sdc);
        }
      }

      for (sta::TimingDerateCellType type : cell_types) {
        for (sta::PathClkOrData path_type : path_types) {
          for (const sta::Instance* inst : instances) {
            sta->setTimingDerate(inst, type, path_type, rf, early_late, derate, sdc);
          }
          for (const sta::LibertyCell* cell : libcells) {
            sta->setTimingDerate(cell, type, path_type, rf, early_late, derate, sdc);
          }
        }
      }
    }
  }

  sta::Pin* report_one_port_pin_py(sta::dbSta* sta,
                                   const std::string& pin_name)
  {
    sta::PinSet pins = find_port_pins_matching_py(sta, pin_name);
    if (pins.empty()) {
      ord::OpenRoad::openRoad()->getLogger()->error(
          utl::STA, 130, "pin {} not found.", pin_name);
    }
    if (pins.size() > 1) {
      ord::OpenRoad::openRoad()->getLogger()->error(
          utl::STA, 128, "pin must be a single port or pin.");
    }
    return const_cast<sta::Pin*>(*pins.begin());
  }

  sta::Scene* report_scene_py(sta::dbSta* sta,
                              const std::string& scene_name)
  {
    if (scene_name.empty()) {
      return sta->cmdScene();
    }
    sta::Scene* scene = sta->findScene(scene_name);
    if (scene == nullptr) {
      ord::OpenRoad::openRoad()->getLogger()->error(
          utl::STA, 565, "scene '{}' not found.", scene_name);
    }
    return scene;
  }

  sta::SceneSeq report_scenes_or_all_py(sta::dbSta* sta,
                                        const std::vector<std::string>& scene_names,
                                        bool has_scenes)
  {
    if (!has_scenes) {
      return sta->scenes();
    }
    sta::SceneSeq scenes;
    for (const std::string& scene_name : scene_names) {
      sta::SceneSeq matches = sta->findScenes(scene_name);
      if (matches.empty()) {
        ord::OpenRoad::openRoad()->getLogger()->error(
            utl::STA, 134, "{} is not the name of a scene.", scene_name);
      }
      scenes.insert(scenes.end(), matches.begin(), matches.end());
    }
    return scenes;
  }

  std::string report_vertex_path_name_py(sta::dbSta* sta,
                                         sta::Vertex* vertex)
  {
    sta::Network* network = sta->cmdNetwork();
    sta::Pin* pin = vertex->pin();
    std::string name = network->pathName(pin);
    if (network->direction(pin)->isBidirect()) {
      name += vertex->isBidirectDriver() ? " driver" : " load  ";
    }
    return name;
  }

  void report_arrival_py(const std::string& pin_name,
                         const std::string& scene_name,
                         bool report_variance,
                         int digits)
  {
    auto* sta = ord::OpenRoad::openRoad()->getSta();
    sta->reportArrivalWrtClks(report_one_port_pin_py(sta, pin_name),
                              report_scene_py(sta, scene_name),
                              report_variance,
                              digits);
  }

  void report_required_py(const std::string& pin_name,
                          const std::string& scene_name,
                          bool report_variance,
                          int digits)
  {
    auto* sta = ord::OpenRoad::openRoad()->getSta();
    sta->reportRequiredWrtClks(report_one_port_pin_py(sta, pin_name),
                               report_scene_py(sta, scene_name),
                               report_variance,
                               digits);
  }

  void report_slack_py(const std::string& pin_name,
                       const std::string& scene_name,
                       bool report_variance,
                       int digits)
  {
    auto* sta = ord::OpenRoad::openRoad()->getSta();
    sta->reportSlackWrtClks(report_one_port_pin_py(sta, pin_name),
                            report_scene_py(sta, scene_name),
                            report_variance,
                            digits);
  }

  void report_slews_py(const std::string& pin_name,
                       const std::vector<std::string>& scene_names,
                       bool has_scenes,
                       bool report_variance,
                       int digits)
  {
    auto* sta = ord::OpenRoad::openRoad()->getSta();
    sta::Pin* pin = report_one_port_pin_py(sta, pin_name);
    sta::SceneSeq scenes = report_scenes_or_all_py(sta, scene_names, has_scenes);
    sta::Graph* graph = sta->ensureGraph();
    sta::Report* report = sta->report();
    sta::Vertex* vertex = nullptr;
    sta::Vertex* bidirect_driver_vertex = nullptr;
    graph->pinVertices(pin, vertex, bidirect_driver_vertex);
    std::vector<sta::Vertex*> vertices;
    if (vertex != nullptr) {
      vertices.push_back(vertex);
    }
    if (bidirect_driver_vertex != nullptr) {
      vertices.push_back(bidirect_driver_vertex);
    }

    for (sta::Vertex* vertex1 : vertices) {
      const sta::RiseFallBoth* rise = sta::RiseFallBoth::rise();
      const sta::RiseFallBoth* fall = sta::RiseFallBoth::fall();
      sta::Slew rise_min = sta->slew(vertex1, rise, scenes, sta::MinMax::min());
      sta::Slew rise_max = sta->slew(vertex1, rise, scenes, sta::MinMax::max());
      sta::Slew fall_min = sta->slew(vertex1, fall, scenes, sta::MinMax::min());
      sta::Slew fall_max = sta->slew(vertex1, fall, scenes, sta::MinMax::max());
      report->report("{} ^ {}:{} v {}:{}",
                     report_vertex_path_name_py(sta, vertex1),
                     sta::delayAsString(rise_min,
                                        sta::MinMax::min(),
                                        report_variance,
                                        digits,
                                        sta),
                     sta::delayAsString(rise_max,
                                        sta::MinMax::max(),
                                        report_variance,
                                        digits,
                                        sta),
                     sta::delayAsString(fall_min,
                                        sta::MinMax::min(),
                                        report_variance,
                                        digits,
                                        sta),
                     sta::delayAsString(fall_max,
                                        sta::MinMax::max(),
                                        report_variance,
                                        digits,
                                        sta));
    }
  }

  void report_pin_constant_py(sta::dbSta* sta, const sta::Pin* pin)
  {
    sta::Network* network = sta->ensureLinked();
    sta::Sdc* sdc = sta->cmdSdc();
    std::string sim_value(
        1, sta::logicValueString(sta->simLogicValue(pin, sta->cmdMode())));
    std::string case_suffix;
    sta::LogicValue case_value = sta::LogicValue::unknown;
    bool exists = false;
    sdc->caseLogicValue(pin, case_value, exists);
    if (case_value != sta::LogicValue::unknown) {
      case_suffix = sta::format(" case={}", sta::logicValueString(case_value));
    }
    std::string logic_suffix;
    sta::LogicValue logic_value = sta::LogicValue::unknown;
    sdc->logicValue(pin, logic_value, exists);
    if (logic_value != sta::LogicValue::unknown) {
      logic_suffix
          = sta::format(" logic={}", sta::logicValueString(logic_value));
    }
    sta->report()->report("{} {}{}{}",
                          network->portName(pin),
                          sim_value,
                          case_suffix,
                          logic_suffix);
  }

  void report_constant_py(const std::vector<std::string>& objects)
  {
    auto* openroad = ord::OpenRoad::openRoad();
    auto* logger = openroad->getLogger();
    auto* sta = openroad->getSta();
    sta::Network* network = sta->ensureLinked();

    for (const std::string& object : objects) {
      if (object.empty()) {
        continue;
      }
      bool found = false;
      sta::PinSet pins = find_port_pins_matching_py(sta, object);
      for (const sta::Pin* pin : pins) {
        report_pin_constant_py(sta, pin);
        found = true;
      }

      for (sta::Instance* inst : resolve_instances_py(sta, {object}, true)) {
        sta::InstancePinIterator* pin_iter = network->pinIterator(inst);
        while (pin_iter->hasNext()) {
          report_pin_constant_py(sta, pin_iter->next());
        }
        delete pin_iter;
        found = true;
      }

      for (sta::Net* net : resolve_nets_py(sta, {object}, true)) {
        sta::NetPinIterator* pin_iter = network->pinIterator(net);
        while (pin_iter->hasNext()) {
          report_pin_constant_py(sta, pin_iter->next());
        }
        delete pin_iter;
        found = true;
      }

      if (!found) {
        logger->warn(utl::STA, 101, "object '{}' not found.", object);
      }
    }
  }

  std::vector<sta::Pin*> find_power_pins_matching_py(
      sta::dbSta* sta,
      const std::vector<std::string>& names)
  {
    sta::Network* network = sta->ensureLinked();
    std::vector<sta::Pin*> pins;
    for (const std::string& name : names) {
      if (name.empty()) {
        continue;
      }
      sta::PatternMatch matcher(name, false, false, sta->tclInterp());
      sta::PinSeq matches
          = network->findPinsMatching(sta->currentInstance(), &matcher);
      for (const sta::Pin* pin : matches) {
        pins.push_back(const_cast<sta::Pin*>(pin));
      }
    }
    return pins;
  }

  float power_activity_density_py(sta::dbSta* sta,
                                  bool has_activity,
                                  double activity,
                                  bool has_density,
                                  double density,
                                  const std::string& clock_name)
  {
    auto* logger = ord::OpenRoad::openRoad()->getLogger();
    sta::Power* power = sta->power();
    if (has_activity) {
      if (!clock_name.empty()) {
        resolve_clocks_py(sta, {clock_name}, false);
      }
      if (sta->cmdSdc()->clocks().empty()) {
        logger->error(utl::STA, 307, "-activity requires a clock to be defined");
      }
      float min_period = power->clockMinPeriod(sta->cmdSdc());
      return activity / min_period;
    }
    if (has_density) {
      if (!clock_name.empty()) {
        logger->warn(utl::STA, 308, "-clock ignored for -density");
      }
      return density / sta->units()->timeUnit()->userToSta(1.0);
    }
    return 0.0;
  }

  void set_power_activity_py(bool global,
                             bool input,
                             const std::vector<std::string>& input_port_names,
                             const std::vector<std::string>& pin_names,
                             bool has_activity,
                             double activity,
                             bool has_density,
                             double density,
                             double duty,
                             const std::string& clock_name)
  {
    auto* openroad = ord::OpenRoad::openRoad();
    auto* logger = openroad->getLogger();
    auto* sta = openroad->getSta();
    sta::Network* network = sta->ensureLinked();
    sta::Instance* top_inst = network->topInstance();
    sta::Power* power = sta->power();
    const float density1 = power_activity_density_py(
        sta, has_activity, activity, has_density, density, clock_name);

    if (global) {
      power->setGlobalActivity(density1, duty);
    }
    if (input) {
      power->setInputActivity(density1, duty);
    }
    for (sta::Port* port : resolve_top_ports_py(sta, input_port_names, false)) {
      if (!network->direction(port)->isInput()) {
        continue;
      }
      sta::Pin* pin = network->findPin(top_inst, port);
      if (pin != nullptr && sta->isClockSrc(pin, sta->cmdSdc())) {
        logger->warn(utl::STA, 310, "activity cannot be set on clock ports.");
      } else {
        power->setInputPortActivity(port, density1, duty);
      }
    }
    for (sta::Pin* pin : find_power_pins_matching_py(sta, pin_names)) {
      power->setUserActivity(pin, density1, duty, sta::PwrActivityOrigin::user);
    }
  }

  void unset_power_activity_py(bool global,
                               bool input,
                               const std::vector<std::string>& input_port_names,
                               const std::vector<std::string>& pin_names)
  {
    auto* openroad = ord::OpenRoad::openRoad();
    auto* logger = openroad->getLogger();
    auto* sta = openroad->getSta();
    sta::Network* network = sta->ensureLinked();
    sta::Instance* top_inst = network->topInstance();
    sta::Power* power = sta->power();

    if (global) {
      power->unsetGlobalActivity();
    }
    if (input) {
      power->unsetInputActivity();
    }
    for (sta::Port* port : resolve_top_ports_py(sta, input_port_names, false)) {
      if (!network->direction(port)->isInput()) {
        continue;
      }
      sta::Pin* pin = network->findPin(top_inst, port);
      if (pin != nullptr && sta->isClockSrc(pin, sta->cmdSdc())) {
        logger->warn(utl::STA, 303, "activity cannot be set on clock ports.");
      } else {
        power->unsetInputPortActivity(port);
      }
    }
    for (sta::Pin* pin : find_power_pins_matching_py(sta, pin_names)) {
      power->unsetUserActivity(pin);
    }
  }

  void read_vcd_py(const std::string& filename,
                   const std::string& scope,
                   const std::string& mode_name)
  {
    auto* sta = ord::OpenRoad::openRoad()->getSta();
    sta->ensureLibLinked();
    std::string mode = mode_name.empty() ? sta->cmdMode()->name() : mode_name;
    sta::readVcdActivities(filename, scope, mode, sta);
  }

  bool read_saif_py(const std::string& filename, const std::string& scope)
  {
    auto* sta = ord::OpenRoad::openRoad()->getSta();
    sta->ensureLibLinked();
    return sta::readSaif(filename.c_str(), scope.c_str(), sta);
  }

  void read_power_activities_py(const std::string& filename,
                                const std::string& scope)
  {
    ord::OpenRoad::openRoad()->getLogger()->warn(
        utl::STA, 305, "read_power_activities is deprecated. Use read_vcd.");
    read_vcd_py(filename, scope, "");
  }

  sta::Scene* assigned_scene_py(sta::dbSta* sta,
                                const std::string& scene_name)
  {
    if (!scene_name.empty()) {
      sta::Scene* scene = sta->findScene(scene_name);
      if (scene == nullptr) {
        ord::OpenRoad::openRoad()->getLogger()->error(
            utl::STA, 102, "{} is not the name of a scene.", scene_name);
      }
      return scene;
    }
    if (sta->multiScene()) {
      ord::OpenRoad::openRoad()->getLogger()->error(
          utl::STA, 103, "-scene keyword required with multi-scene analysis.");
    }
    return sta->cmdScene();
  }

  std::vector<sta::Vertex*> pin_vertices_py(sta::dbSta* sta, const sta::Pin* pin)
  {
    sta::Graph* graph = sta->ensureGraph();
    sta::Vertex* vertex = nullptr;
    sta::Vertex* bidirect_driver_vertex = nullptr;
    graph->pinVertices(pin, vertex, bidirect_driver_vertex);
    std::vector<sta::Vertex*> vertices;
    if (vertex != nullptr) {
      vertices.push_back(vertex);
    }
    if (bidirect_driver_vertex != nullptr) {
      vertices.push_back(bidirect_driver_vertex);
    }
    return vertices;
  }

  sta::LibertyCell* find_liberty_cell_py(const std::string& name);
  sta::LibertyPort* find_liberty_port_py(const std::string& name);
  std::string liberty_port_full_name_py(const sta::LibertyPort* port);
  const sta::Pin* single_port_pin_error_py(sta::dbSta* sta,
                                           const std::string& pin_name,
                                           const char* arg_name);

  std::string timing_vertex_name_py(sta::dbSta* sta,
                                    sta::Vertex* vertex,
                                    bool path_name)
  {
    sta::Network* network = sta->ensureLinked();
    sta::Pin* pin = vertex->pin();
    std::string name = path_name ? network->pathName(pin) : network->portName(pin);
    if (network->direction(pin)->isBidirect()) {
      name += vertex->isBidirectDriver() ? " driver" : " load  ";
    }
    return name;
  }

  std::string timing_edge_disable_reason_py(sta::dbSta* sta, sta::Edge* edge)
  {
    std::string disables;
    sta::Sdc* sdc = sta->cmdSdc();
    if (sta->isDisabledConstraint(edge, sdc)) {
      disables += "constraint";
    }
    if (sta->isDisabledConstant(edge, sta->cmdMode())) {
      if (!disables.empty()) {
        disables += ", ";
      }
      disables += "constant";
    }
    if (sta->isDisabledCondDefault(edge)) {
      if (!disables.empty()) {
        disables += ", ";
      }
      disables += "cond_default";
    }
    if (sta->isDisabledLoop(edge)) {
      if (!disables.empty()) {
        disables += ", ";
      }
      disables += "loop";
    }
    if (sta->isDisabledBidirectInstPath(edge)) {
      if (!disables.empty()) {
        disables += ", ";
      }
      disables += "bidirect instance path";
    }
    if (sta->isDisabledPresetClr(edge)) {
      if (!disables.empty()) {
        disables += ", ";
      }
      disables += "sta_preset_clear_arcs_enabled";
    }
    return disables;
  }

  std::string timing_edge_latch_enable_py(sta::dbSta* sta, sta::Edge* edge)
  {
    if (edge->role() != sta::TimingRole::latchDtoQ()) {
      return "";
    }
    sta::Network* network = sta->ensureLinked();
    sta::Graph* graph = sta->ensureGraph();
    sta::Pin* from_pin = edge->from(graph)->pin();
    sta::Instance* inst = network->instance(from_pin);
    sta::LibertyCell* lib_cell = network->libertyCell(inst);
    sta::TimingArcSet* d_q_set = edge->timingArcSet();
    const sta::LibertyPort* enable_port = nullptr;
    const sta::FuncExpr* enable_func = nullptr;
    const sta::RiseFall* enable_rf = nullptr;
    lib_cell->latchEnable(d_q_set, enable_port, enable_func, enable_rf);
    if (enable_port == nullptr || enable_rf == nullptr) {
      return "";
    }
    return sta::format(" enable {} {}", enable_port->name(), enable_rf->shortName());
  }

  std::string timing_edge_arc_delays_py(sta::dbSta* sta,
                                        sta::Edge* edge,
                                        sta::TimingArc* arc,
                                        bool report_variance,
                                        int digits)
  {
    std::string delays;
    for (sta::Scene* scene : sta->scenes()) {
      for (const sta::MinMax* min_max : sta::MinMax::range()) {
        if (!delays.empty()) {
          delays += ":";
        }
        sta::DcalcAPIndex ap_index = scene->dcalcAnalysisPtIndex(min_max);
        delays += sta::delayAsString(
            sta->arcDelay(edge, arc, ap_index), min_max, report_variance, digits, sta);
      }
    }
    return delays;
  }

  std::string timing_edge_summary_py(sta::dbSta* sta, sta::Edge* edge)
  {
    sta::Graph* graph = sta->ensureGraph();
    sta::TimingArcSet* arc_set = edge->timingArcSet();
    return sta::format("{} -> {} {} arcs={}",
                       timing_vertex_name_py(sta, edge->from(graph), true),
                       timing_vertex_name_py(sta, edge->to(graph), true),
                       edge->role()->to_string(),
                       arc_set == nullptr ? 0 : arc_set->arcCount());
  }

  void collect_instance_timing_edges_py(sta::dbSta* sta,
                                        sta::Instance* inst,
                                        std::vector<sta::Edge*>& edges)
  {
    sta::Network* network = sta->ensureLinked();
    sta::Graph* graph = sta->ensureGraph();
    sta::InstancePinIterator* pin_iter = network->pinIterator(inst);
    while (pin_iter->hasNext()) {
      sta::Pin* pin = pin_iter->next();
      for (sta::Vertex* vertex : pin_vertices_py(sta, pin)) {
        sta::VertexOutEdgeIterator edge_iter(vertex, graph);
        while (edge_iter.hasNext()) {
          sta::Edge* edge = edge_iter.next();
          if (edge->role() != sta::TimingRole::wire()) {
            edges.push_back(edge);
          }
        }
      }
    }
    delete pin_iter;
  }

  std::vector<sta::Edge*> collect_timing_edges_py(
      sta::dbSta* sta,
      const std::string& from_pin_name,
      const std::string& to_pin_name,
      const std::vector<std::string>& of_objects,
      bool has_of_objects)
  {
    std::vector<sta::Edge*> edges;
    sta::Graph* graph = sta->ensureGraph();
    if (has_of_objects) {
      for (sta::Instance* inst : resolve_instances_py(sta, of_objects, true)) {
        collect_instance_timing_edges_py(sta, inst, edges);
      }
      return edges;
    }

    const bool has_from = !from_pin_name.empty();
    const bool has_to = !to_pin_name.empty();
    if (!has_from && !has_to) {
      ord::OpenRoad::openRoad()->getLogger()->error(
          utl::STA, 540, "get_timing_edges requires -from, -to or -of_objects.");
    }

    std::vector<sta::Vertex*> from_vertices;
    std::vector<sta::Vertex*> to_vertices;
    if (has_from) {
      const sta::Pin* from_pin = single_port_pin_error_py(sta, from_pin_name, "from");
      from_vertices = pin_vertices_py(sta, const_cast<sta::Pin*>(from_pin));
    }
    if (has_to) {
      const sta::Pin* to_pin = single_port_pin_error_py(sta, to_pin_name, "to");
      to_vertices = pin_vertices_py(sta, const_cast<sta::Pin*>(to_pin));
    }

    if (has_from) {
      for (sta::Vertex* from_vertex : from_vertices) {
        sta::VertexOutEdgeIterator edge_iter(from_vertex, graph);
        while (edge_iter.hasNext()) {
          sta::Edge* edge = edge_iter.next();
          if (!has_to
              || std::find(to_vertices.begin(), to_vertices.end(), edge->to(graph))
                     != to_vertices.end()) {
            edges.push_back(edge);
          }
        }
      }
    } else {
      for (sta::Vertex* to_vertex : to_vertices) {
        sta::VertexInEdgeIterator edge_iter(to_vertex, graph);
        while (edge_iter.hasNext()) {
          edges.push_back(edge_iter.next());
        }
      }
    }
    return edges;
  }

  std::vector<std::string> get_timing_edges_py(
      const std::string& from_pin_name,
      const std::string& to_pin_name,
      const std::vector<std::string>& of_objects,
      bool has_of_objects)
  {
    auto* sta = ord::OpenRoad::openRoad()->getSta();
    std::vector<std::string> summaries;

    if (has_of_objects) {
      for (const std::string& object : of_objects) {
        sta::LibertyCell* cell = find_liberty_cell_py(object);
        if (cell == nullptr) {
          continue;
        }
        for (sta::TimingArcSet* arc_set : cell->timingArcSets()) {
          summaries.push_back(sta::format(
              "{} -> {} {} arcs={}",
              liberty_port_full_name_py(arc_set->from()),
              liberty_port_full_name_py(arc_set->to()),
              arc_set->role()->to_string(),
              arc_set->arcCount()));
        }
      }
    }

    for (sta::Edge* edge :
         collect_timing_edges_py(
             sta, from_pin_name, to_pin_name, of_objects, has_of_objects)) {
      summaries.push_back(timing_edge_summary_py(sta, edge));
    }
    return summaries;
  }

  void report_timing_edge_py(sta::dbSta* sta,
                             sta::Edge* edge,
                             bool from_path_name,
                             bool to_path_name,
                             int digits,
                             bool report_variance)
  {
    sta::Graph* graph = sta->ensureGraph();
    sta::Report* report = sta->report();
    report->report("{} -> {} {}{}",
                   timing_vertex_name_py(sta, edge->from(graph), from_path_name),
                   timing_vertex_name_py(sta, edge->to(graph), to_path_name),
                   edge->role()->to_string(),
                   timing_edge_latch_enable_py(sta, edge));

    const std::string disables = timing_edge_disable_reason_py(sta, edge);
    if (!disables.empty()) {
      report->report("  Disabled by {}", disables);
    }

    sta::TimingArcSet* arc_set = edge->timingArcSet();
    sta::FuncExpr* cond = arc_set->cond();
    if (cond != nullptr) {
      report->report("  Condition: {}", cond->to_string());
    }
    if (!arc_set->modeName().empty()) {
      report->report("  Mode: {} {}", arc_set->modeName(), arc_set->modeValue());
    }
    for (sta::TimingArc* arc : arc_set->arcs()) {
      report->report("  {} -> {} {}",
                     arc->fromEdge()->to_string(),
                     arc->toEdge()->to_string(),
                     timing_edge_arc_delays_py(
                         sta, edge, arc, report_variance, digits));
    }
  }

  void report_edges_py(const std::string& from_pin_name,
                       const std::string& to_pin_name,
                       int digits,
                       bool report_variance)
  {
    auto* sta = ord::OpenRoad::openRoad()->getSta();
    const bool has_from = !from_pin_name.empty();
    const bool has_to = !to_pin_name.empty();
    if (!has_from && !has_to) {
      return;
    }

    for (sta::Edge* edge :
         collect_timing_edges_py(sta, from_pin_name, to_pin_name, {}, false)) {
      if (has_from && has_to) {
        const bool wire = edge->role() == sta::TimingRole::wire();
        report_timing_edge_py(sta, edge, !wire, !wire, digits, report_variance);
      } else if (has_from) {
        const bool wire = edge->role() == sta::TimingRole::wire();
        report_timing_edge_py(sta, edge, !wire, true, digits, report_variance);
      } else {
        const bool wire = edge->role() == sta::TimingRole::wire();
        report_timing_edge_py(sta, edge, true, !wire, digits, report_variance);
      }
    }
  }

  std::vector<sta::LibertyPort*> disable_liberty_port_members_py(
      sta::LibertyPort* port)
  {
    std::vector<sta::LibertyPort*> ports;
    if (port == nullptr) {
      ports.push_back(nullptr);
    } else if (port->isBus()) {
      sta::LibertyPortMemberIterator member_iter(port);
      while (member_iter.hasNext()) {
        ports.push_back(member_iter.next());
      }
    } else {
      ports.push_back(port);
    }
    return ports;
  }

  std::vector<sta::LibertyPort*> disable_cell_ports_py(
      sta::LibertyCell* cell,
      const std::string& port_name,
      int msg_id)
  {
    if (port_name.empty()) {
      return {nullptr};
    }
    sta::LibertyPort* port = cell->findLibertyPort(port_name);
    if (port == nullptr) {
      ord::OpenRoad::openRoad()->getLogger()->error(
          utl::STA, msg_id, "pin '{}/{}' not found.", cell->name(), port_name);
    }
    return disable_liberty_port_members_py(port);
  }

  void disable_cell_or_instance_timing_py(sta::dbSta* sta,
                                          sta::LibertyCell* cell,
                                          sta::Instance* inst,
                                          const std::string& from_port,
                                          const std::string& to_port,
                                          bool disable)
  {
    auto* logger = ord::OpenRoad::openRoad()->getLogger();
    sta::Sdc* sdc = sta->cmdSdc();
    if (inst != nullptr && !sta->ensureLinked()->isLeaf(inst)) {
      logger->error(utl::STA,
                    disable ? 430 : 435,
                    "-from/-to hierarchical instance not supported.");
    }
    sta::LibertyCell* owner_cell
        = cell != nullptr ? cell : sta->ensureLinked()->libertyCell(inst);
    for (sta::LibertyPort* from : disable_cell_ports_py(
             owner_cell, from_port, cell != nullptr ? 432 : 431)) {
      for (sta::LibertyPort* to : disable_cell_ports_py(
               owner_cell, to_port, cell != nullptr ? 432 : 431)) {
        if (cell != nullptr) {
          if (disable) {
            sta->disable(cell, from, to, sdc);
          } else {
            sta->removeDisable(cell, from, to, sdc);
          }
        } else {
          if (disable) {
            sta->disable(inst, from, to, sdc);
          } else {
            sta->removeDisable(inst, from, to, sdc);
          }
        }
      }
    }
  }

  std::string strip_timing_vertex_suffix_py(std::string name)
  {
    const std::string driver_suffix = " driver";
    const std::string load_suffix = " load  ";
    if (name.size() >= driver_suffix.size()
        && name.compare(name.size() - driver_suffix.size(),
                        driver_suffix.size(),
                        driver_suffix)
               == 0) {
      name.resize(name.size() - driver_suffix.size());
    } else if (name.size() >= load_suffix.size()
               && name.compare(name.size() - load_suffix.size(),
                               load_suffix.size(),
                               load_suffix)
                      == 0) {
      name.resize(name.size() - load_suffix.size());
    }
    return name;
  }

  bool set_disable_timing_summary_py(sta::dbSta* sta,
                                     const std::string& object,
                                     bool disable)
  {
    const size_t arrow = object.find(" -> ");
    if (arrow == std::string::npos) {
      return false;
    }
    std::string from_name
        = strip_timing_vertex_suffix_py(object.substr(0, arrow));
    std::string rest = object.substr(arrow + 4);
    const size_t to_end = rest.find(' ');
    if (to_end == std::string::npos) {
      return false;
    }
    std::string to_name
        = strip_timing_vertex_suffix_py(rest.substr(0, to_end));
    sta::Sdc* sdc = sta->cmdSdc();
    bool found = false;

    sta::LibertyPort* from_port = find_liberty_port_py(from_name);
    sta::LibertyPort* to_port = find_liberty_port_py(to_name);
    if (from_port != nullptr && to_port != nullptr
        && from_port->libertyCell() == to_port->libertyCell()) {
      for (sta::TimingArcSet* arc_set :
           from_port->libertyCell()->timingArcSets(from_port, to_port)) {
        if (disable) {
          sta->disable(arc_set, sdc);
        } else {
          sta->removeDisable(arc_set, sdc);
        }
        found = true;
      }
      return found;
    }

    sta::PinSet from_pins = find_port_pins_matching_py(sta, from_name);
    sta::PinSet to_pins = find_port_pins_matching_py(sta, to_name);
    if (from_pins.size() != 1 || to_pins.size() != 1) {
      return false;
    }
    for (sta::Edge* edge : collect_timing_edges_py(
             sta, from_name, to_name, {}, false)) {
      if (disable) {
        sta->disable(edge, sdc);
      } else {
        sta->removeDisable(edge, sdc);
      }
      found = true;
    }
    return found;
  }

  void set_disable_timing_py(const std::vector<std::string>& objects,
                             const std::string& from_port,
                             const std::string& to_port,
                             bool disable)
  {
    auto* openroad = ord::OpenRoad::openRoad();
    auto* logger = openroad->getLogger();
    auto* sta = openroad->getSta();
    sta::Sdc* sdc = sta->cmdSdc();
    bool warned_from_to = false;

    for (const std::string& object : objects) {
      if (object.empty()) {
        continue;
      }
      bool found = false;

      if (set_disable_timing_summary_py(sta, object, disable)) {
        found = true;
      }

      if (sta::LibertyCell* cell = find_liberty_cell_py(object)) {
        disable_cell_or_instance_timing_py(
            sta, cell, nullptr, from_port, to_port, disable);
        found = true;
      }
      if (sta::LibertyPort* port = find_liberty_port_py(object)) {
        if ((!from_port.empty() || !to_port.empty()) && !warned_from_to) {
          logger->warn(utl::STA,
                       disable ? 429 : 434,
                       "-from/-to keywords ignored for lib_pin, port and pin "
                       "arguments.");
          warned_from_to = true;
        }
        if (disable) {
          sta->disable(port, sdc);
        } else {
          sta->removeDisable(port, sdc);
        }
        found = true;
      }

      std::vector<sta::Instance*> insts = resolve_instances_py(sta, {object}, true);
      for (sta::Instance* inst : insts) {
        disable_cell_or_instance_timing_py(
            sta, nullptr, inst, from_port, to_port, disable);
        found = true;
      }

      std::vector<sta::Port*> top_ports = resolve_top_ports_py(sta, {object}, true);
      for (sta::Port* port : top_ports) {
        if ((!from_port.empty() || !to_port.empty()) && !warned_from_to) {
          logger->warn(utl::STA,
                       disable ? 429 : 434,
                       "-from/-to keywords ignored for lib_pin, port and pin "
                       "arguments.");
          warned_from_to = true;
        }
        if (disable) {
          sta->disable(port, sdc);
        } else {
          sta->removeDisable(port, sdc);
        }
        found = true;
      }

      if (top_ports.empty()) {
        sta::PinSet pins = find_port_pins_matching_py(sta, object);
        for (const sta::Pin* pin : pins) {
          auto* mutable_pin = const_cast<sta::Pin*>(pin);
          if ((!from_port.empty() || !to_port.empty()) && !warned_from_to) {
            logger->warn(utl::STA,
                         disable ? 429 : 434,
                         "-from/-to keywords ignored for lib_pin, port and pin "
                         "arguments.");
            warned_from_to = true;
          }
          if (disable) {
            sta->disable(mutable_pin, sdc);
          } else {
            sta->removeDisable(mutable_pin, sdc);
          }
          found = true;
        }
      }

      if (!found) {
        logger->warn(utl::STA, 101, "object '{}' not found.", object);
      }
    }
  }

  const sta::TimingRole* assigned_check_role_py(bool setup,
                                                bool hold,
                                                bool recovery,
                                                bool removal)
  {
    auto* logger = ord::OpenRoad::openRoad()->getLogger();
    if (setup) {
      return sta::TimingRole::setup();
    }
    if (hold) {
      return sta::TimingRole::hold();
    }
    if (recovery) {
      return sta::TimingRole::recovery();
    }
    if (removal) {
      return sta::TimingRole::removal();
    }
    logger->error(utl::STA,
                  2513,
                  "set_assigned_check missing -setup|-hold|-recovery|-removal "
                  "check type..");
    return nullptr;
  }

  const sta::RiseFallBoth* assigned_clock_rf_py(const std::string& clock)
  {
    auto* logger = ord::OpenRoad::openRoad()->getLogger();
    if (clock.empty()) {
      return sta::RiseFallBoth::riseFall();
    }
    if (clock == "rise") {
      return sta::RiseFallBoth::rise();
    }
    if (clock == "fall") {
      return sta::RiseFallBoth::fall();
    }
    logger->error(utl::STA, 2511, "set_assigned_check -clock must be rise or fall.");
    return sta::RiseFallBoth::riseFall();
  }

  void check_assigned_delay_cell_pins_py(sta::dbSta* sta,
                                         const sta::PinSet& from_pins,
                                         const sta::PinSet& to_pins)
  {
    if (from_pins.empty()) {
      return;
    }
    sta::Network* network = sta->ensureLinked();
    const sta::Pin* first_pin = *from_pins.begin();
    sta::Instance* inst = network->instance(first_pin);
    for (const sta::Pin* pin : from_pins) {
      if (network->instance(pin) != inst) {
        ord::OpenRoad::openRoad()->getLogger()->error(
            utl::STA,
            2505,
            "set_assigned_delay pin {} is not attached to instance {}.",
            network->pathName(pin),
            network->pathName(inst));
      }
    }
    for (const sta::Pin* pin : to_pins) {
      if (network->instance(pin) != inst) {
        ord::OpenRoad::openRoad()->getLogger()->error(
            utl::STA,
            2506,
            "set_assigned_delay pin {} is not attached to instance {}",
            network->pathName(pin),
            network->pathName(inst));
      }
    }
  }

  bool set_assigned_delay_between_vertices_py(sta::dbSta* sta,
                                              sta::Vertex* from_vertex,
                                              sta::Vertex* to_vertex,
                                              const sta::RiseFallBoth* to_rf,
                                              sta::Scene* scene,
                                              const sta::MinMaxAll* min_max,
                                              double delay)
  {
    bool matched = false;
    sta::Graph* graph = sta->ensureGraph();
    sta::VertexOutEdgeIterator iter(from_vertex, graph);
    while (iter.hasNext()) {
      sta::Edge* edge = iter.next();
      if (edge->to(graph) != to_vertex || edge->role()->isTimingCheck()) {
        continue;
      }
      for (sta::TimingArc* arc : edge->timingArcSet()->arcs()) {
        if (to_rf->matches(arc->toEdge())) {
          sta->setArcDelay(edge, arc, scene, min_max, sta::ArcDelay(delay));
          matched = true;
        }
      }
    }
    return matched;
  }

  bool set_assigned_check_between_vertices_py(sta::dbSta* sta,
                                              sta::Vertex* from_vertex,
                                              const sta::RiseFallBoth* from_rf,
                                              sta::Vertex* to_vertex,
                                              const sta::RiseFallBoth* to_rf,
                                              const sta::TimingRole* role,
                                              sta::Scene* scene,
                                              const sta::MinMaxAll* min_max,
                                              const std::string& cond,
                                              double check_value)
  {
    bool matched = false;
    sta::Graph* graph = sta->ensureGraph();
    sta::VertexOutEdgeIterator iter(from_vertex, graph);
    while (iter.hasNext()) {
      sta::Edge* edge = iter.next();
      if (edge->to(graph) != to_vertex) {
        continue;
      }
      for (sta::TimingArc* arc : edge->timingArcSet()->arcs()) {
        if (from_rf->matches(arc->fromEdge())
            && to_rf->matches(arc->toEdge())
            && arc->role() == role
            && (cond.empty() || arc->set()->sdfCond() == cond)) {
          sta->setArcDelay(edge, arc, scene, min_max, sta::ArcDelay(check_value));
          matched = true;
        }
      }
    }
    return matched;
  }

  void set_assigned_delay_py(bool cell,
                             bool net,
                             const std::vector<std::string>& from_names,
                             const std::vector<std::string>& to_names,
                             const std::string& scene_name,
                             bool rise,
                             bool fall,
                             bool min,
                             bool max,
                             double delay)
  {
    auto* logger = ord::OpenRoad::openRoad()->getLogger();
    auto* sta = ord::OpenRoad::openRoad()->getSta();
    if (cell && net) {
      logger->error(utl::STA,
                    2504,
                    "set_annotated_delay -cell and -net options are mutually "
                    "excluive.");
    }
    if (!cell && !net) {
      logger->error(utl::STA, 2508, "set_assigned_delay -cell or -net required.");
    }

    sta::PinSet from_pins = find_port_pins_py(sta, from_names);
    sta::PinSet to_pins = find_port_pins_py(sta, to_names);
    if (cell) {
      check_assigned_delay_cell_pins_py(sta, from_pins, to_pins);
    }

    sta::Scene* scene = assigned_scene_py(sta, scene_name);
    const sta::RiseFallBoth* to_rf = rise_fall_py(rise, fall);
    const sta::MinMaxAll* min_max = min_max_all_py(min, max);
    double delay_sta = sta->units()->timeUnit()->userToSta(delay);
    bool matched = false;
    for (const sta::Pin* from_pin : from_pins) {
      for (sta::Vertex* from_vertex : pin_vertices_py(sta, from_pin)) {
        for (const sta::Pin* to_pin : to_pins) {
          for (sta::Vertex* to_vertex : pin_vertices_py(sta, to_pin)) {
            matched |= set_assigned_delay_between_vertices_py(
                sta, from_vertex, to_vertex, to_rf, scene, min_max, delay_sta);
          }
        }
      }
    }
    if (!matched) {
      logger->error(utl::STA,
                    2509,
                    "set_assigned_delay no timing arcs found between from/to pins.");
    }
  }

  void set_assigned_check_py(bool setup,
                             bool hold,
                             bool recovery,
                             bool removal,
                             const std::vector<std::string>& from_names,
                             const std::vector<std::string>& to_names,
                             const std::string& scene_name,
                             bool rise,
                             bool fall,
                             bool min,
                             bool max,
                             const std::string& clock,
                             const std::string& cond,
                             double check_value)
  {
    auto* logger = ord::OpenRoad::openRoad()->getLogger();
    auto* sta = ord::OpenRoad::openRoad()->getSta();
    sta::PinSet from_pins = find_port_pins_py(sta, from_names);
    sta::PinSet to_pins = find_port_pins_py(sta, to_names);
    sta::Scene* scene = assigned_scene_py(sta, scene_name);
    const sta::RiseFallBoth* from_rf = assigned_clock_rf_py(clock);
    const sta::RiseFallBoth* to_rf = rise_fall_py(rise, fall);
    const sta::MinMaxAll* min_max = min_max_all_py(min, max);
    const sta::TimingRole* role
        = assigned_check_role_py(setup, hold, recovery, removal);
    double check_sta = sta->units()->timeUnit()->userToSta(check_value);

    bool matched = false;
    for (const sta::Pin* from_pin : from_pins) {
      for (sta::Vertex* from_vertex : pin_vertices_py(sta, from_pin)) {
        for (const sta::Pin* to_pin : to_pins) {
          for (sta::Vertex* to_vertex : pin_vertices_py(sta, to_pin)) {
            matched |= set_assigned_check_between_vertices_py(sta,
                                                              from_vertex,
                                                              from_rf,
                                                              to_vertex,
                                                              to_rf,
                                                              role,
                                                              scene,
                                                              min_max,
                                                              cond,
                                                              check_sta);
          }
        }
      }
    }
    if (!matched) {
      logger->error(utl::STA,
                    2516,
                    "set_assigned_check no check arcs found between from/to pins.");
    }
  }

  void set_assigned_transition_py(const std::vector<std::string>& pin_names,
                                  const std::string& scene_name,
                                  bool rise,
                                  bool fall,
                                  bool min,
                                  bool max,
                                  double slew)
  {
    auto* sta = ord::OpenRoad::openRoad()->getSta();
    sta::Scene* scene = assigned_scene_py(sta, scene_name);
    const sta::RiseFallBoth* rf = rise_fall_py(rise, fall);
    const sta::MinMaxAll* min_max = min_max_all_py(min, max);
    double slew_sta = sta->units()->timeUnit()->userToSta(slew);
    for (const sta::Pin* pin : find_port_pins_py(sta, pin_names)) {
      for (sta::Vertex* vertex : pin_vertices_py(sta, pin)) {
        sta->setAnnotatedSlew(vertex, scene, min_max, rf, slew_sta);
      }
    }
  }

  void unset_timing_derate_py()
  {
    auto* sta = ord::OpenRoad::openRoad()->getSta();
    sta->unsetTimingDerate(sta->cmdSdc());
  }

  void set_clock_transition_py(double transition,
                               const std::vector<std::string>& clock_names,
                               bool rise,
                               bool fall,
                               bool min,
                               bool max)
  {
    auto* openroad = ord::OpenRoad::openRoad();
    auto* sta = openroad->getSta();
    const sta::RiseFallBoth* rf = rise_fall_py(rise, fall);
    const sta::MinMaxAll* min_max = min_max_all_py(min, max);
    for (sta::Clock* clk : resolve_clocks_py(sta, clock_names, false)) {
      if (clk->isVirtual()) {
        openroad->getLogger()->warn(
            utl::STA, 419, "transition time can not be specified for virtual clocks.");
        continue;
      }
      sta->setClockSlew(clk, rf, min_max, transition, sta->cmdSdc());
    }
  }

  void unset_clock_transition_py(const std::vector<std::string>& clock_names)
  {
    auto* sta = ord::OpenRoad::openRoad()->getSta();
    for (sta::Clock* clk : resolve_clocks_py(sta, clock_names, false)) {
      sta->removeClockSlew(clk, sta->cmdSdc());
    }
  }

  void set_max_transition_py(double transition,
                             const std::vector<std::string>& objects,
                             bool clock_path,
                             bool data_path,
                             bool rise,
                             bool fall)
  {
    auto* openroad = ord::OpenRoad::openRoad();
    auto* logger = openroad->getLogger();
    auto* sta = openroad->getSta();
    auto* network = sta->ensureLinked();
    sta::Sdc* sdc = sta->cmdSdc();
    sta::Cell* top_cell = network->cell(network->topInstance());
    const sta::RiseFallBoth* rf = rise_fall_py(rise, fall);
    bool warned_ignored = false;

    std::vector<sta::PathClkOrData> path_types;
    if (!clock_path && !data_path) {
      path_types.push_back(sta::PathClkOrData::clk);
      path_types.push_back(sta::PathClkOrData::data);
    } else {
      if (clock_path) {
        path_types.push_back(sta::PathClkOrData::clk);
      }
      if (data_path) {
        path_types.push_back(sta::PathClkOrData::data);
      }
    }

    for (const std::string& object : objects) {
      if (object.empty()) {
        continue;
      }

      sta::PatternMatch matcher(object, false, false, sta->tclInterp());
      sta::ClockSeq clocks = sdc->findClocksMatching(&matcher);
      if (!clocks.empty()) {
        for (sta::Clock* clk : clocks) {
          for (sta::PathClkOrData path_type : path_types) {
            sta->setSlewLimit(
                clk, rf, path_type, sta::MinMax::max(), transition, sdc);
          }
        }
        continue;
      }

      sta::CellSeq cells = find_cells_matching_py(network, sta, object);
      if (!cells.empty()) {
        if ((clock_path || data_path || rise || fall) && !warned_ignored) {
          logger->warn(
              utl::STA,
              468,
              "-data_path, -clock_path, -rise, -fall ignored for ports and designs.");
          warned_ignored = true;
        }
        for (sta::Cell* cell : cells) {
          sta->setSlewLimit(cell, sta::MinMax::max(), transition, sdc);
        }
        continue;
      }

      sta::PortSeq ports = network->findPortsMatching(top_cell, &matcher);
      if (!ports.empty()) {
        if ((clock_path || data_path || rise || fall) && !warned_ignored) {
          logger->warn(
              utl::STA,
              468,
              "-data_path, -clock_path, -rise, -fall ignored for ports and designs.");
          warned_ignored = true;
        }
        for (const sta::Port* port : ports) {
          sta->setSlewLimit(
              const_cast<sta::Port*>(port), sta::MinMax::max(), transition, sdc);
        }
        continue;
      }

      logger->warn(utl::STA, 101, "object '{}' not found.", object);
    }
  }

  void set_min_pulse_width_py(double min_width,
                              const std::vector<std::string>& objects,
                              bool low,
                              bool high)
  {
    auto* openroad = ord::OpenRoad::openRoad();
    auto* logger = openroad->getLogger();
    auto* sta = openroad->getSta();
    auto* network = sta->ensureLinked();
    sta::Sdc* sdc = sta->cmdSdc();
    const sta::RiseFallBoth* rf = rise_fall_py(high, low);

    if (objects.empty()) {
      sta->setMinPulseWidth(rf, min_width, sdc);
      return;
    }

    for (const std::string& object : objects) {
      if (object.empty()) {
        continue;
      }

      sta::PatternMatch matcher(object, false, false, sta->tclInterp());
      sta::ClockSeq clocks = sdc->findClocksMatching(&matcher);
      if (!clocks.empty()) {
        for (const sta::Clock* clk : clocks) {
          sta->setMinPulseWidth(clk, rf, min_width, sdc);
        }
        continue;
      }

      sta::InstanceSeq instances
          = network->findInstancesMatching(sta->currentInstance(), &matcher);
      if (!instances.empty()) {
        for (const sta::Instance* inst : instances) {
          sta->setMinPulseWidth(inst, rf, min_width, sdc);
        }
        continue;
      }

      sta::PinSeq pins = network->findPinsMatching(sta->currentInstance(), &matcher);
      if (!pins.empty()) {
        for (const sta::Pin* pin : pins) {
          sta->setMinPulseWidth(pin, rf, min_width, sdc);
        }
        continue;
      }

      logger->warn(utl::STA, 101, "object '{}' not found.", object);
    }
  }

  void set_clock_groups_py(const std::string& name,
                           bool logically_exclusive,
                           bool physically_exclusive,
                           bool asynchronous,
                           bool allow_paths,
                           const std::string& comment,
                           const std::vector<std::string>& group_patterns,
                           const std::vector<int>& group_sizes)
  {
    auto* sta = ord::OpenRoad::openRoad()->getSta();
    sta::Sdc* sdc = sta->cmdSdc();
    sta::ClockGroups* clk_groups = sta->makeClockGroups(name,
                                                        logically_exclusive,
                                                        physically_exclusive,
                                                        asynchronous,
                                                        allow_paths,
                                                        comment,
                                                        sdc);
    size_t offset = 0;
    for (int group_size : group_sizes) {
      std::vector<std::string> group;
      for (int i = 0; i < group_size && offset < group_patterns.size(); i++) {
        group.push_back(group_patterns[offset]);
        offset++;
      }
      sta::ClockSet clocks;
      for (sta::Clock* clk : resolve_clocks_py(sta, group, false)) {
        clocks.insert(clk);
      }
      if (!clocks.empty()) {
        sta->makeClockGroup(clk_groups, &clocks, sdc);
      }
    }
  }

  void unset_clock_groups_py(const std::vector<std::string>& names,
                             bool all,
                             bool logically_exclusive,
                             bool physically_exclusive,
                             bool asynchronous)
  {
    auto* sta = ord::OpenRoad::openRoad()->getSta();
    sta::Sdc* sdc = sta->cmdSdc();
    if (all) {
      if (logically_exclusive) {
        sta->removeClockGroupsLogicallyExclusive(sdc);
      } else if (physically_exclusive) {
        sta->removeClockGroupsPhysicallyExclusive(sdc);
      } else if (asynchronous) {
        sta->removeClockGroupsAsynchronous(sdc);
      }
      return;
    }
    for (const std::string& name : names) {
      if (logically_exclusive) {
        sta->removeClockGroupsLogicallyExclusive(name, sdc);
      } else if (physically_exclusive) {
        sta->removeClockGroupsPhysicallyExclusive(name, sdc);
      } else if (asynchronous) {
        sta->removeClockGroupsAsynchronous(name, sdc);
      }
    }
  }

  const sta::SetupHold* setup_hold_py(bool setup)
  {
    return setup ? sta::MinMax::max() : sta::MinMax::min();
  }

  sta::LogicValue clock_gating_active_value_py(int active_value)
  {
    if (active_value == 0) {
      return sta::LogicValue::zero;
    }
    if (active_value == 1) {
      return sta::LogicValue::one;
    }
    return sta::LogicValue::unknown;
  }

  void set_clock_gating_check_py(double margin,
                                 bool setup,
                                 const std::vector<std::string>& objects,
                                 bool rise,
                                 bool fall,
                                 int active_value)
  {
    auto* openroad = ord::OpenRoad::openRoad();
    auto* sta = openroad->getSta();
    auto* logger = openroad->getLogger();
    auto* network = sta->ensureLinked();
    sta::Sdc* sdc = sta->cmdSdc();
    const sta::RiseFallBoth* rf = rise_fall_py(rise, fall);
    const sta::SetupHold* setup_hold = setup_hold_py(setup);

    if (objects.empty()) {
      if (active_value != -1) {
        logger->error(
            utl::STA, 398, "-high and -low only permitted for pins and instances.");
      }
      sta->setClockGatingCheck(rf, setup_hold, margin, sdc);
      return;
    }

    sta::LogicValue active = clock_gating_active_value_py(active_value);
    for (const std::string& object : objects) {
      if (object.empty()) {
        continue;
      }

      sta::PatternMatch matcher(object, false, false, sta->tclInterp());
      sta::ClockSeq clocks = sdc->findClocksMatching(&matcher);
      sta::InstanceSeq instances
          = network->findInstancesMatching(sta->currentInstance(), &matcher);
      sta::PinSet pins = find_port_pins_matching_py(sta, object);

      if (!clocks.empty() && active_value != -1) {
        logger->error(
            utl::STA, 399, "-high and -low only permitted for pins and instances.");
      }
      if (clocks.empty() && instances.empty() && pins.empty()) {
        logger->warn(utl::STA, 101, "object '{}' not found.", object);
      }

      for (sta::Clock* clk : clocks) {
        sta->setClockGatingCheck(clk, rf, setup_hold, margin, sdc);
      }
      for (const sta::Pin* pin : pins) {
        sta->setClockGatingCheck(
            const_cast<sta::Pin*>(pin), rf, setup_hold, margin, active, sdc);
      }
      for (const sta::Instance* inst : instances) {
        sta->setClockGatingCheck(const_cast<sta::Instance*>(inst),
                                 rf,
                                 setup_hold,
                                 margin,
                                 active,
                                 sdc);
      }
    }
  }

  void set_clock_sense_py(const std::vector<std::string>& pin_names,
                          const std::vector<std::string>& clock_names,
                          bool positive,
                          bool negative,
                          bool stop_propagation)
  {
    auto* openroad = ord::OpenRoad::openRoad();
    auto* sta = openroad->getSta();
    auto* network = sta->ensureLinked();
    sta::Sdc* sdc = sta->cmdSdc();
    sta::PinSet pins = find_port_pins_py(sta, pin_names);
    sta::ClockSet clocks;
    for (sta::Clock* clk : resolve_clocks_py(sta, clock_names, false)) {
      clocks.insert(clk);
    }
    for (const sta::Pin* pin : pins) {
      if (network->isHierarchical(pin)) {
        openroad->getLogger()->warn(utl::STA,
                                    418,
                                    "hierarchical pin '{}' not supported.",
                                    network->pathName(pin));
      }
    }
    if (positive) {
      sta->setClockSense(&pins, &clocks, sta::ClockSense::positive, sdc);
    } else if (negative) {
      sta->setClockSense(&pins, &clocks, sta::ClockSense::negative, sdc);
    } else if (stop_propagation) {
      sta->setClockSense(&pins, &clocks, sta::ClockSense::stop, sdc);
    } else {
      openroad->getLogger()->error(utl::STA, 2123, "unknown clock sense");
    }
  }

  std::vector<std::string> get_clocks_py(
      const std::vector<std::string>& patterns,
      bool regexp,
      bool nocase,
      bool quiet)
  {
    auto* openroad = ord::OpenRoad::openRoad();
    auto* sta = openroad->getSta();
    sta::Sdc* sdc = sta->cmdSdc();
    std::vector<std::string> names;
    for (const std::string& pattern : patterns) {
      if (pattern.empty()) {
        continue;
      }
      sta::PatternMatch matcher(pattern, regexp, nocase, sta->tclInterp());
      sta::ClockSeq matches = sdc->findClocksMatching(&matcher);
      if (matches.empty() && !quiet) {
        openroad->getLogger()->warn(
            utl::STA, 351, "clock '{}' not found.", pattern);
      }
      for (sta::Clock* clk : matches) {
        names.push_back(clk->name());
      }
    }
    return names;
  }

  std::vector<std::string> all_clocks_py()
  {
    std::vector<std::string> patterns{"*"};
    return get_clocks_py(patterns, false, false, true);
  }

  int delete_clocks_py(const std::vector<std::string>& patterns,
                       bool all,
                       bool generated_only)
  {
    auto* sta = ord::OpenRoad::openRoad()->getSta();
    sta::Sdc* sdc = sta->cmdSdc();
    std::vector<sta::Clock*> clocks;
    if (all) {
      for (sta::Clock* clk : sdc->clocks()) {
        clocks.push_back(clk);
      }
    } else {
      for (const std::string& pattern : patterns) {
        if (pattern.empty()) {
          continue;
        }
        sta::PatternMatch matcher(pattern, false, false, sta->tclInterp());
        sta::ClockSeq matches = sdc->findClocksMatching(&matcher);
        for (sta::Clock* clk : matches) {
          clocks.push_back(clk);
        }
      }
    }

    int removed = 0;
    std::set<sta::Clock*> seen;
    for (sta::Clock* clk : clocks) {
      if (clk == nullptr || seen.find(clk) != seen.end()) {
        continue;
      }
      seen.insert(clk);
      if (generated_only && !clk->isGenerated()) {
        continue;
      }
      sta->removeClock(clk, sdc);
      removed++;
    }
    return removed;
  }

  std::string liberty_cell_full_name_py(const sta::LibertyCell* cell)
  {
    if (cell == nullptr) {
      return "";
    }
    const sta::LibertyLibrary* lib = cell->libertyLibrary();
    if (lib == nullptr) {
      return cell->name();
    }
    return std::string(lib->name()) + "/" + cell->name();
  }

  std::string liberty_port_full_name_py(const sta::LibertyPort* port)
  {
    if (port == nullptr) {
      return "";
    }
    sta::LibertyCell* cell = port->libertyCell();
    if (cell == nullptr) {
      return port->name();
    }
    return liberty_cell_full_name_py(cell) + "/" + port->name();
  }

  sta::LibertyLibrary* find_liberty_library_py(const std::string& name)
  {
    auto* sta = ord::OpenRoad::openRoad()->getSta();
    auto* network = sta->ensureLinked();
    sta::LibertyLibraryIterator* iter = network->libertyLibraryIterator();
    while (iter->hasNext()) {
      sta::LibertyLibrary* lib = iter->next();
      if (lib->name() == name) {
        delete iter;
        return lib;
      }
    }
    delete iter;
    return nullptr;
  }

  sta::LibertyCell* find_liberty_cell_py(const std::string& name)
  {
    auto* sta = ord::OpenRoad::openRoad()->getSta();
    auto* network = sta->ensureLinked();
    const size_t slash = name.find('/');
    if (slash != std::string::npos) {
      sta::LibertyLibrary* lib = find_liberty_library_py(name.substr(0, slash));
      if (lib == nullptr) {
        return nullptr;
      }
      return lib->findLibertyCell(name.substr(slash + 1));
    }
    return network->findLibertyCell(name);
  }

  sta::LibertyPort* find_liberty_port_py(const std::string& name)
  {
    const size_t port_slash = name.rfind('/');
    if (port_slash == std::string::npos) {
      return nullptr;
    }
    sta::LibertyCell* cell = find_liberty_cell_py(name.substr(0, port_slash));
    if (cell == nullptr) {
      return nullptr;
    }
    return cell->findLibertyPort(name.substr(port_slash + 1));
  }

  std::pair<sta::Instance*, std::string> network_edit_parent_leaf_py(
      sta::Network* network,
      const std::string& path,
      bool fallback_to_top)
  {
    std::string parent_path;
    std::string leaf_name;
    network->pathNameLast(path, parent_path, leaf_name);
    if (parent_path.empty() || leaf_name.empty()) {
      return {network->topInstance(), path};
    }

    sta::Instance* parent = network->findInstance(parent_path);
    if (parent == nullptr && fallback_to_top) {
      return {network->topInstance(), path};
    }
    return {parent, leaf_name};
  }

  bool network_edit_find_connect_pin_py(sta::Network* network,
                                        const std::string& pin_path,
                                        sta::Instance*& inst,
                                        sta::Port*& port,
                                        sta::Pin*& pin)
  {
    std::string inst_path;
    std::string port_name;
    network->pathNameLast(pin_path, inst_path, port_name);
    if (inst_path.empty() || port_name.empty()) {
      inst = network->topInstance();
      port_name = pin_path;
    } else {
      inst = network->findInstance(inst_path);
      if (inst == nullptr) {
        return false;
      }
    }
    sta::Cell* cell = network->cell(inst);
    port = network->findPort(cell, port_name);
    if (port == nullptr) {
      return false;
    }
    pin = network->findPin(inst, port);
    return true;
  }

  std::string make_instance_py(const std::string& inst_path,
                               const std::string& lib_cell_name)
  {
    auto* openroad = ord::OpenRoad::openRoad();
    auto* sta = openroad->getSta();
    auto* network = sta->ensureLinked();
    sta::LibertyCell* lib_cell = find_liberty_cell_py(lib_cell_name);
    if (lib_cell == nullptr) {
      openroad->getLogger()->warn(
          utl::STA, 2210, "liberty cell '{}' not found.", lib_cell_name);
      return "";
    }
    auto [parent, inst_name]
        = network_edit_parent_leaf_py(network, inst_path, true);
    sta::Instance* inst = sta->makeInstance(inst_name.c_str(), lib_cell, parent);
    return inst == nullptr ? "" : network->pathName(inst);
  }

  std::string make_net_py(const std::string& net_path)
  {
    auto* sta = ord::OpenRoad::openRoad()->getSta();
    auto* network = sta->ensureLinked();
    auto [parent, net_name] = network_edit_parent_leaf_py(network, net_path, false);
    if (parent == nullptr) {
      return "";
    }
    sta::Net* net = sta->makeNet(net_name.c_str(), parent);
    return net == nullptr ? "" : network->pathName(net);
  }

  std::string make_port_py(const std::string& port_name,
                           const std::string& direction_name)
  {
    auto* openroad = ord::OpenRoad::openRoad();
    sta::PortDirection* direction
        = sta::PortDirection::find(direction_name.c_str());
    if (direction == nullptr) {
      openroad->getLogger()->error(
          utl::STA, 2211, "port direction '{}' not found.", direction_name);
    }
    openroad->getSta()->makePortPin(port_name.c_str(), direction);
    return port_name;
  }

  bool connect_pin_py(const std::string& net_name,
                      const std::string& pin_name)
  {
    auto* sta = ord::OpenRoad::openRoad()->getSta();
    auto* network = sta->ensureLinked();
    sta::Net* net = network->findNet(net_name);
    if (net == nullptr) {
      return false;
    }

    sta::Instance* inst = nullptr;
    sta::Port* port = nullptr;
    sta::Pin* pin = nullptr;
    if (!network_edit_find_connect_pin_py(network, pin_name, inst, port, pin)) {
      return false;
    }
    if (pin != nullptr && !network->isHierarchical(pin)
        && network->net(pin) != nullptr) {
      return false;
    }

    sta->connectPin(inst, port, net);
    return true;
  }

  bool disconnect_pin_py(const std::string& net_name,
                         const std::string& pin_name)
  {
    auto* sta = ord::OpenRoad::openRoad()->getSta();
    auto* network = sta->ensureLinked();
    sta::Net* net = network->findNet(net_name);
    if (net == nullptr) {
      return false;
    }

    if (pin_name == "-all") {
      std::vector<const sta::Pin*> pins;
      sta::NetConnectedPinIterator* iter = network->connectedPinIterator(net);
      while (iter->hasNext()) {
        pins.push_back(iter->next());
      }
      delete iter;
      for (const sta::Pin* pin : pins) {
        sta->disconnectPin(const_cast<sta::Pin*>(pin));
      }
      return true;
    }

    sta::Pin* pin = network->findPin(pin_name);
    if (pin == nullptr) {
      return false;
    }
    sta->disconnectPin(pin);
    return true;
  }

  bool delete_instance_py(const std::string& inst_name)
  {
    auto* sta = ord::OpenRoad::openRoad()->getSta();
    auto* network = sta->ensureLinked();
    sta::Instance* inst = network->findInstance(inst_name);
    if (inst == nullptr) {
      return false;
    }
    sta->deleteInstance(inst);
    return true;
  }

  bool delete_net_py(const std::string& net_name)
  {
    auto* sta = ord::OpenRoad::openRoad()->getSta();
    auto* network = sta->ensureLinked();
    sta::Net* net = network->findNet(net_name);
    if (net == nullptr) {
      return false;
    }
    sta->deleteNet(net);
    return true;
  }

  bool replace_cell_py(const std::string& inst_name,
                       const std::string& lib_cell_name)
  {
    auto* openroad = ord::OpenRoad::openRoad();
    auto* sta = openroad->getSta();
    auto* network = sta->ensureLinked();
    sta::LibertyCell* lib_cell = find_liberty_cell_py(lib_cell_name);
    if (lib_cell == nullptr) {
      openroad->getLogger()->warn(
          utl::STA, 2212, "liberty cell '{}' not found.", lib_cell_name);
      return false;
    }
    sta::Instance* inst = network->findInstance(inst_name);
    if (inst == nullptr) {
      openroad->getLogger()->error(
          utl::STA, 2213, "instance '{}' not found.", inst_name);
    }
    sta::LibertyCell* inst_cell = network->libertyCell(inst);
    if (inst_cell == nullptr || !sta::equivCellPorts(inst_cell, lib_cell)) {
      return false;
    }
    sta->replaceCell(inst, lib_cell);
    return true;
  }

  std::string insert_buffer_py(const char* net_name,
                               const std::vector<std::string>& load_pin_names,
                               sta::LibertyCell* buffer_cell,
                               double x,
                               double y,
                               bool has_loc,
                               const char* new_buf_base_name,
                               const char* new_net_base_name,
                               bool loads_on_diff_nets)
  {
    auto* openroad = ord::OpenRoad::openRoad();
    auto* logger = openroad->getLogger();
    auto* sta = openroad->getSta();
    auto* network = sta->ensureLinked();
    auto* resizer = openroad->getResizer();

    const bool has_net = net_name != nullptr && std::strlen(net_name) > 0;
    const bool has_loads = !load_pin_names.empty();
    if (!has_net && !has_loads) {
      logger->error(utl::RSZ,
                    3011,
                    "One of -net or -load_pins must be specified.");
    }
    if (buffer_cell == nullptr) {
      logger->error(
          utl::RSZ, 3012, "Specify a buffer cell with -buffer_cell.");
    }

    sta::Net* net = nullptr;
    if (has_net) {
      net = network->findNet(net_name);
      if (net == nullptr) {
        logger->error(utl::STA, 152, "net '{}' not found.", net_name);
      }
    }

    odb::Point loc;
    odb::Point* loc_ptr = nullptr;
    if (has_loc) {
      if (!openroad->unitsInitialized()) {
        logger->error(utl::ORD,
                      13,
                      "Command units uninitialized. Use the read_liberty or "
                      "set_cmd_units command to set units.");
      }
      auto* units = sta->units();
      loc = odb::Point(
          resizer->metersToDbu(units->distanceUnit()->userToSta(x)),
          resizer->metersToDbu(units->distanceUnit()->userToSta(y)));
      loc_ptr = &loc;
    }

    const char* buf_name
        = (new_buf_base_name != nullptr && std::strlen(new_buf_base_name) > 0)
              ? new_buf_base_name
              : nullptr;
    const char* inserted_net_name
        = (new_net_base_name != nullptr && std::strlen(new_net_base_name) > 0)
              ? new_net_base_name
              : nullptr;

    resizer->initBlock();
    est::IncrementalParasiticsGuard guard(resizer->getEstimateParasitics());

    sta::Instance* inst = nullptr;
    if (has_loads) {
      sta::PinSet loads = find_port_pins_py(sta, load_pin_names);
      if (loads.size() == 1) {
        if (has_net) {
          logger->warn(
              utl::RSZ,
              69,
              "-net argument is ignored if there is only one load pin.");
        }
        sta::Pin* load_pin = const_cast<sta::Pin*>(*loads.begin());
        inst = resizer->insertBufferBeforeLoad(
            load_pin,
            buffer_cell,
            loc_ptr,
            buf_name,
            inserted_net_name,
            odb::dbNameUniquifyType::ALWAYS);
      } else {
        inst = resizer->insertBufferBeforeLoads(
            net,
            &loads,
            buffer_cell,
            loc_ptr,
            buf_name,
            inserted_net_name,
            odb::dbNameUniquifyType::ALWAYS,
            loads_on_diff_nets);
      }
    } else {
      inst = resizer->insertBufferAfterDriver(
          net,
          buffer_cell,
          loc_ptr,
          buf_name,
          inserted_net_name,
          odb::dbNameUniquifyType::ALWAYS);
    }

    return inst == nullptr ? "" : network->pathName(inst);
  }

  std::vector<std::string> get_cells_py(
      const std::vector<std::string>& patterns,
      bool hierarchical,
      bool regexp,
      bool nocase,
      bool quiet)
  {
    auto* openroad = ord::OpenRoad::openRoad();
    auto* sta = openroad->getSta();
    auto* network = sta->ensureLinked();
    std::vector<std::string> names;
    for (const std::string& pattern : patterns) {
      if (pattern.empty()) {
        continue;
      }
      sta::PatternMatch matcher(pattern, regexp, nocase, sta->tclInterp());
      sta::InstanceSeq matches
          = hierarchical
                ? network->findInstancesHierMatching(sta->currentInstance(), &matcher)
                : network->findInstancesMatching(sta->currentInstance(), &matcher);
      if (matches.empty() && !quiet) {
        openroad->getLogger()->warn(
            utl::STA, 349, "instance '{}' not found.", pattern);
      }
      for (const sta::Instance* inst : matches) {
        names.push_back(network->pathName(inst));
      }
    }
    return names;
  }

  std::vector<std::string> get_lib_cells_py(
      const std::vector<std::string>& patterns,
      bool regexp,
      bool nocase,
      bool quiet)
  {
    auto* openroad = ord::OpenRoad::openRoad();
    auto* sta = openroad->getSta();
    auto* network = sta->ensureLinked();
    std::vector<std::string> names;
    for (const std::string& pattern : patterns) {
      if (pattern.empty()) {
        continue;
      }
      std::string lib_pattern = "*";
      std::string cell_pattern = pattern;
      const size_t slash = pattern.find('/');
      if (slash != std::string::npos) {
        lib_pattern = pattern.substr(0, slash);
        cell_pattern = pattern.substr(slash + 1);
      }
      sta::PatternMatch lib_matcher(lib_pattern, regexp, nocase, sta->tclInterp());
      bool found_lib = false;
      bool found_cell = false;
      sta::LibertyLibraryIterator* iter = network->libertyLibraryIterator();
      while (iter->hasNext()) {
        sta::LibertyLibrary* lib = iter->next();
        if (!lib_matcher.match(lib->name())) {
          continue;
        }
        found_lib = true;
        sta::PatternMatch cell_matcher(
            cell_pattern, regexp, nocase, sta->tclInterp());
        sta::LibertyCellSeq matches = lib->findLibertyCellsMatching(&cell_matcher);
        for (sta::LibertyCell* cell : matches) {
          names.push_back(liberty_cell_full_name_py(cell));
          found_cell = true;
        }
      }
      delete iter;
      if (!found_lib && !quiet) {
        openroad->getLogger()->warn(
            utl::STA, 353, "library '{}' not found.", lib_pattern);
      } else if (!found_cell && !quiet) {
        openroad->getLogger()->warn(
            utl::STA, 354, "cell '{}' not found.", cell_pattern);
      }
    }
    return names;
  }

  std::vector<std::string> get_lib_pins_py(
      const std::vector<std::string>& patterns,
      bool regexp,
      bool nocase,
      bool quiet)
  {
    auto* openroad = ord::OpenRoad::openRoad();
    auto* sta = openroad->getSta();
    auto* network = sta->ensureLinked();
    std::vector<std::string> names;
    for (const std::string& pattern : patterns) {
      if (pattern.empty()) {
        continue;
      }

      std::string lib_pattern = "*";
      std::string cell_pattern = "*";
      std::string port_pattern = pattern;
      const size_t first_slash = pattern.find('/');
      if (first_slash != std::string::npos) {
        lib_pattern = pattern.substr(0, first_slash);
        const std::string rest = pattern.substr(first_slash + 1);
        const size_t second_slash = rest.find('/');
        if (second_slash != std::string::npos) {
          cell_pattern = rest.substr(0, second_slash);
          port_pattern = rest.substr(second_slash + 1);
        } else {
          cell_pattern = rest;
          port_pattern = "*";
        }
      }

      sta::PatternMatch lib_matcher(lib_pattern, regexp, nocase, sta->tclInterp());
      bool found_lib = false;
      bool found_cell = false;
      bool found_port = false;
      sta::LibertyLibraryIterator* iter = network->libertyLibraryIterator();
      while (iter->hasNext()) {
        sta::LibertyLibrary* lib = iter->next();
        if (!lib_matcher.match(lib->name())) {
          continue;
        }
        found_lib = true;

        sta::PatternMatch cell_matcher(
            cell_pattern, regexp, nocase, sta->tclInterp());
        sta::LibertyCellSeq cell_matches
            = lib->findLibertyCellsMatching(&cell_matcher);
        for (sta::LibertyCell* cell : cell_matches) {
          found_cell = true;
          sta::PatternMatch port_matcher(
              port_pattern, regexp, nocase, sta->tclInterp());
          sta::LibertyPortSeq port_matches
              = cell->findLibertyPortsMatching(&port_matcher);
          for (sta::LibertyPort* port : port_matches) {
            names.push_back(liberty_port_full_name_py(port));
            found_port = true;
          }
        }
      }
      delete iter;

      if (!found_lib && !quiet) {
        openroad->getLogger()->warn(
            utl::STA, 373, "library '{}' not found.", lib_pattern);
      } else if (!found_cell && !quiet) {
        openroad->getLogger()->warn(
            utl::STA, 374, "cell '{}' not found.", cell_pattern);
      } else if (!found_port && !quiet) {
        openroad->getLogger()->warn(
            utl::STA, 375, "liberty port '{}' not found.", port_pattern);
      }
    }
    return names;
  }

  std::vector<std::string> get_libs_py(
      const std::vector<std::string>& patterns,
      bool regexp,
      bool nocase,
      bool quiet)
  {
    auto* openroad = ord::OpenRoad::openRoad();
    auto* sta = openroad->getSta();
    auto* network = sta->ensureLinked();
    std::vector<std::string> names;
    for (const std::string& pattern : patterns) {
      if (pattern.empty()) {
        continue;
      }
      std::string lib_pattern = pattern;
      const size_t db_ix = lib_pattern.rfind(".db:");
      if (db_ix != std::string::npos) {
        lib_pattern = lib_pattern.substr(db_ix + 4);
      }
      sta::PatternMatch matcher(lib_pattern, regexp, nocase, sta->tclInterp());
      bool found = false;
      sta::LibertyLibraryIterator* iter = network->libertyLibraryIterator();
      while (iter->hasNext()) {
        sta::LibertyLibrary* lib = iter->next();
        if (matcher.match(lib->name())) {
          names.push_back(lib->name());
          found = true;
        }
      }
      delete iter;
      if (!found && !quiet) {
        openroad->getLogger()->warn(
            utl::STA, 359, "library '{}' not found.", pattern);
      }
    }
    return names;
  }

  std::vector<std::string> property_value_strings_py(
      const sta::PropertyValue& value,
      const sta::Network* network)
  {
    std::vector<std::string> values;
    switch (value.type()) {
      case sta::PropertyValue::Type::none:
        break;
      case sta::PropertyValue::Type::pins:
        if (value.pins() != nullptr) {
          for (const sta::Pin* pin : *value.pins()) {
            values.push_back(network->pathName(pin));
          }
        }
        break;
      case sta::PropertyValue::Type::clks:
        if (value.clocks() != nullptr) {
          for (const sta::Clock* clk : *value.clocks()) {
            values.push_back(clk->name());
          }
        }
        break;
      case sta::PropertyValue::Type::liberty_cell:
        values.push_back(liberty_cell_full_name_py(value.libertyCell()));
        break;
      case sta::PropertyValue::Type::liberty_port:
        values.push_back(liberty_port_full_name_py(value.libertyPort()));
        break;
      default:
        values.push_back(value.to_string(network));
        break;
    }
    return values;
  }

  std::vector<std::string> get_property_py(const std::string& object_name,
                                           const std::string& property,
                                           const std::string& object_type,
                                           bool quiet)
  {
    auto* openroad = ord::OpenRoad::openRoad();
    auto* sta = openroad->getSta();
    auto* network = sta->ensureLinked();
    auto& properties = sta->properties();

    auto not_found = [&]() -> std::vector<std::string> {
      if (!quiet) {
        openroad->getLogger()->error(
            utl::STA, 2206, "object '{}' not found.", object_name);
      }
      return {};
    };

    if (object_type == "clock" || object_type.empty()) {
      sta::Clock* clk = sta->cmdSdc()->findClock(object_name);
      if (clk != nullptr) {
        return property_value_strings_py(
            properties.getProperty(clk, property), network);
      }
      if (object_type == "clock") {
        return not_found();
      }
    }
    if (object_type == "liberty_cell" || object_type == "lib_cell"
        || object_type.empty()) {
      sta::LibertyCell* cell = find_liberty_cell_py(object_name);
      if (cell != nullptr) {
        return property_value_strings_py(
            properties.getProperty(cell, property), network);
      }
      if (object_type == "liberty_cell" || object_type == "lib_cell") {
        return not_found();
      }
    }
    if (object_type == "liberty_port" || object_type == "lib_pin"
        || object_type == "liberty_pin" || object_type.empty()) {
      sta::LibertyPort* port = find_liberty_port_py(object_name);
      if (port != nullptr) {
        return property_value_strings_py(
            properties.getProperty(port, property), network);
      }
      if (object_type == "liberty_port" || object_type == "lib_pin"
          || object_type == "liberty_pin") {
        return not_found();
      }
    }
    if (object_type == "library" || object_type == "lib"
        || object_type == "liberty_library" || object_type.empty()) {
      sta::LibertyLibrary* lib = find_liberty_library_py(object_name);
      if (lib != nullptr) {
        return property_value_strings_py(
            properties.getProperty(lib, property), network);
      }
      if (object_type == "library" || object_type == "lib"
          || object_type == "liberty_library") {
        return not_found();
      }
    }
    if (object_type == "instance" || object_type == "cell"
        || object_type.empty()) {
      sta::Instance* inst = network->findInstance(object_name);
      if (inst != nullptr) {
        return property_value_strings_py(
            properties.getProperty(inst, property), network);
      }
      if (object_type == "instance" || object_type == "cell") {
        return not_found();
      }
    }
    if (object_type == "pin" || object_type.empty()) {
      sta::Pin* pin = network->findPin(object_name);
      if (pin != nullptr) {
        return property_value_strings_py(
            properties.getProperty(pin, property), network);
      }
      if (object_type == "pin") {
        return not_found();
      }
    }
    if (object_type == "net" || object_type.empty()) {
      sta::Net* net = network->findNet(object_name);
      if (net != nullptr) {
        return property_value_strings_py(
            properties.getProperty(net, property), network);
      }
      if (object_type == "net") {
        return not_found();
      }
    }
    if (object_type == "port" || object_type.empty()) {
      sta::Cell* top_cell = network->cell(network->topInstance());
      sta::Port* port = network->findPort(top_cell, object_name);
      if (port != nullptr) {
        return property_value_strings_py(
            properties.getProperty(port, property), network);
      }
      if (object_type == "port") {
        return not_found();
      }
    }
    return not_found();
  }

  std::string get_name_py(const std::string& object_name,
                          const std::string& object_type)
  {
    std::vector<std::string> values
        = get_property_py(object_name, "name", object_type, false);
    return values.empty() ? "" : values.front();
  }

  std::string get_full_name_py(const std::string& object_name,
                               const std::string& object_type)
  {
    std::vector<std::string> values
        = get_property_py(object_name, "full_name", object_type, false);
    return values.empty() ? "" : values.front();
  }

  const sta::RiseFallBoth* rise_fall_py(bool rise, bool fall)
  {
    if (rise && !fall) {
      return sta::RiseFallBoth::rise();
    }
    if (fall && !rise) {
      return sta::RiseFallBoth::fall();
    }
    return sta::RiseFallBoth::riseFall();
  }

  const sta::MinMaxAll* min_max_all_py(bool min, bool max)
  {
    if (min && !max) {
      return sta::MinMaxAll::min();
    }
    if (max && !min) {
      return sta::MinMaxAll::max();
    }
    return sta::MinMaxAll::all();
  }

  const sta::MinMax* report_min_max_py(bool min, bool max)
  {
    if (min && !max) {
      return sta::MinMax::min();
    }
    return sta::MinMax::max();
  }

  bool read_sta_spef_py(const char* filename,
                        const char* name,
                        const char* corner,
                        const char* path,
                        bool min,
                        bool max,
                        bool pin_cap_included,
                        bool keep_coupling_caps,
                        float coupling_cap_factor,
                        bool reduce)
  {
    auto* openroad = ord::OpenRoad::openRoad();
    auto* logger = openroad->getLogger();
    auto* sta = openroad->getSta();
    auto* network = sta->ensureLinked();

    sta::Instance* instance = network->topInstance();
    if (path != nullptr && std::strlen(path) != 0) {
      instance = network->findInstance(path);
      if (instance == nullptr) {
        logger->error(utl::STA, 276, "path instance '{}' not found.", path);
      }
    }

    sta::Scene* scene = nullptr;
    if (corner != nullptr && std::strlen(corner) != 0) {
      scene = sta->findScene(corner);
      if (scene == nullptr) {
        logger->error(utl::STA, 576, "corner '{}' not found.", corner);
      }
    }

    if (coupling_cap_factor <= 0.0) {
      logger->error(utl::STA,
                    578,
                    "-coupling_reduction_factor must be positive.");
    }

    return sta->readSpef(name == nullptr ? "" : name,
                         filename == nullptr ? "" : filename,
                         instance,
                         scene,
                         min_max_all_py(min, max),
                         pin_cap_included,
                         keep_coupling_caps,
                         coupling_cap_factor,
                         reduce);
  }

  sta::Clock* find_clock_warn_py(sta::dbSta* sta,
                                 const std::string& clock_name)
  {
    if (clock_name.empty()) {
      return nullptr;
    }
    sta::Clock* clk = sta->cmdSdc()->findClock(clock_name);
    if (clk == nullptr) {
      ord::OpenRoad::openRoad()->getLogger()->warn(
          utl::STA, 138, "clock arg '{}' clock not found.", clock_name);
    }
    return clk;
  }

  const sta::RiseFall* clock_rise_fall_py(bool clock_fall)
  {
    return clock_fall ? sta::RiseFall::fall() : sta::RiseFall::rise();
  }

  const sta::Pin* single_port_pin_error_py(sta::dbSta* sta,
                                           const std::string& pin_name,
                                           const char* arg_name)
  {
    sta::PinSet pins = find_port_pins_matching_py(sta, pin_name);
    auto* logger = ord::OpenRoad::openRoad()->getLogger();
    if (pins.empty()) {
      logger->error(utl::STA, 130, "pin {} not found.", pin_name);
    }
    if (pins.size() > 1) {
      logger->error(utl::STA, 128, "{} must be a single port or pin.", arg_name);
    }
    return *pins.begin();
  }

  bool port_delay_direction_allowed_py(sta::Network* network,
                                       const sta::Pin* pin,
                                       bool input_delay)
  {
    if (!network->isTopLevelPort(pin)) {
      return true;
    }
    sta::PortDirection* direction = network->direction(pin);
    return input_delay ? direction->isAnyInput() : direction->isAnyOutput();
  }

  bool clock_source_matches_pin_py(sta::Clock* clk, const sta::Pin* pin)
  {
    if (clk == nullptr) {
      return false;
    }
    const sta::PinSet& sources = clk->pins();
    return sources.find(pin) != sources.end();
  }

  void set_port_delay_py(const char* command,
                         const std::vector<std::string>& pin_names,
                         double delay,
                         const std::string& clock_name,
                         bool has_clock,
                         bool clock_fall,
                         const std::string& reference_pin_name,
                         bool has_reference_pin,
                         bool source_latency_included,
                         bool network_latency_included,
                         bool rise,
                         bool fall,
                         bool min,
                         bool max,
                         bool add,
                         bool input_delay)
  {
    auto* openroad = ord::OpenRoad::openRoad();
    auto* logger = openroad->getLogger();
    auto* sta = openroad->getSta();
    sta::Network* network = sta->ensureLinked();
    sta::Sdc* sdc = sta->cmdSdc();
    sta::PinSet pins = find_port_pins_py(sta, pin_names);
    sta::Clock* clk = has_clock ? find_clock_warn_py(sta, clock_name) : nullptr;
    const sta::RiseFall* clk_rf = clock_rise_fall_py(clock_fall);
    const sta::Pin* ref_pin = nullptr;
    if (has_reference_pin) {
      ref_pin = single_port_pin_error_py(sta, reference_pin_name, "ref_pin");
      if (source_latency_included) {
        logger->warn(
            utl::STA, 438, "-source_latency_included ignored with -reference_pin.");
      }
      if (network_latency_included) {
        logger->warn(
            utl::STA, 439, "-network_latency_included ignored with -reference_pin.");
      }
    }

    const sta::RiseFallBoth* rf = rise_fall_py(rise, fall);
    const sta::MinMaxAll* min_max = min_max_all_py(min, max);
    const float delay_sta = sta->units()->timeUnit()->userToSta(delay);
    for (const sta::Pin* pin : pins) {
      if (!port_delay_direction_allowed_py(network, pin, input_delay)) {
        logger->warn(utl::STA,
                     440,
                     "{} not allowed on {} port '{}'.",
                     command,
                     network->direction(pin)->name(),
                     network->pathName(pin));
      } else if (clock_source_matches_pin_py(clk, pin)) {
        logger->warn(
            utl::STA,
            441,
            "{} relative to a clock defined on the same port/pin not allowed.",
            command);
      } else if (input_delay) {
        sta->setInputDelay(pin,
                           rf,
                           clk,
                           clk_rf,
                           ref_pin,
                           source_latency_included,
                           network_latency_included,
                           min_max,
                           add,
                           delay_sta,
                           sdc);
      } else {
        sta->setOutputDelay(pin,
                            rf,
                            clk,
                            clk_rf,
                            ref_pin,
                            source_latency_included,
                            network_latency_included,
                            min_max,
                            add,
                            delay_sta,
                            sdc);
      }
    }
  }

  void unset_port_delay_py(const std::vector<std::string>& pin_names,
                           const std::string& clock_name,
                           bool has_clock,
                           bool clock_fall,
                           bool rise,
                           bool fall,
                           bool min,
                           bool max,
                           bool input_delay)
  {
    auto* sta = ord::OpenRoad::openRoad()->getSta();
    sta::Sdc* sdc = sta->cmdSdc();
    sta::PinSet pins = find_port_pins_py(sta, pin_names);
    sta::Clock* clk = has_clock ? find_clock_warn_py(sta, clock_name) : nullptr;
    const sta::RiseFall* clk_rf = clock_rise_fall_py(clock_fall);
    const sta::RiseFallBoth* rf = rise_fall_py(rise, fall);
    const sta::MinMaxAll* min_max = min_max_all_py(min, max);
    for (const sta::Pin* pin : pins) {
      if (input_delay) {
        sta->removeInputDelay(pin, rf, clk, clk_rf, min_max, sdc);
      } else {
        sta->removeOutputDelay(pin, rf, clk, clk_rf, min_max, sdc);
      }
    }
  }

  void set_input_delay_py(const std::vector<std::string>& pin_names,
                          double delay,
                          const std::string& clock_name,
                          bool has_clock,
                          bool clock_fall,
                          const std::string& reference_pin_name,
                          bool has_reference_pin,
                          bool source_latency_included,
                          bool network_latency_included,
                          bool rise,
                          bool fall,
                          bool min,
                          bool max,
                          bool add)
  {
    set_port_delay_py("set_input_delay",
                      pin_names,
                      delay,
                      clock_name,
                      has_clock,
                      clock_fall,
                      reference_pin_name,
                      has_reference_pin,
                      source_latency_included,
                      network_latency_included,
                      rise,
                      fall,
                      min,
                      max,
                      add,
                      true);
  }

  void unset_input_delay_py(const std::vector<std::string>& pin_names,
                            const std::string& clock_name,
                            bool has_clock,
                            bool clock_fall,
                            bool rise,
                            bool fall,
                            bool min,
                            bool max)
  {
    unset_port_delay_py(pin_names,
                        clock_name,
                        has_clock,
                        clock_fall,
                        rise,
                        fall,
                        min,
                        max,
                        true);
  }

  void set_output_delay_py(const std::vector<std::string>& pin_names,
                           double delay,
                           const std::string& clock_name,
                           bool has_clock,
                           bool clock_fall,
                           const std::string& reference_pin_name,
                           bool has_reference_pin,
                           bool source_latency_included,
                           bool network_latency_included,
                           bool rise,
                           bool fall,
                           bool min,
                           bool max,
                           bool add)
  {
    set_port_delay_py("set_output_delay",
                      pin_names,
                      delay,
                      clock_name,
                      has_clock,
                      clock_fall,
                      reference_pin_name,
                      has_reference_pin,
                      source_latency_included,
                      network_latency_included,
                      rise,
                      fall,
                      min,
                      max,
                      add,
                      false);
  }

  void unset_output_delay_py(const std::vector<std::string>& pin_names,
                             const std::string& clock_name,
                             bool has_clock,
                             bool clock_fall,
                             bool rise,
                             bool fall,
                             bool min,
                             bool max)
  {
    unset_port_delay_py(pin_names,
                        clock_name,
                        has_clock,
                        clock_fall,
                        rise,
                        fall,
                        min,
                        max,
                        false);
  }

  void set_max_time_borrow_py(double limit,
                              const std::vector<std::string>& object_names)
  {
    auto* openroad = ord::OpenRoad::openRoad();
    auto* logger = openroad->getLogger();
    auto* sta = openroad->getSta();
    sta::Sdc* sdc = sta->cmdSdc();
    const float limit_sta = sta->units()->timeUnit()->userToSta(limit);

    for (const std::string& object_name : object_names) {
      if (object_name.empty()) {
        continue;
      }

      bool found = false;
      for (sta::Clock* clk : resolve_clocks_py(sta, {object_name}, true)) {
        sta->setLatchBorrowLimit(clk, limit_sta, sdc);
        found = true;
      }
      if (found) {
        continue;
      }

      for (sta::Instance* inst : resolve_instances_py(sta, {object_name}, true)) {
        sta->setLatchBorrowLimit(inst, limit_sta, sdc);
        found = true;
      }
      if (found) {
        continue;
      }

      sta::PinSet pins = find_port_pins_matching_py(sta, object_name);
      for (const sta::Pin* pin : pins) {
        sta->setLatchBorrowLimit(pin, limit_sta, sdc);
        found = true;
      }
      if (!found) {
        logger->warn(utl::STA, 101, "object '{}' not found.", object_name);
      }
    }
  }

  const sta::RiseFallBoth* exception_rf_py(int rf)
  {
    if (rf == 1) {
      return sta::RiseFallBoth::rise();
    }
    if (rf == 2) {
      return sta::RiseFallBoth::fall();
    }
    return sta::RiseFallBoth::riseFall();
  }

  const sta::MinMaxAll* exception_min_max_all_py(bool setup, bool hold)
  {
    if (setup && !hold) {
      return sta::MinMaxAll::max();
    }
    if (hold && !setup) {
      return sta::MinMaxAll::min();
    }
    return sta::MinMaxAll::all();
  }

  void exception_add_clocks_py(sta::ClockSet*& clocks,
                               const std::vector<sta::Clock*>& matches)
  {
    if (matches.empty()) {
      return;
    }
    if (clocks == nullptr) {
      clocks = new sta::ClockSet();
    }
    clocks->insert(matches.begin(), matches.end());
  }

  void exception_add_instances_py(sta::InstanceSet*& instances,
                                  sta::Network* network,
                                  const std::vector<sta::Instance*>& matches)
  {
    if (matches.empty()) {
      return;
    }
    if (instances == nullptr) {
      instances = new sta::InstanceSet(network);
    }
    instances->insert(matches.begin(), matches.end());
  }

  void exception_add_pins_py(sta::PinSet*& pins,
                             sta::Network* network,
                             const sta::PinSet& matches)
  {
    if (matches.empty()) {
      return;
    }
    if (pins == nullptr) {
      pins = new sta::PinSet(network);
    }
    pins->insert(matches.begin(), matches.end());
  }

  void exception_add_nets_py(sta::NetSet*& nets,
                             sta::Network* network,
                             const std::vector<sta::Net*>& matches)
  {
    if (matches.empty()) {
      return;
    }
    if (nets == nullptr) {
      nets = new sta::NetSet(network);
    }
    nets->insert(matches.begin(), matches.end());
  }

  struct PathExceptionSpecPy
  {
    sta::ExceptionFrom* from_ = nullptr;
    sta::ExceptionThruSeq* thrus = nullptr;
    sta::ExceptionTo* to = nullptr;
    bool has_any = false;
    bool arg_error = false;
  };

  sta::ExceptionFrom* make_exception_from_py(
      sta::dbSta* sta,
      const std::vector<std::string>& names,
      int rf,
      bool has_from,
      bool& arg_error)
  {
    if (!has_from) {
      return nullptr;
    }
    auto* logger = ord::OpenRoad::openRoad()->getLogger();
    sta::Network* network = sta->ensureLinked();
    sta::ClockSet* clocks = nullptr;
    sta::InstanceSet* instances = nullptr;
    sta::PinSet* pins = nullptr;

    for (const std::string& name : names) {
      if (name.empty()) {
        continue;
      }
      std::vector<sta::Clock*> clk_matches = resolve_clocks_py(sta, {name}, true);
      if (!clk_matches.empty()) {
        exception_add_clocks_py(clocks, clk_matches);
        continue;
      }
      std::vector<sta::Instance*> inst_matches
          = resolve_instances_py(sta, {name}, true);
      if (!inst_matches.empty()) {
        exception_add_instances_py(instances, network, inst_matches);
        continue;
      }
      sta::PinSet pin_matches = find_port_pins_matching_py(sta, name);
      if (!pin_matches.empty()) {
        exception_add_pins_py(pins, network, pin_matches);
        continue;
      }
      logger->warn(utl::STA, 101, "object '{}' not found.", name);
    }

    if ((clocks == nullptr || clocks->empty())
        && (instances == nullptr || instances->empty())
        && (pins == nullptr || pins->empty())) {
      logger->warn(utl::STA, 471, "no valid objects specified for -from.");
      arg_error = true;
      delete clocks;
      delete instances;
      delete pins;
      return nullptr;
    }
    return sta->makeExceptionFrom(
        pins, clocks, instances, exception_rf_py(rf), sta->cmdSdc());
  }

  sta::ExceptionThruSeq* make_exception_thrus_py(
      sta::dbSta* sta,
      const std::vector<std::string>& flat_names,
      const std::vector<int>& segment_sizes,
      const std::vector<int>& segment_rfs,
      bool& arg_error)
  {
    auto* logger = ord::OpenRoad::openRoad()->getLogger();
    if (segment_sizes.empty()) {
      return nullptr;
    }
    if (segment_sizes.size() != segment_rfs.size()) {
      logger->error(utl::STA, 565, "through segment metadata size mismatch.");
    }

    sta::Network* network = sta->ensureLinked();
    sta::ExceptionThruSeq* thrus = new sta::ExceptionThruSeq();
    size_t offset = 0;
    for (size_t index = 0; index < segment_sizes.size(); index++) {
      const int segment_size = segment_sizes[index];
      sta::InstanceSet* instances = nullptr;
      sta::PinSet* pins = nullptr;
      sta::NetSet* nets = nullptr;
      for (int i = 0; i < segment_size && offset < flat_names.size(); i++, offset++) {
        const std::string& name = flat_names[offset];
        if (name.empty()) {
          continue;
        }
        std::vector<sta::Instance*> inst_matches
            = resolve_instances_py(sta, {name}, true);
        if (!inst_matches.empty()) {
          exception_add_instances_py(instances, network, inst_matches);
          continue;
        }
        sta::PinSet pin_matches = find_port_pins_matching_py(sta, name);
        if (!pin_matches.empty()) {
          exception_add_pins_py(pins, network, pin_matches);
          continue;
        }
        std::vector<sta::Net*> net_matches = resolve_nets_py(sta, {name}, true);
        if (!net_matches.empty()) {
          exception_add_nets_py(nets, network, net_matches);
          continue;
        }
        logger->warn(utl::STA, 101, "object '{}' not found.", name);
      }

      if ((instances == nullptr || instances->empty())
          && (pins == nullptr || pins->empty())
          && (nets == nullptr || nets->empty())) {
        logger->warn(utl::STA, 472, "no valid objects specified for -through");
        arg_error = true;
        delete instances;
        delete pins;
        delete nets;
        continue;
      }

      sta::ExceptionThru* thru = sta->makeExceptionThru(
          pins, nets, instances, exception_rf_py(segment_rfs[index]), sta->cmdSdc());
      if (thru != nullptr) {
        thrus->push_back(thru);
      }
    }
    if (thrus->empty()) {
      delete thrus;
      return nullptr;
    }
    return thrus;
  }

  sta::ExceptionTo* make_exception_to_py(
      sta::dbSta* sta,
      const std::vector<std::string>& names,
      int rf,
      bool has_to,
      bool end_rise,
      bool end_fall,
      bool& arg_error)
  {
    auto* logger = ord::OpenRoad::openRoad()->getLogger();
    const sta::RiseFallBoth* end_rf = rise_fall_py(end_rise, end_fall);
    if (!has_to) {
      if (end_rf != sta::RiseFallBoth::riseFall()) {
        return sta->makeExceptionTo(
            nullptr, nullptr, nullptr, sta::RiseFallBoth::riseFall(), end_rf,
            sta->cmdSdc());
      }
      return nullptr;
    }

    sta::Network* network = sta->ensureLinked();
    sta::ClockSet* clocks = nullptr;
    sta::InstanceSet* instances = nullptr;
    sta::PinSet* pins = nullptr;
    for (const std::string& name : names) {
      if (name.empty()) {
        continue;
      }
      std::vector<sta::Clock*> clk_matches = resolve_clocks_py(sta, {name}, true);
      if (!clk_matches.empty()) {
        exception_add_clocks_py(clocks, clk_matches);
        continue;
      }
      std::vector<sta::Instance*> inst_matches
          = resolve_instances_py(sta, {name}, true);
      if (!inst_matches.empty()) {
        exception_add_instances_py(instances, network, inst_matches);
        continue;
      }
      sta::PinSet pin_matches = find_port_pins_matching_py(sta, name);
      if (!pin_matches.empty()) {
        exception_add_pins_py(pins, network, pin_matches);
        continue;
      }
      logger->warn(utl::STA, 101, "object '{}' not found.", name);
    }

    if ((clocks == nullptr || clocks->empty())
        && (instances == nullptr || instances->empty())
        && (pins == nullptr || pins->empty())) {
      logger->warn(utl::STA, 473, "no valid objects specified for -to.");
      arg_error = true;
      delete clocks;
      delete instances;
      delete pins;
      return nullptr;
    }

    return sta->makeExceptionTo(
        pins, clocks, instances, exception_rf_py(rf), end_rf, sta->cmdSdc());
  }

  PathExceptionSpecPy make_path_exception_spec_py(
      sta::dbSta* sta,
      const std::vector<std::string>& from_names,
      int from_rf,
      bool has_from,
      const std::vector<std::string>& thru_names,
      const std::vector<int>& thru_sizes,
      const std::vector<int>& thru_rfs,
      const std::vector<std::string>& to_names,
      int to_rf,
      bool has_to,
      bool end_rise,
      bool end_fall)
  {
    PathExceptionSpecPy spec;
    spec.from_
        = make_exception_from_py(sta, from_names, from_rf, has_from, spec.arg_error);
    spec.thrus = make_exception_thrus_py(
        sta, thru_names, thru_sizes, thru_rfs, spec.arg_error);
    spec.to = make_exception_to_py(
        sta, to_names, to_rf, has_to, end_rise, end_fall, spec.arg_error);
    sta->checkExceptionFromPins(spec.from_, "", 0, sta->cmdSdc());
    sta->checkExceptionToPins(spec.to, "", 0, sta->cmdSdc());
    spec.has_any = spec.from_ != nullptr
                   || (spec.thrus != nullptr && !spec.thrus->empty())
                   || spec.to != nullptr;
    return spec;
  }

  void delete_path_exception_spec_py(sta::dbSta* sta, PathExceptionSpecPy& spec)
  {
    if (spec.from_ != nullptr) {
      sta->deleteExceptionFrom(spec.from_);
      spec.from_ = nullptr;
    }
    if (spec.thrus != nullptr) {
      for (sta::ExceptionThru* thru : *spec.thrus) {
        sta->deleteExceptionThru(thru);
      }
      delete spec.thrus;
      spec.thrus = nullptr;
    }
    if (spec.to != nullptr) {
      sta->deleteExceptionTo(spec.to);
      spec.to = nullptr;
    }
  }

  const sta::MinMaxAll* path_delay_min_max_py(const std::string& path_delay,
                                              bool& end_rise,
                                              bool& end_fall)
  {
    end_rise = false;
    end_fall = false;
    if (path_delay.empty() || path_delay == "max") {
      return sta::MinMaxAll::max();
    }
    if (path_delay == "min") {
      return sta::MinMaxAll::min();
    }
    if (path_delay == "min_max") {
      return sta::MinMaxAll::all();
    }
    if (path_delay == "max_rise") {
      end_rise = true;
      return sta::MinMaxAll::max();
    }
    if (path_delay == "max_fall") {
      end_fall = true;
      return sta::MinMaxAll::max();
    }
    if (path_delay == "min_rise") {
      end_rise = true;
      return sta::MinMaxAll::min();
    }
    if (path_delay == "min_fall") {
      end_fall = true;
      return sta::MinMaxAll::min();
    }
    ord::OpenRoad::openRoad()->getLogger()->error(
        utl::STA,
        510,
        "write_path_spice -path_delay must be min, min_rise, min_fall, "
        "max, max_rise, max_fall or min_max.");
    return sta::MinMaxAll::max();
  }

  sta::CircuitSim circuit_sim_py(const std::string& simulator)
  {
    if (simulator.empty() || simulator == "ngspice") {
      return sta::CircuitSim::ngspice;
    }
    if (simulator == "hspice") {
      return sta::CircuitSim::hspice;
    }
    if (simulator == "xyce") {
      return sta::CircuitSim::xyce;
    }
    ord::OpenRoad::openRoad()->getLogger()->error(
        utl::STA, 1910, "Unknown circuit simulator");
    return sta::CircuitSim::ngspice;
  }

  void write_path_spice_py(
      const std::string& spice_file,
      const std::string& lib_subckt_file,
      const std::string& model_file,
      const std::string& power,
      const std::string& ground,
      const std::string& simulator,
      const std::vector<std::string>& from_names,
      int from_rf,
      bool has_from,
      const std::vector<std::string>& thru_names,
      const std::vector<int>& thru_sizes,
      const std::vector<int>& thru_rfs,
      const std::vector<std::string>& to_names,
      int to_rf,
      bool has_to,
      const std::string& path_delay,
      bool unconstrained,
      const std::vector<std::string>& scene_names,
      bool has_scenes,
      int group_path_count,
      int endpoint_path_count,
      bool unique_pins,
      bool unique_edges,
      bool has_slack_min,
      double slack_min,
      bool has_slack_max,
      double slack_max,
      bool sort_by_slack,
      const std::vector<std::string>& path_groups)
  {
    auto* openroad = ord::OpenRoad::openRoad();
    auto* logger = openroad->getLogger();
    auto* sta = openroad->getSta();
    bool end_rise = false;
    bool end_fall = false;
    const sta::MinMaxAll* min_max
        = path_delay_min_max_py(path_delay, end_rise, end_fall);
    PathExceptionSpecPy spec = make_path_exception_spec_py(sta,
                                                           from_names,
                                                           from_rf,
                                                           has_from,
                                                           thru_names,
                                                           thru_sizes,
                                                           thru_rfs,
                                                           to_names,
                                                           to_rf,
                                                           has_to,
                                                           end_rise,
                                                           end_fall);
    if (spec.arg_error) {
      delete_path_exception_spec_py(sta, spec);
      logger->error(utl::STA, 511, "write_path_spice command failed.");
    }
    if (endpoint_path_count < 1) {
      delete_path_exception_spec_py(sta, spec);
      logger->error(utl::STA, 512, "-endpoint_path_count must be a positive integer.");
    }
    if (group_path_count < 1) {
      delete_path_exception_spec_py(sta, spec);
      logger->error(utl::STA, 513, "-group_path_count must be >= 1.");
    }
    sta::SceneSeq scenes
        = report_scenes_or_all_py(sta, scene_names, has_scenes);
    const float slack_min_sta = has_slack_min
                                    ? sta->units()->timeUnit()->userToSta(slack_min)
                                    : -1.0e30F;
    const float slack_max_sta = has_slack_max
                                    ? sta->units()->timeUnit()->userToSta(slack_max)
                                    : 1.0e30F;
    sta::StringSeq path_group_names = path_groups;
    sta::PathEndSeq path_ends = sta->findPathEnds(spec.from_,
                                                  spec.thrus,
                                                  spec.to,
                                                  unconstrained,
                                                  scenes,
                                                  min_max,
                                                  group_path_count,
                                                  endpoint_path_count,
                                                  unique_pins,
                                                  unique_edges,
                                                  slack_min_sta,
                                                  slack_max_sta,
                                                  sort_by_slack,
                                                  path_group_names,
                                                  true,
                                                  true,
                                                  true,
                                                  true,
                                                  true,
                                                  true);
    spec.from_ = nullptr;
    spec.thrus = nullptr;
    spec.to = nullptr;
    if (path_ends.empty()) {
      logger->error(utl::STA, 1931, "No paths found for -path_args.");
    }

    int path_index = 1;
    for (sta::PathEnd* path_end : path_ends) {
      sta::Path* path = path_end->path();
      const std::string path_file = spice_file + "_" + std::to_string(path_index);
      sta->writePathSpice(path,
                          path_file + ".sp",
                          path_file + ".subckt",
                          lib_subckt_file,
                          model_file,
                          power,
                          ground,
                          circuit_sim_py(simulator));
      path_index++;
    }
  }

  const sta::MinMax* gate_spice_min_max_py(bool min, bool max)
  {
    auto* logger = ord::OpenRoad::openRoad()->getLogger();
    if (min && max) {
      logger->error(utl::STA, 108, "both -min and -max specified.");
    }
    return min ? sta::MinMax::min() : sta::MinMax::max();
  }

  const sta::RiseFall* gate_spice_rf_py(const std::string& rf_name,
                                        const std::string& arg_name)
  {
    if (rf_name == "rise" || rf_name == "r" || rf_name == "^") {
      return sta::RiseFall::rise();
    }
    if (rf_name == "fall" || rf_name == "f" || rf_name == "v") {
      return sta::RiseFall::fall();
    }
    const sta::RiseFall* rf = sta::RiseFall::find(rf_name);
    if (rf != nullptr) {
      return rf;
    }
    ord::OpenRoad::openRoad()->getLogger()->error(
        utl::STA, 1934, "{} must be rise or fall.", arg_name);
    return sta::RiseFall::rise();
  }

  struct GateSpiceEntryPy
  {
    sta::Instance* inst = nullptr;
    sta::Pin* input_pin = nullptr;
    sta::Pin* drvr_pin = nullptr;
    const sta::RiseFall* input_rf = nullptr;
    const sta::RiseFall* drvr_rf = nullptr;
    sta::Edge* edge = nullptr;
    sta::TimingArc* arc = nullptr;
    float delay = 0.0F;
    bool has_delay = false;
  };

  sta::TimingArc* gate_spice_find_arc_py(sta::Edge* edge,
                                         const sta::RiseFall* input_rf,
                                         const sta::RiseFall* drvr_rf)
  {
    for (sta::TimingArc* arc : edge->timingArcSet()->arcs()) {
      if (arc->fromEdge()->asRiseFall() == input_rf
          && arc->toEdge()->asRiseFall() == drvr_rf) {
        return arc;
      }
    }
    return nullptr;
  }

  void gate_spice_find_edge_py(sta::dbSta* sta,
                               GateSpiceEntryPy& gate,
                               const std::string& inst_name)
  {
    sta::Graph* graph = sta->ensureGraph();
    for (sta::Vertex* from_vertex : pin_vertices_py(sta, gate.input_pin)) {
      sta::VertexOutEdgeIterator edge_iter(from_vertex, graph);
      while (edge_iter.hasNext()) {
        sta::Edge* edge = edge_iter.next();
        if (edge->role() == sta::TimingRole::wire()
            || edge->to(graph)->pin() != gate.drvr_pin) {
          continue;
        }
        sta::TimingArc* arc
            = gate_spice_find_arc_py(edge, gate.input_rf, gate.drvr_rf);
        if (arc != nullptr) {
          gate.edge = edge;
          gate.arc = arc;
          return;
        }
      }
    }
    ord::OpenRoad::openRoad()->getLogger()->error(
        utl::STA,
        1935,
        "timing arc {} {} -> {} {} not found for instance {}.",
        sta->network()->portName(gate.input_pin),
        gate.input_rf->to_string(),
        sta->network()->portName(gate.drvr_pin),
        gate.drvr_rf->to_string(),
        inst_name);
  }

  std::vector<GateSpiceEntryPy> gate_spice_entries_py(
      const std::vector<std::string>& gate_args,
      const std::vector<int>& gate_sizes)
  {
    auto* openroad = ord::OpenRoad::openRoad();
    auto* logger = openroad->getLogger();
    auto* sta = openroad->getSta();
    sta::Network* network = sta->ensureLinked();
    std::vector<GateSpiceEntryPy> gates;
    size_t offset = 0;
    for (int size : gate_sizes) {
      if (size < 5) {
        logger->error(
            utl::STA,
            1936,
            "gate entry must be {instance input_port input_edge driver_port "
            "driver_edge [delay]}.");
      }
      if (offset + size > gate_args.size()) {
        logger->error(utl::STA, 1936, "malformed gate entry.");
      }
      const std::string& inst_name = gate_args[offset];
      const std::string& input_port = gate_args[offset + 1];
      const std::string& input_rf = gate_args[offset + 2];
      const std::string& drvr_port = gate_args[offset + 3];
      const std::string& drvr_rf = gate_args[offset + 4];
      GateSpiceEntryPy gate;
      gate.inst = network->findInstance(inst_name);
      if (gate.inst == nullptr) {
        logger->error(utl::STA, 1937, "instance '{}' not found.", inst_name);
      }
      gate.input_pin = network->findPin(gate.inst, input_port);
      if (gate.input_pin == nullptr) {
        logger->error(utl::STA,
                      1938,
                      "pin '{}/{}' not found.",
                      inst_name,
                      input_port);
      }
      gate.drvr_pin = network->findPin(gate.inst, drvr_port);
      if (gate.drvr_pin == nullptr) {
        logger->error(utl::STA,
                      1939,
                      "pin '{}/{}' not found.",
                      inst_name,
                      drvr_port);
      }
      gate.input_rf = gate_spice_rf_py(input_rf, "input_edge");
      gate.drvr_rf = gate_spice_rf_py(drvr_rf, "driver_edge");
      if (size >= 6) {
        gate.delay = std::stof(gate_args[offset + 5]);
        gate.has_delay = true;
      }
      gate_spice_find_edge_py(sta, gate, inst_name);
      gates.push_back(gate);
      offset += size;
    }
    return gates;
  }

  class WriteGateSpicePy : public sta::WriteSpice
  {
  public:
    WriteGateSpicePy(std::string_view spice_filename,
                     std::string_view subckt_filename,
                     std::string_view lib_subckt_filename,
                     std::string_view model_filename,
                     std::string_view power_name,
                     std::string_view gnd_name,
                     sta::CircuitSim ckt_sim,
                     const sta::Scene* scene,
                     const sta::MinMax* min_max,
                     const sta::StaState* sta)
        : sta::WriteSpice(spice_filename,
                          subckt_filename,
                          lib_subckt_filename,
                          model_filename,
                          power_name,
                          gnd_name,
                          ckt_sim,
                          scene,
                          min_max,
                          sta)
    {
    }

    void write(const std::vector<GateSpiceEntryPy>& gates)
    {
      initPowerGnd();
      max_time_ = maxTime(gates);
      spice_stream_.open(spice_filename_);
      if (!spice_stream_.is_open()) {
        throw sta::FileNotWritable(spice_filename_);
      }
      std::string title = "OpenSTA gate spice";
      writeHeader(title, max_time_, max_time_ / 1000.0F);
      sta::StringSeq node_names = gateNodeNames(gates);
      writePrintStmt(node_names);
      writeInputSources(gates);
      writeTopInstances(gates);
      writeGateSubckts(gates);
      writeMeasures(gates);
      spice_stream_.close();
      sta::StringSet cell_names = gateCellNames(gates);
      writeSubckts(cell_names);
    }

  private:
    float maxTime(const std::vector<GateSpiceEntryPy>& gates)
    {
      float max_time = units_->timeUnit()->scale() * 20.0F;
      for (const GateSpiceEntryPy& gate : gates) {
        sta::Vertex* input_vertex = graph_->pinLoadVertex(gate.input_pin);
        sta::Vertex* drvr_vertex = graph_->pinDrvrVertex(gate.drvr_pin);
        const float input_slew = railToRailSlew(
            findSlew(input_vertex, gate.input_rf, gate.arc), gate.input_rf);
        const float drvr_slew = railToRailSlew(
            findSlew(drvr_vertex, gate.drvr_rf, nullptr), gate.drvr_rf);
        max_time = std::max(
            max_time, gate.delay + std::max(input_slew, drvr_slew) * 4.0F);
      }
      return max_time;
    }

    sta::StringSeq gateNodeNames(const std::vector<GateSpiceEntryPy>& gates)
    {
      sta::StringSeq names;
      std::set<std::string> seen;
      for (const GateSpiceEntryPy& gate : gates) {
        addNodeName(gate.input_pin, names, seen);
        addNodeName(gate.drvr_pin, names, seen);
        for (const sta::Pin* load : drvrLoads(gate.drvr_pin)) {
          addNodeName(load, names, seen);
        }
      }
      return names;
    }

    void addNodeName(const sta::Pin* pin,
                     sta::StringSeq& names,
                     std::set<std::string>& seen)
    {
      const std::string name = network_->pathName(pin);
      if (!seen.contains(name)) {
        names.push_back(name);
        seen.insert(name);
      }
    }

    void writeInputSources(const std::vector<GateSpiceEntryPy>& gates)
    {
      sta::print(spice_stream_, "***************\n");
      sta::print(spice_stream_, "* Input sources\n");
      sta::print(spice_stream_, "***************\n\n");
      for (const GateSpiceEntryPy& gate : gates) {
        sta::Vertex* input_vertex = graph_->pinLoadVertex(gate.input_pin);
        const float slew = findSlew(input_vertex, gate.input_rf, gate.arc);
        const float threshold = default_library_->inputThreshold(gate.input_rf);
        const float time = gate.has_delay
                               ? gate.delay
                               : railToRailSlew(slew, gate.input_rf) * threshold;
        writeRampVoltSource(gate.input_pin, gate.input_rf, time, slew);
      }
      sta::print(spice_stream_, "\n");
    }

    void writeTopInstances(const std::vector<GateSpiceEntryPy>& gates)
    {
      sta::print(spice_stream_, "*****************\n");
      sta::print(spice_stream_, "* Gate instances\n");
      sta::print(spice_stream_, "*****************\n\n");
      int index = 1;
      for (const GateSpiceEntryPy& gate : gates) {
        const std::string stage = stageName(index++);
        sta::print(spice_stream_,
                   "x{} {} {} {}\n",
                   stage,
                   network_->pathName(gate.input_pin),
                   network_->pathName(gate.drvr_pin),
                   stage);
      }
      sta::print(spice_stream_, "\n");
    }

    void writeGateSubckts(const std::vector<GateSpiceEntryPy>& gates)
    {
      sta::print(spice_stream_, "***************\n");
      sta::print(spice_stream_, "* Gate subckts\n");
      sta::print(spice_stream_, "***************\n\n");
      int index = 1;
      sta::InstanceSet written_insts(network_);
      for (const GateSpiceEntryPy& gate : gates) {
        cap_index_ = 1;
        res_index_ = 1;
        volt_index_ = 1;
        writeGateSubckt(gate, stageName(index++), written_insts);
      }
    }

    void writeGateSubckt(const GateSpiceEntryPy& gate,
                         const std::string& stage_name,
                         sta::InstanceSet& written_insts)
    {
      sta::print(spice_stream_,
                 ".subckt {} {} {}\n",
                 stage_name,
                 network_->pathName(gate.input_pin),
                 network_->pathName(gate.drvr_pin));
      sta::print(spice_stream_,
                 "* Gate {} {} -> {}\n",
                 network_->pathName(gate.inst),
                 network_->portName(gate.input_pin),
                 network_->portName(gate.drvr_pin));
      writeSubcktInst(gate.inst);
      sta::LibertyPortLogicValues port_values;
      bool is_clked = false;
      gatePortValues(gate.input_pin,
                     gate.drvr_pin,
                     gate.drvr_rf,
                     gate.edge,
                     port_values,
                     is_clked);
      sta::PinSet excluded_inputs(network_);
      excluded_inputs.insert(gate.input_pin);
      writeSubcktInstVoltSrcs(gate.inst, port_values, excluded_inputs);
      sta::print(spice_stream_, "\n");
      writeSubcktInstLoads(gate.drvr_pin, nullptr, excluded_inputs, written_insts);
      const sta::Parasitic* parasitic
          = parasitics_->findParasiticNetwork(gate.drvr_pin);
      if (parasitic == nullptr) {
        parasitic
            = parasitics_->findPiElmore(gate.drvr_pin, gate.drvr_rf, min_max_);
      }
      sta::NetSet coupling_nets;
      writeDrvrParasitics(gate.drvr_pin, parasitic, coupling_nets);
      sta::print(spice_stream_, ".ends\n\n");
    }

    void writeMeasures(const std::vector<GateSpiceEntryPy>& gates)
    {
      sta::print(spice_stream_, "********************\n");
      sta::print(spice_stream_, "* Measure statements\n");
      sta::print(spice_stream_, "********************\n\n");
      int index = 1;
      for (const GateSpiceEntryPy& gate : gates) {
        const std::string stage = stageName(index++);
        writeMeasureSlewStmt(gate.input_pin, gate.input_rf, stage);
        writeMeasureDelayStmt(
            gate.input_pin, gate.input_rf, gate.drvr_pin, gate.drvr_rf, stage);
        writeMeasureSlewStmt(gate.drvr_pin, gate.drvr_rf, stage);
      }
      sta::print(spice_stream_, "\n");
    }

    sta::StringSet gateCellNames(const std::vector<GateSpiceEntryPy>& gates)
    {
      sta::StringSet cell_names;
      for (const GateSpiceEntryPy& gate : gates) {
        sta::LibertyCell* cell = network_->libertyCell(gate.inst);
        if (cell != nullptr) {
          cell_names.insert(cell->name());
        }
        for (const sta::Pin* load : drvrLoads(gate.drvr_pin)) {
          if (!network_->isHierarchical(load) && !network_->isTopLevelPort(load)) {
            sta::Instance* load_inst = network_->instance(load);
            sta::LibertyCell* load_cell = network_->libertyCell(load_inst);
            if (load_cell != nullptr) {
              cell_names.insert(load_cell->name());
            }
          }
        }
      }
      return cell_names;
    }

    std::string stageName(int index)
    {
      return "gate" + std::to_string(index);
    }
  };

  void write_gate_spice_py(const std::vector<std::string>& gate_args,
                           const std::vector<int>& gate_sizes,
                           const std::string& spice_file,
                           const std::string& subckt_file,
                           const std::string& lib_subckt_file,
                           const std::string& model_file,
                           const std::string& power,
                           const std::string& ground,
                           const std::string& simulator,
                           const std::string& scene_name,
                           bool min,
                           bool max)
  {
    auto* sta = ord::OpenRoad::openRoad()->getSta();
    std::vector<GateSpiceEntryPy> gates
        = gate_spice_entries_py(gate_args, gate_sizes);
    WriteGateSpicePy writer(spice_file,
                            subckt_file,
                            lib_subckt_file,
                            model_file,
                            power,
                            ground,
                            circuit_sim_py(simulator),
                            report_scene_py(sta, scene_name),
                            gate_spice_min_max_py(min, max),
                            sta);
    writer.write(gates);
  }

  std::vector<sta::Pin*> gate_spice_default_plot_pins_py(
      const std::vector<GateSpiceEntryPy>& gates)
  {
    auto* sta = ord::OpenRoad::openRoad()->getSta();
    sta::Network* network = sta->ensureLinked();
    std::vector<sta::Pin*> pins;
    std::set<sta::Pin*> seen;
    int gate_index = 0;
    for (const GateSpiceEntryPy& gate : gates) {
      for (sta::Pin* pin : {gate.input_pin, gate.drvr_pin}) {
        if (!seen.contains(pin)) {
          pins.push_back(pin);
          seen.insert(pin);
        }
      }
      if (gate_index == 0) {
        sta::PinConnectedPinIterator* pin_iter
            = network->connectedPinIterator(gate.drvr_pin);
        while (pin_iter->hasNext()) {
          const sta::Pin* pin = pin_iter->next();
          auto* mutable_pin = const_cast<sta::Pin*>(pin);
          if (network->isLoad(pin) && !seen.contains(mutable_pin)) {
            pins.push_back(mutable_pin);
            seen.insert(mutable_pin);
          }
        }
        delete pin_iter;
      }
      gate_index++;
    }
    return pins;
  }

  std::vector<sta::Pin*> gate_spice_plot_pins_py(
      const std::vector<GateSpiceEntryPy>& gates,
      const std::vector<std::string>& plot_pin_names,
      bool has_plot_pins)
  {
    auto* sta = ord::OpenRoad::openRoad()->getSta();
    if (!has_plot_pins) {
      return gate_spice_default_plot_pins_py(gates);
    }
    sta::PinSet pin_set = find_port_pins_py(sta, plot_pin_names);
    std::vector<sta::Pin*> pins;
    for (const sta::Pin* pin : pin_set) {
      pins.push_back(const_cast<sta::Pin*>(pin));
    }
    return pins;
  }

  void write_gate_gnuplot_file_py(const std::vector<sta::Pin*>& plot_pins,
                                  const std::string& wave_filename,
                                  const std::string& gnuplot_filename)
  {
    std::ofstream gnuplot_stream(gnuplot_filename);
    if (!gnuplot_stream.is_open()) {
      throw sta::FileNotWritable(gnuplot_filename);
    }
    sta::print(gnuplot_stream, "set datafile separator ','\n");
    sta::print(gnuplot_stream, "set key autotitle columnhead\n");
    sta::print(gnuplot_stream, "plot\\\n");
    sta::print(gnuplot_stream, "\"{}\" using 1:2 with lines", wave_filename);
    for (size_t i = 3; i <= plot_pins.size() + 1; i++) {
      sta::print(gnuplot_stream, ",\\\n");
      sta::print(gnuplot_stream, "'' using 1:{} with lines", i);
    }
    sta::print(gnuplot_stream, "\n");
    sta::print(gnuplot_stream, "pause mouse close\n");
  }

  void write_gate_csv_header_py(const std::vector<sta::Pin*>& plot_pins,
                                const std::string& csv_filename)
  {
    std::ofstream csv_stream(csv_filename);
    if (!csv_stream.is_open()) {
      throw sta::FileNotWritable(csv_filename);
    }
    auto* sta = ord::OpenRoad::openRoad()->getSta();
    sta::Network* network = sta->ensureLinked();
    csv_stream << "time";
    for (sta::Pin* pin : plot_pins) {
      csv_stream << "," << network->pathName(pin);
    }
    csv_stream << "\n";
  }

  void write_gate_gnuplot_py(const std::vector<std::string>& gate_args,
                             const std::vector<int>& gate_sizes,
                             const std::vector<std::string>& plot_pin_names,
                             bool has_plot_pins,
                             const std::string& spice_waveforms,
                             const std::string& gnuplot_filename,
                             const std::string& csv_filename,
                             const std::string& scene_name,
                             bool min,
                             bool max)
  {
    auto* sta = ord::OpenRoad::openRoad()->getSta();
    const sta::Scene* scene = report_scene_py(sta, scene_name);
    const sta::MinMax* min_max = gate_spice_min_max_py(min, max);
    (void) scene;
    (void) min_max;
    std::vector<GateSpiceEntryPy> gates
        = gate_spice_entries_py(gate_args, gate_sizes);
    std::vector<sta::Pin*> plot_pins
        = gate_spice_plot_pins_py(gates, plot_pin_names, has_plot_pins);
    std::string wave_filename = spice_waveforms.empty() ? csv_filename : spice_waveforms;
    if (spice_waveforms.empty()) {
      write_gate_csv_header_py(plot_pins, csv_filename);
    }
    write_gate_gnuplot_file_py(plot_pins, wave_filename, gnuplot_filename);
  }

  void group_path_py(const std::string& name,
                     bool has_name,
                     bool is_default,
                     const std::string& comment,
                     const std::vector<std::string>& from_names,
                     int from_rf,
                     bool has_from,
                     const std::vector<std::string>& thru_names,
                     const std::vector<int>& thru_sizes,
                     const std::vector<int>& thru_rfs,
                     const std::vector<std::string>& to_names,
                     int to_rf,
                     bool has_to)
  {
    auto* openroad = ord::OpenRoad::openRoad();
    auto* logger = openroad->getLogger();
    auto* sta = openroad->getSta();
    PathExceptionSpecPy spec = make_path_exception_spec_py(sta,
                                                           from_names,
                                                           from_rf,
                                                           has_from,
                                                           thru_names,
                                                           thru_sizes,
                                                           thru_rfs,
                                                           to_names,
                                                           to_rf,
                                                           has_to,
                                                           false,
                                                           false);
    if (spec.arg_error) {
      delete_path_exception_spec_py(sta, spec);
      logger->error(utl::STA, 391, "group_path command failed.");
    }
    if (!spec.has_any) {
      delete_path_exception_spec_py(sta, spec);
      logger->error(utl::STA, 393, "-from, -through or -to required.");
    }
    if (is_default && has_name) {
      delete_path_exception_spec_py(sta, spec);
      logger->error(utl::STA, 394, "-name and -default are mutually exclusive.");
    }
    if (!is_default && !has_name) {
      delete_path_exception_spec_py(sta, spec);
      logger->error(utl::STA, 395, "-name or -default option is required.");
    }
    sta->makeGroupPath(name, is_default, spec.from_, spec.thrus, spec.to,
                       comment, sta->cmdSdc());
  }

  void set_false_path_py(bool setup,
                         bool hold,
                         bool rise,
                         bool fall,
                         bool reset_path,
                         const std::string& comment,
                         const std::vector<std::string>& from_names,
                         int from_rf,
                         bool has_from,
                         const std::vector<std::string>& thru_names,
                         const std::vector<int>& thru_sizes,
                         const std::vector<int>& thru_rfs,
                         const std::vector<std::string>& to_names,
                         int to_rf,
                         bool has_to)
  {
    auto* openroad = ord::OpenRoad::openRoad();
    auto* logger = openroad->getLogger();
    auto* sta = openroad->getSta();
    const sta::MinMaxAll* min_max = exception_min_max_all_py(setup, hold);
    PathExceptionSpecPy spec = make_path_exception_spec_py(sta,
                                                           from_names,
                                                           from_rf,
                                                           has_from,
                                                           thru_names,
                                                           thru_sizes,
                                                           thru_rfs,
                                                           to_names,
                                                           to_rf,
                                                           has_to,
                                                           rise,
                                                           fall);
    if (spec.arg_error) {
      delete_path_exception_spec_py(sta, spec);
      return;
    }
    if (!spec.has_any) {
      delete_path_exception_spec_py(sta, spec);
      logger->warn(utl::STA, 437, "-from, -through or -to required.");
      return;
    }
    if (reset_path) {
      sta->resetPath(spec.from_, spec.thrus, spec.to, min_max, sta->cmdSdc());
    }
    sta->makeFalsePath(spec.from_, spec.thrus, spec.to, min_max, comment,
                       sta->cmdSdc());
  }

  void set_path_delay_py(bool max_delay,
                         double delay,
                         bool rise,
                         bool fall,
                         bool ignore_clock_latency,
                         bool reset_path,
                         bool probe,
                         const std::string& comment,
                         const std::vector<std::string>& from_names,
                         int from_rf,
                         bool has_from,
                         const std::vector<std::string>& thru_names,
                         const std::vector<int>& thru_sizes,
                         const std::vector<int>& thru_rfs,
                         const std::vector<std::string>& to_names,
                         int to_rf,
                         bool has_to)
  {
    auto* sta = ord::OpenRoad::openRoad()->getSta();
    PathExceptionSpecPy spec = make_path_exception_spec_py(sta,
                                                           from_names,
                                                           from_rf,
                                                           has_from,
                                                           thru_names,
                                                           thru_sizes,
                                                           thru_rfs,
                                                           to_names,
                                                           to_rf,
                                                           has_to,
                                                           rise,
                                                           fall);
    if (spec.arg_error) {
      delete_path_exception_spec_py(sta, spec);
      return;
    }
    if (reset_path) {
      sta->resetPath(spec.from_, spec.thrus, spec.to, sta::MinMaxAll::all(),
                     sta->cmdSdc());
    }
    sta->makePathDelay(spec.from_,
                       spec.thrus,
                       spec.to,
                       max_delay ? sta::MinMax::max() : sta::MinMax::min(),
                       ignore_clock_latency,
                       !probe,
                       sta->units()->timeUnit()->userToSta(delay),
                       comment,
                       sta->cmdSdc());
  }

  void set_max_delay_py(double delay,
                        bool rise,
                        bool fall,
                        bool ignore_clock_latency,
                        bool reset_path,
                        bool probe,
                        const std::string& comment,
                        const std::vector<std::string>& from_names,
                        int from_rf,
                        bool has_from,
                        const std::vector<std::string>& thru_names,
                        const std::vector<int>& thru_sizes,
                        const std::vector<int>& thru_rfs,
                        const std::vector<std::string>& to_names,
                        int to_rf,
                        bool has_to)
  {
    set_path_delay_py(true,
                      delay,
                      rise,
                      fall,
                      ignore_clock_latency,
                      reset_path,
                      probe,
                      comment,
                      from_names,
                      from_rf,
                      has_from,
                      thru_names,
                      thru_sizes,
                      thru_rfs,
                      to_names,
                      to_rf,
                      has_to);
  }

  void set_min_delay_py(double delay,
                        bool rise,
                        bool fall,
                        bool ignore_clock_latency,
                        bool reset_path,
                        bool probe,
                        const std::string& comment,
                        const std::vector<std::string>& from_names,
                        int from_rf,
                        bool has_from,
                        const std::vector<std::string>& thru_names,
                        const std::vector<int>& thru_sizes,
                        const std::vector<int>& thru_rfs,
                        const std::vector<std::string>& to_names,
                        int to_rf,
                        bool has_to)
  {
    set_path_delay_py(false,
                      delay,
                      rise,
                      fall,
                      ignore_clock_latency,
                      reset_path,
                      probe,
                      comment,
                      from_names,
                      from_rf,
                      has_from,
                      thru_names,
                      thru_sizes,
                      thru_rfs,
                      to_names,
                      to_rf,
                      has_to);
  }

  void set_multicycle_path_py(int path_multiplier,
                              bool setup,
                              bool hold,
                              bool rise,
                              bool fall,
                              bool start,
                              bool end,
                              bool reset_path,
                              const std::string& comment,
                              const std::vector<std::string>& from_names,
                              int from_rf,
                              bool has_from,
                              const std::vector<std::string>& thru_names,
                              const std::vector<int>& thru_sizes,
                              const std::vector<int>& thru_rfs,
                              const std::vector<std::string>& to_names,
                              int to_rf,
                              bool has_to)
  {
    auto* logger = ord::OpenRoad::openRoad()->getLogger();
    auto* sta = ord::OpenRoad::openRoad()->getSta();
    const sta::MinMaxAll* min_max = exception_min_max_all_py(setup, hold);
    bool use_end_clk = true;
    if (hold && !setup) {
      use_end_clk = false;
    }
    PathExceptionSpecPy spec = make_path_exception_spec_py(sta,
                                                           from_names,
                                                           from_rf,
                                                           has_from,
                                                           thru_names,
                                                           thru_sizes,
                                                           thru_rfs,
                                                           to_names,
                                                           to_rf,
                                                           has_to,
                                                           rise,
                                                           fall);
    if (spec.arg_error) {
      delete_path_exception_spec_py(sta, spec);
      return;
    }
    if (start && end) {
      delete_path_exception_spec_py(sta, spec);
      logger->error(utl::STA, 446, "cannot use -start with -end.");
    } else if (start) {
      use_end_clk = false;
    } else if (end) {
      use_end_clk = true;
    }
    if (reset_path) {
      sta->resetPath(spec.from_, spec.thrus, spec.to, min_max, sta->cmdSdc());
    }
    sta->makeMulticyclePath(spec.from_,
                            spec.thrus,
                            spec.to,
                            min_max,
                            use_end_clk,
                            path_multiplier,
                            comment,
                            sta->cmdSdc());
  }

  void unset_path_exceptions_py(bool setup,
                                bool hold,
                                bool rise,
                                bool fall,
                                const std::vector<std::string>& from_names,
                                int from_rf,
                                bool has_from,
                                const std::vector<std::string>& thru_names,
                                const std::vector<int>& thru_sizes,
                                const std::vector<int>& thru_rfs,
                                const std::vector<std::string>& to_names,
                                int to_rf,
                                bool has_to)
  {
    auto* logger = ord::OpenRoad::openRoad()->getLogger();
    auto* sta = ord::OpenRoad::openRoad()->getSta();
    PathExceptionSpecPy spec = make_path_exception_spec_py(sta,
                                                           from_names,
                                                           from_rf,
                                                           has_from,
                                                           thru_names,
                                                           thru_sizes,
                                                           thru_rfs,
                                                           to_names,
                                                           to_rf,
                                                           has_to,
                                                           rise,
                                                           fall);
    if (spec.arg_error) {
      delete_path_exception_spec_py(sta, spec);
      logger->error(utl::STA, 447, "unset_path_exceptions command failed.");
    }
    if (!spec.has_any) {
      delete_path_exception_spec_py(sta, spec);
      logger->error(utl::STA, 449, "-from, -through or -to required.");
    }
    sta->resetPath(
        spec.from_, spec.thrus, spec.to, exception_min_max_all_py(setup, hold),
        sta->cmdSdc());
    delete_path_exception_spec_py(sta, spec);
  }

  const sta::EarlyLateAll* early_late_all_py(bool early, bool late)
  {
    if (early && !late) {
      return sta::EarlyLateAll::early();
    }
    if (late && !early) {
      return sta::EarlyLateAll::late();
    }
    return sta::EarlyLateAll::all();
  }

  void set_clock_latency_py(double delay,
                            const std::vector<std::string>& objects,
                            bool source,
                            const std::string& clock_name,
                            bool rise,
                            bool fall,
                            bool min,
                            bool max,
                            bool early,
                            bool late)
  {
    auto* openroad = ord::OpenRoad::openRoad();
    auto* sta = openroad->getSta();
    auto* logger = openroad->getLogger();
    auto* network = sta->ensureLinked();
    sta::Sdc* sdc = sta->cmdSdc();
    const sta::RiseFallBoth* rf = rise_fall_py(rise, fall);
    const sta::MinMaxAll* min_max = min_max_all_py(min, max);
    const sta::EarlyLateAll* early_late = early_late_all_py(early, late);
    sta::Clock* pin_clk = nullptr;
    if (!clock_name.empty()) {
      pin_clk = sdc->findClock(clock_name);
      if (pin_clk == nullptr) {
        logger->error(utl::STA, 408, "clock '{}' not found.", clock_name);
      }
    }
    if (!source && (early || late)) {
      logger->error(utl::STA, 410, "early/late is only allowed with source.");
    }
    for (const std::string& object : objects) {
      if (object.empty()) {
        continue;
      }
      sta::Clock* clk = sdc->findClock(object);
      if (clk != nullptr) {
        if (source) {
          sta->setClockInsertion(
              clk, nullptr, rf, min_max, early_late, delay, sdc);
        } else {
          sta->setClockLatency(clk, nullptr, rf, min_max, delay, sdc);
        }
        continue;
      }
      sta::PinSet pins = find_port_pins_matching_py(sta, object);
      if (pins.empty()) {
        logger->warn(utl::STA, 101, "object '{}' not found.", object);
      }
      for (const sta::Pin* pin : pins) {
        if (source && !sta->isClockSrc(pin, sdc)) {
          logger->error(utl::STA,
                        409,
                        "-source '{}' is not a clock pin.",
                        network->pathName(pin));
        }
        if (source) {
          sta->setClockInsertion(pin_clk,
                                 const_cast<sta::Pin*>(pin),
                                 rf,
                                 min_max,
                                 early_late,
                                 delay,
                                 sdc);
        } else {
          sta->setClockLatency(
              pin_clk, const_cast<sta::Pin*>(pin), rf, min_max, delay, sdc);
        }
      }
    }
  }

  void unset_clock_latency_py(const std::vector<std::string>& objects,
                              bool source,
                              const std::string& clock_name)
  {
    auto* openroad = ord::OpenRoad::openRoad();
    auto* sta = openroad->getSta();
    auto* logger = openroad->getLogger();
    auto* network = sta->ensureLinked();
    sta::Sdc* sdc = sta->cmdSdc();
    sta::Clock* pin_clk = nullptr;
    if (!clock_name.empty()) {
      pin_clk = sdc->findClock(clock_name);
      if (pin_clk == nullptr) {
        logger->error(utl::STA, 408, "clock '{}' not found.", clock_name);
      }
    }

    bool clock_ignored_warned = false;
    for (const std::string& object : objects) {
      if (object.empty()) {
        continue;
      }
      sta::Clock* clk = sdc->findClock(object);
      if (clk != nullptr) {
        if (pin_clk != nullptr && !clock_ignored_warned) {
          logger->warn(utl::STA, 411, "-clock ignored for clock objects.");
          clock_ignored_warned = true;
        }
        if (source) {
          sta->removeClockInsertion(clk, nullptr, sdc);
        } else {
          sta->removeClockLatency(clk, nullptr, sdc);
        }
        continue;
      }

      sta::PinSet pins = find_port_pins_matching_py(sta, object);
      if (pins.empty()) {
        logger->warn(utl::STA, 101, "object '{}' not found.", object);
      }
      for (const sta::Pin* pin : pins) {
        if (source && !sta->isClock(pin, sta->cmdMode())) {
          logger->error(utl::STA,
                        412,
                        "-source '{}' is not a clock pin.",
                        network->pathName(pin));
        }
        if (source) {
          sta->removeClockInsertion(pin_clk, const_cast<sta::Pin*>(pin), sdc);
        } else {
          sta->removeClockLatency(pin_clk, const_cast<sta::Pin*>(pin), sdc);
        }
      }
    }
  }

  void set_clock_uncertainty_py(double uncertainty,
                                const std::vector<std::string>& objects,
                                const std::vector<std::string>& from_clocks,
                                bool from_rise,
                                bool from_fall,
                                const std::vector<std::string>& to_clocks,
                                bool to_rise,
                                bool to_fall,
                                bool inter_clock,
                                bool setup,
                                bool hold,
                                bool remove)
  {
    auto* openroad = ord::OpenRoad::openRoad();
    auto* sta = openroad->getSta();
    auto* logger = openroad->getLogger();
    sta::Sdc* sdc = sta->cmdSdc();
    const sta::SetupHoldAll* setup_hold = min_max_all_py(hold, setup);

    if (inter_clock) {
      const sta::RiseFallBoth* from_rf
          = rise_fall_py(from_rise, from_fall);
      const sta::RiseFallBoth* to_rf = rise_fall_py(to_rise, to_fall);
      for (sta::Clock* from_clk : resolve_clocks_py(sta, from_clocks, false)) {
        for (sta::Clock* to_clk : resolve_clocks_py(sta, to_clocks, false)) {
          if (remove) {
            sta->removeClockUncertainty(
                from_clk, from_rf, to_clk, to_rf, setup_hold, sdc);
          } else {
            sta->setClockUncertainty(
                from_clk, from_rf, to_clk, to_rf, setup_hold, uncertainty, sdc);
          }
        }
      }
      return;
    }

    for (const std::string& object : objects) {
      if (object.empty()) {
        continue;
      }

      sta::PatternMatch matcher(object, false, false, sta->tclInterp());
      sta::ClockSeq clocks = sdc->findClocksMatching(&matcher);
      sta::PinSet pins = find_port_pins_matching_py(sta, object);
      if (clocks.empty() && pins.empty()) {
        logger->warn(utl::STA, 101, "object '{}' not found.", object);
      }
      for (sta::Clock* clk : clocks) {
        if (remove) {
          sta->removeClockUncertainty(clk, setup_hold);
        } else {
          sta->setClockUncertainty(clk, setup_hold, uncertainty);
        }
      }
      for (const sta::Pin* pin : pins) {
        auto* mutable_pin = const_cast<sta::Pin*>(pin);
        if (remove) {
          sta->removeClockUncertainty(mutable_pin, setup_hold, sdc);
        } else {
          sta->setClockUncertainty(mutable_pin, setup_hold, uncertainty, sdc);
        }
      }
    }
  }

  sta::Pin* resolve_one_port_pin_py(sta::dbSta* sta,
                                    const std::string& name,
                                    const std::string& arg_name)
  {
    sta::PinSet pins = find_port_pins_matching_py(sta, name);
    if (pins.empty()) {
      ord::OpenRoad::openRoad()->getLogger()->error(
          utl::STA, 130, "pin {} not found.", name);
    }
    if (pins.size() > 1) {
      ord::OpenRoad::openRoad()->getLogger()->error(
          utl::STA, 128, "{} must be a single port or pin.", arg_name);
    }
    return const_cast<sta::Pin*>(*pins.begin());
  }

  void set_data_check_py(double margin,
                         const std::string& from_name,
                         bool from_rise,
                         bool from_fall,
                         const std::string& to_name,
                         bool to_rise,
                         bool to_fall,
                         const std::string& clock_name,
                         bool setup,
                         bool hold,
                         bool remove)
  {
    auto* openroad = ord::OpenRoad::openRoad();
    auto* sta = openroad->getSta();
    auto* logger = openroad->getLogger();
    sta::Sdc* sdc = sta->cmdSdc();
    sta::Pin* from = resolve_one_port_pin_py(sta, from_name, "from_pin");
    sta::Pin* to = resolve_one_port_pin_py(sta, to_name, "to_pin");
    sta::Clock* clk = nullptr;
    if (!clock_name.empty()) {
      clk = sdc->findClock(clock_name);
      if (clk == nullptr) {
        logger->error(
            utl::STA, 138, "clock arg '{}' clock not found.", clock_name);
      }
    }
    const sta::RiseFallBoth* from_rf = rise_fall_py(from_rise, from_fall);
    const sta::RiseFallBoth* to_rf = rise_fall_py(to_rise, to_fall);
    const sta::SetupHoldAll* setup_hold = min_max_all_py(hold, setup);
    if (remove) {
      sta->removeDataCheck(from, from_rf, to, to_rf, clk, setup_hold, sdc);
    } else {
      sta->setDataCheck(from, from_rf, to, to_rf, clk, setup_hold, margin, sdc);
    }
  }

  void write_timing_model_py(const char* filename,
                             const char* library_name,
                             const char* cell_name,
                             const char* scene_name)
  {
    auto* openroad = ord::OpenRoad::openRoad();
    auto* sta = openroad->getSta();
    auto* network = sta->ensureLinked();
    std::string cell(cell_name != nullptr ? cell_name : "");
    if (cell.empty()) {
      cell = network->name(network->cell(network->topInstance()));
    }
    std::string lib(library_name != nullptr ? library_name : "");
    if (lib.empty()) {
      lib = cell;
    }
    const sta::Scene* scene = nullptr;
    if (scene_name != nullptr && std::strlen(scene_name) > 0) {
      for (const sta::Scene* corner : sta->scenes()) {
        if (corner->name() == scene_name) {
          scene = corner;
          break;
        }
      }
      if (scene == nullptr) {
        openroad->getLogger()->error(
            utl::STA, 476, "corner '{}' not found.", scene_name);
      }
    }
    sta->writeTimingModel(lib, cell, filename, scene);
  }

  std::vector<sta::Port*> find_top_ports_py(const std::vector<std::string>& names,
                                            bool quiet)
  {
    auto* openroad = ord::OpenRoad::openRoad();
    auto* sta = openroad->getSta();
    auto* network = sta->ensureLinked();
    sta::Cell* top_cell = network->cell(network->topInstance());
    std::vector<sta::Port*> ports;
    for (const std::string& name : names) {
      sta::PatternMatch matcher(name, false, false, sta->tclInterp());
      sta::PortSeq matches = network->findPortsMatching(top_cell, &matcher);
      if (matches.empty() && !quiet) {
        openroad->getLogger()->warn(
            utl::STA, 101, "port '{}' not found.", name);
      }
      for (const sta::Port* port : matches) {
        ports.push_back(const_cast<sta::Port*>(port));
      }
    }
    return ports;
  }

  std::vector<std::string> get_ports_py(
      const std::vector<std::string>& patterns,
      bool regexp,
      bool nocase,
      bool quiet)
  {
    auto* openroad = ord::OpenRoad::openRoad();
    auto* sta = openroad->getSta();
    auto* network = sta->ensureLinked();
    sta::Cell* top_cell = network->cell(network->topInstance());
    std::vector<std::string> names;
    for (const std::string& pattern : patterns) {
      if (pattern.empty()) {
        continue;
      }
      sta::PatternMatch matcher(pattern, regexp, nocase, sta->tclInterp());
      sta::PortSeq matches = network->findPortsMatching(top_cell, &matcher);
      if (matches.empty() && !quiet) {
        openroad->getLogger()->warn(
            utl::STA, 366, "port '{}' not found.", pattern);
      }
      for (const sta::Port* port : matches) {
        if (network->isBus(port) || network->isBundle(port)) {
          sta::PortMemberIterator* member_iter = network->memberIterator(port);
          while (member_iter->hasNext()) {
            sta::Port* member = member_iter->next();
            names.push_back(network->name(member));
          }
          delete member_iter;
        } else {
          names.push_back(network->name(port));
        }
      }
    }
    return names;
  }

  std::vector<std::string> get_pins_py(
      const std::vector<std::string>& patterns,
      bool hierarchical,
      bool regexp,
      bool nocase,
      bool quiet)
  {
    auto* openroad = ord::OpenRoad::openRoad();
    auto* sta = openroad->getSta();
    auto* network = sta->ensureLinked();
    std::vector<std::string> names;
    for (const std::string& pattern : patterns) {
      if (pattern.empty()) {
        continue;
      }
      sta::PatternMatch matcher(pattern, regexp, nocase, sta->tclInterp());
      sta::PinSeq matches
          = hierarchical
                ? network->findPinsHierMatching(sta->currentInstance(), &matcher)
                : network->findPinsMatching(sta->currentInstance(), &matcher);
      if (matches.empty() && !quiet) {
        openroad->getLogger()->warn(
            utl::STA, 363, "pin '{}' not found.", pattern);
      }
      for (const sta::Pin* pin : matches) {
        names.push_back(network->pathName(pin));
      }
    }
    return names;
  }

  std::vector<std::string> get_nets_py(
      const std::vector<std::string>& patterns,
      bool hierarchical,
      bool regexp,
      bool nocase,
      bool quiet)
  {
    auto* openroad = ord::OpenRoad::openRoad();
    auto* sta = openroad->getSta();
    auto* network = sta->ensureLinked();
    std::vector<std::string> names;
    for (const std::string& pattern : patterns) {
      if (pattern.empty()) {
        continue;
      }
      sta::PatternMatch matcher(pattern, regexp, nocase, sta->tclInterp());
      sta::NetSeq matches
          = hierarchical
                ? network->findNetsHierMatching(sta->currentInstance(), &matcher)
                : network->findNetsMatching(sta->currentInstance(), &matcher);
      if (matches.empty() && !quiet) {
        openroad->getLogger()->warn(
            utl::STA, 361, "net '{}' not found.", pattern);
      }
      for (const sta::Net* net : matches) {
        names.push_back(network->pathName(net));
      }
    }
    return names;
  }

  void set_driving_cell_py(const std::string& lib_cell_name,
                           const std::string& library_name,
                           const std::string& pin_name,
                           const std::string& from_pin_name,
                           double from_slew_rise,
                           double from_slew_fall,
                           const std::vector<std::string>& port_names,
                           bool rise,
                           bool fall,
                           bool min,
                           bool max)
  {
    auto* openroad = ord::OpenRoad::openRoad();
    auto* logger = openroad->getLogger();
    auto* sta = openroad->getSta();
    sta::Sdc* sdc = sta->cmdSdc();
    sta::LibertyLibrary* library = nullptr;
    sta::LibertyCell* cell = nullptr;
    if (!library_name.empty()) {
      library = find_liberty_library_py(library_name);
      if (library == nullptr) {
        logger->error(utl::STA, 452, "library '{}' not found.", library_name);
      }
      cell = library->findLibertyCell(lib_cell_name);
    } else {
      cell = find_liberty_cell_py(lib_cell_name);
      if (cell != nullptr) {
        library = cell->libertyLibrary();
      }
    }
    if (cell == nullptr) {
      logger->error(utl::STA, 453, "'{}' not found.", lib_cell_name);
    }

    sta::LibertyPort* to_port = nullptr;
    if (!pin_name.empty()) {
      to_port = cell->findLibertyPort(pin_name);
      if (to_port == nullptr) {
        logger->error(utl::STA, 455, "port '{}' not found.", pin_name);
      }
    } else {
      sta::LibertyCellPortIterator port_iter(cell);
      int output_count = 0;
      while (port_iter.hasNext()) {
        sta::LibertyPort* port = port_iter.next();
        if (port->direction()->isAnyOutput()) {
          output_count++;
          to_port = port;
        }
      }
      if (output_count > 1) {
        logger->error(
            utl::STA, 456, "pin argument required for cells with multiple outputs.");
      }
    }

    sta::LibertyPort* from_port = nullptr;
    if (!from_pin_name.empty()) {
      from_port = cell->findLibertyPort(from_pin_name);
      if (from_port == nullptr) {
        logger->error(utl::STA, 457, "port '{}' not found.", from_pin_name);
      }
    }

    sta::DriveCellSlews from_slews;
    from_slews[sta::RiseFall::riseIndex()] = from_slew_rise;
    from_slews[sta::RiseFall::fallIndex()] = from_slew_fall;
    const sta::RiseFallBoth* rf = rise_fall_py(rise, fall);
    const sta::MinMaxAll* min_max = min_max_all_py(min, max);
    for (sta::Port* port : find_top_ports_py(port_names, false)) {
      sta->setDriveCell(
          library, cell, port, from_port, from_slews, to_port, rf, min_max, sdc);
    }
  }

  void set_load_py(double capacitance,
                   const std::vector<std::string>& objects,
                   bool rise,
                   bool fall,
                   bool min,
                   bool max,
                   bool subtract_pin_load,
                   bool pin_load,
                   bool wire_load)
  {
    auto* openroad = ord::OpenRoad::openRoad();
    auto* logger = openroad->getLogger();
    auto* sta = openroad->getSta();
    auto* network = sta->ensureLinked();
    sta::Sdc* sdc = sta->cmdSdc();
    const sta::RiseFallBoth* rf = rise_fall_py(rise, fall);
    const sta::MinMaxAll* min_max = min_max_all_py(min, max);
    for (const std::string& object : objects) {
      bool matched = false;
      for (sta::Port* port : find_top_ports_py({object}, true)) {
        matched = true;
        if (subtract_pin_load) {
          logger->warn(
              utl::STA, 486, "subtract_pin_load not allowed for port objects.");
        }
        if (pin_load || (!pin_load && !wire_load)) {
          sta->setPortExtPinCap(port, rf, min_max, capacitance, sdc);
        } else {
          sta->setPortExtWireCap(port, rf, min_max, capacitance, sdc);
        }
      }
      sta::Net* net = network->findNet(object);
      if (net != nullptr) {
        matched = true;
        if (pin_load) {
          logger->warn(utl::STA, 464, "pin_load not allowed for net objects.");
        }
        if (wire_load) {
          logger->warn(utl::STA, 465, "wire_load not allowed for net objects.");
        }
        if (rise || fall) {
          logger->warn(
              utl::STA, 466, "rise/fall not allowed for net objects.");
        }
        sta->setNetWireCap(net, subtract_pin_load, min_max, capacitance, sdc);
      }
      if (!matched) {
        logger->warn(utl::STA, 101, "object '{}' not found.", object);
      }
    }
  }

  void create_clock_py(const char* name,
                       double period,
                       const std::vector<double>& waveform,
                       bool add,
                       const char* comment,
                       const std::vector<std::string>& pin_names)
  {
    auto* openroad = ord::OpenRoad::openRoad();
    auto* sta = openroad->getSta();
    if (period <= 0.0) {
      openroad->getLogger()->error(
          utl::STA, 370, "period must be a positive float.");
    }
    if (waveform.size() % 2 != 0) {
      openroad->getLogger()->error(
          utl::STA, 371, "-waveform edge_list must have an even number of edge times.");
    }

    sta::FloatSeq waveform_seq;
    if (waveform.empty()) {
      waveform_seq.push_back(0.0);
      waveform_seq.push_back(period / 2.0);
    } else {
      double prev_edge = 0.0;
      bool first_edge = true;
      for (double edge : waveform) {
        if (!first_edge && edge < prev_edge) {
          openroad->getLogger()->error(
              utl::STA, 372, "non-increasing clock -waveform edge times.");
        }
        if (edge > period * 2.0) {
          openroad->getLogger()->error(
              utl::STA, 373, "-waveform time greater than two periods.");
        }
        waveform_seq.push_back(edge);
        prev_edge = edge;
        first_edge = false;
      }
    }

    sta::PinSet pins = find_port_pins_py(sta, pin_names);
    std::string clock_name(name != nullptr ? name : "");
    if (clock_name.empty()) {
      if (pins.empty()) {
        openroad->getLogger()->error(
            utl::STA, 369, "-name or port_pin_list must be specified.");
      }
      if (add) {
        openroad->getLogger()->error(utl::STA, 368, "-add requires -name.");
      }
      clock_name = sta->ensureLinked()->name(*pins.begin());
    }

    sta->makeClock(clock_name,
                   pins,
                   add,
                   period,
                   waveform_seq,
                   comment != nullptr ? comment : "",
                   sta->cmdMode());
  }

  sta::Clock* find_clock_error_py(sta::dbSta* sta,
                                  const std::string& clock_name,
                                  const char* arg_name)
  {
    if (clock_name.empty()) {
      return nullptr;
    }
    sta::Clock* clk = sta->cmdSdc()->findClock(clock_name);
    if (clk == nullptr) {
      ord::OpenRoad::openRoad()->getLogger()->error(
          utl::STA, 138, "{} arg '{}' clock not found.", arg_name, clock_name);
    }
    return clk;
  }

  sta::PinSet generated_clock_target_pins_py(
      sta::dbSta* sta,
      const std::vector<std::string>& object_names)
  {
    auto* openroad = ord::OpenRoad::openRoad();
    auto* logger = openroad->getLogger();
    sta::Network* network = sta->ensureLinked();
    sta::PinSet pins(network);
    for (const std::string& object_name : object_names) {
      if (object_name.empty()) {
        continue;
      }

      sta::PinSet pin_matches = find_port_pins_matching_py(sta, object_name);
      if (!pin_matches.empty()) {
        pins.insert(pin_matches.begin(), pin_matches.end());
        continue;
      }

      bool found_net = false;
      for (sta::Net* net : resolve_nets_py(sta, {object_name}, true)) {
        sta::PinSet* drivers = network->drivers(net);
        if (!drivers->empty()) {
          pins.insert(*drivers->begin());
        }
        found_net = true;
      }
      if (!found_net) {
        logger->warn(utl::STA, 101, "object '{}' not found.", object_name);
      }
    }
    return pins;
  }

  void create_generated_clock_py(const char* name,
                                 const std::vector<std::string>& object_names,
                                 bool add,
                                 const std::string& source_name,
                                 bool has_source,
                                 const std::string& master_clock_name,
                                 bool has_master_clock,
                                 int divide_by,
                                 bool has_divide_by,
                                 int multiply_by,
                                 bool has_multiply_by,
                                 double duty_cycle,
                                 bool has_duty_cycle,
                                 bool invert,
                                 bool combinational,
                                 const std::vector<int>& edges,
                                 bool has_edges,
                                 const std::vector<double>& edge_shifts,
                                 bool has_edge_shifts,
                                 const char* comment)
  {
    auto* openroad = ord::OpenRoad::openRoad();
    auto* logger = openroad->getLogger();
    auto* sta = openroad->getSta();
    sta::Network* network = sta->ensureLinked();

    sta::PinSet pins = generated_clock_target_pins_py(sta, object_names);
    if (pins.empty()) {
      logger->error(utl::STA, 374, "empty ports/pins/nets argument.");
    }

    std::string clock_name(name != nullptr ? name : "");
    if (clock_name.empty()) {
      if (add) {
        logger->error(utl::STA, 375, "-add requires -name.");
      }
      clock_name = network->pathName(*pins.begin());
    }

    if (!has_source) {
      logger->error(utl::STA, 377, "missing -source argument.");
    }
    sta::Pin* source_pin = const_cast<sta::Pin*>(
        single_port_pin_error_py(sta, source_name, "master_pin"));

    sta::Clock* master_clk = nullptr;
    if (has_master_clock) {
      master_clk = find_clock_error_py(sta, master_clock_name, "-master_clk");
      if (master_clk == nullptr) {
        logger->error(utl::STA, 378, "-master_clock argument empty.");
      }
    } else if (add) {
      logger->error(utl::STA, 379, "-add requireds -master_clock.");
    }

    if (has_divide_by && has_multiply_by) {
      logger->error(
          utl::STA, 380, "-multiply_by and -divide_by options are exclusive.");
    } else if (has_divide_by) {
      if (divide_by < 1) {
        logger->error(
            utl::STA, 381, "-divide_by is not an integer greater than one.");
      }
      if (combinational && divide_by != 1) {
        logger->error(utl::STA, 382, "-combinational implies -divide_by 1.");
      }
    } else if (has_multiply_by) {
      if (multiply_by < 1) {
        logger->error(
            utl::STA, 383, "-multiply_by is not an integer greater than one.");
      }
      if (has_duty_cycle && (duty_cycle < 0.0 || duty_cycle > 100.0)) {
        logger->error(
            utl::STA, 384, "-duty_cycle is not a float between 0 and 100.");
      }
    } else if (has_edges) {
      if (edges.size() != 3) {
        logger->error(utl::STA, 385, "-edges only supported for three edges.");
      } else {
        int prev_edge = edges.front() - 1;
        for (int edge : edges) {
          if (edge < 1) {
            logger->error(
                utl::STA,
                575,
                "-edges '{}' is not an integer greater than or equal to one.",
                edge);
          }
          if (edge <= prev_edge) {
            logger->error(
                utl::STA, 386, "edges times are not monotonically increasing.");
          }
          prev_edge = edge;
        }
      }
      if (has_edge_shifts && edge_shifts.size() != edges.size()) {
        logger->error(
            utl::STA, 387, "-edge_shift length does not match -edges length.");
      }
    } else if (combinational) {
      divide_by = 1;
      has_divide_by = true;
    } else {
      logger->error(
          utl::STA,
          388,
          "missing -multiply_by, -divide_by, -combinational or -edges argument.");
    }

    if (invert && !(has_divide_by || has_multiply_by || combinational)) {
      logger->error(
          utl::STA,
          389,
          "cannot specify -invert without -multiply_by, -divide_by or -combinational.");
    }
    if (has_duty_cycle && !has_multiply_by) {
      logger->error(utl::STA, 390, "-duty_cycle requires -multiply_by value.");
    }

    sta::IntSeq edge_seq;
    edge_seq.insert(edge_seq.end(), edges.begin(), edges.end());
    sta::FloatSeq edge_shift_seq;
    for (double shift : edge_shifts) {
      edge_shift_seq.push_back(sta->units()->timeUnit()->userToSta(shift));
    }

    sta->makeGeneratedClock(clock_name,
                            pins,
                            add,
                            source_pin,
                            master_clk,
                            has_divide_by ? divide_by : 0,
                            has_multiply_by ? multiply_by : 0,
                            has_duty_cycle ? duty_cycle : 0.0,
                            invert,
                            combinational,
                            edge_seq,
                            edge_shift_seq,
                            comment != nullptr ? comment : "",
                            sta->cmdMode());
  }

  void set_propagated_clock_py(const std::vector<std::string>& objects)
  {
    auto* openroad = ord::OpenRoad::openRoad();
    auto* sta = openroad->getSta();
    auto* logger = openroad->getLogger();
    const sta::Mode* mode = sta->cmdMode();
    for (const std::string& object : objects) {
      if (object.empty()) {
        continue;
      }
      std::vector<std::string> patterns{object};
      std::vector<std::string> clock_names
          = get_clocks_py(patterns, false, false, true);
      if (!clock_names.empty()) {
        for (const std::string& clock_name : clock_names) {
          sta::Clock* clk = sta->cmdSdc()->findClock(clock_name);
          if (clk == nullptr) {
            continue;
          }
          if (clk->isVirtual()) {
            logger->warn(utl::STA,
                         450,
                         "virtual clock {} can not be propagated.",
                         clk->name());
          } else {
            sta->setPropagatedClock(clk, mode);
          }
        }
        continue;
      }

      sta::PinSet pins = find_port_pins_matching_py(sta, object);
      if (pins.empty()) {
        logger->warn(utl::STA, 101, "object '{}' not found.", object);
      }
      for (const sta::Pin* pin : pins) {
        sta->setPropagatedClock(const_cast<sta::Pin*>(pin), mode);
      }
    }
  }

  void unset_propagated_clock_py(const std::vector<std::string>& objects)
  {
    auto* openroad = ord::OpenRoad::openRoad();
    auto* sta = openroad->getSta();
    auto* logger = openroad->getLogger();
    const sta::Mode* mode = sta->cmdMode();
    for (const std::string& object : objects) {
      if (object.empty()) {
        continue;
      }
      std::vector<std::string> patterns{object};
      std::vector<std::string> clock_names
          = get_clocks_py(patterns, false, false, true);
      if (!clock_names.empty()) {
        for (const std::string& clock_name : clock_names) {
          sta::Clock* clk = sta->cmdSdc()->findClock(clock_name);
          if (clk != nullptr) {
            sta->removePropagatedClock(clk, mode);
          }
        }
        continue;
      }

      sta::PinSet pins = find_port_pins_matching_py(sta, object);
      if (pins.empty()) {
        logger->warn(utl::STA, 101, "object '{}' not found.", object);
      }
      for (const sta::Pin* pin : pins) {
        sta->removePropagatedClock(const_cast<sta::Pin*>(pin), mode);
      }
    }
  }

  void report_design_area_metrics_py()
  {
    odb::dbDatabase* db = ord::OpenRoad::openRoad()->getDb();
    odb::dbChip* chip = db->getChip();
    if (chip == nullptr) {
      return;
    }
    odb::dbBlock* block = chip->getBlock();
    odb::blockMetrics(block, ord::OpenRoad::openRoad()->getLogger());
  }

  void report_clock_skew_metric_py(bool setup)
  {
    auto* sta = ord::OpenRoad::openRoad()->getSta();
    auto* logger = ord::OpenRoad::openRoad()->getLogger();
    const sta::SetupHold* setup_hold
        = setup ? sta::SetupHold::max() : sta::SetupHold::min();
    sta::Delay skew = sta->findWorstClkSkew(setup_hold, false);
    const char* metric_name
        = setup ? "clock__skew__setup" : "clock__skew__hold";
    logger->metric(metric_name, std::abs(sta::delayAsFloat(skew)));
  }

  void report_erc_metrics_py()
  {
    auto* sta = ord::OpenRoad::openRoad()->getSta();
    auto* logger = ord::OpenRoad::openRoad()->getLogger();

    const sta::Pin* pin;
    sta::Slew slew;
    float slack;
    float limit;
    sta->maxSlewCheck(pin, slew, slack, limit);
    const float max_slew_limit
        = std::isfinite(limit) && limit != 0.0f ? slack / limit : 0.0f;

    float capacitance;
    sta->maxCapacitanceCheck(pin, capacitance, slack, limit);
    const float max_cap_limit
        = std::isfinite(limit) && limit != 0.0f ? slack / limit : 0.0f;

    float fanout;
    const sta::Mode* mode;
    sta->maxFanoutMinSlackPin(sta->modes(), pin, fanout, limit, slack, mode);
    const float max_fanout_limit
        = std::isfinite(limit) && limit != 0.0f ? slack / limit : 0.0f;

    logger->metric("timing__drv__max_slew_limit", max_slew_limit);
    logger->metric("timing__drv__max_slew",
                   sta->maxSlewViolationCount());
    logger->metric("timing__drv__max_cap_limit", max_cap_limit);
    logger->metric("timing__drv__max_cap",
                   sta->maxCapacitanceViolationCount());
    logger->metric("timing__drv__max_fanout_limit", max_fanout_limit);
    logger->metric("timing__drv__max_fanout",
                   sta->fanoutViolationCount(sta::MinMax::max(), sta->modes()));
    logger->metric("timing__drv__setup_violation_count",
                   sta->endpointViolationCount(sta::MinMax::max()));
    logger->metric("timing__drv__hold_violation_count",
                   sta->endpointViolationCount(sta::MinMax::min()));
  }

  std::vector<std::string> timing_erc_summary_py()
  {
    auto* sta = ord::OpenRoad::openRoad()->getSta();
    std::vector<std::string> values;
    auto append = [&values](const char* key, const std::string& value) {
      values.push_back(key);
      values.push_back(value);
    };
    auto append_float = [&append](const char* key, const float value) {
      std::ostringstream stream;
      stream << value;
      append(key, stream.str());
    };
    auto append_size = [&append](const char* key, const size_t value) {
      append(key, std::to_string(value));
    };
    auto append_int = [&append](const char* key, const int value) {
      append(key, std::to_string(value));
    };

    const sta::Pin* slew_pin;
    sta::Slew slew;
    float slack;
    float limit;
    sta->maxSlewCheck(slew_pin, slew, slack, limit);
    append_float("max_slew_check_slack",
                 sta->units()->timeUnit()->staToUser(slack));
    append_float("max_slew_check_limit",
                 sta->units()->timeUnit()->staToUser(limit));

    const sta::Pin* fanout_pin;
    float fanout;
    const sta::Mode* mode;
    sta->maxFanoutMinSlackPin(sta->modes(),
                              fanout_pin,
                              fanout,
                              limit,
                              slack,
                              mode);
    append_float("max_fanout_check_slack", slack);
    append_float("max_fanout_check_limit", limit);

    const sta::Pin* cap_pin;
    float capacitance;
    sta->maxCapacitanceCheck(cap_pin, capacitance, slack, limit);
    append_float("max_capacitance_check_slack",
                 sta->units()->capacitanceUnit()->staToUser(slack));
    append_float("max_capacitance_check_limit",
                 sta->units()->capacitanceUnit()->staToUser(limit));

    append_size("max_slew_violation_count", sta->maxSlewViolationCount());
    append_size("max_fanout_violation_count",
                sta->fanoutViolationCount(sta::MinMax::max(), sta->modes()));
    append_size("max_capacitance_violation_count",
                sta->maxCapacitanceViolationCount());
    append_int("setup_violation_count",
               sta->endpointViolationCount(sta::MinMax::max()));
    append_int("hold_violation_count",
               sta->endpointViolationCount(sta::MinMax::min()));
    return values;
  }

  std::vector<std::string> timing_report_scalar_summary_py()
  {
    auto* sta = ord::OpenRoad::openRoad()->getSta();
    sta::Network* network = sta->cmdNetwork();
    const sta::Sdc* sdc = sta->cmdSdc();
    std::vector<std::string> values;
    auto append = [&values](const char* key, const std::string& value) {
      values.push_back(key);
      values.push_back(value);
    };
    auto append_time = [sta, &append](const char* key, float value) {
      append(key, sta->units()->timeUnit()->asString(value, 4));
    };

    auto find_path_ends = [sta](sta::ExceptionFrom* from,
                                sta::ExceptionTo* to,
                                const sta::MinMaxAll* min_max) {
      sta->ensureGraph();
      sta->searchPreamble();

      sta::StringSeq group_names;
      return sta->search()->findPathEnds(from,
                                         nullptr,
                                         to,
                                         false,
                                         sta->scenes(),
                                         min_max,
                                         1,
                                         1,
                                         false,
                                         false,
                                         -sta::INF,
                                         sta::INF,
                                         true,
                                         group_names,
                                         true,
                                         true,
                                         true,
                                         true,
                                         true,
                                         true);
    };

    sta::PathEndSeq critical_paths
        = find_path_ends(nullptr, nullptr, sta::MinMaxAll::max());
    if (!critical_paths.empty() && critical_paths[0] != nullptr) {
      sta::PathEnd* path_end = critical_paths[0];
      sta::Path* path = path_end->path();
      if (path != nullptr) {
        append_time("critical_path_delay",
                    sta::delayAsFloat(path->arrival(), path->minMax(sta), sta));
      } else {
        append("critical_path_delay", "-1");
      }
      append_time("critical_path_slack",
                  sta::delayAsFloat(path_end->slack(sta),
                                    path_end->minMax(sta),
                                    sta));
    } else {
      append("critical_path_delay", "-1");
      append("critical_path_slack", "0");
    }

    sta::InstanceSet register_insts
        = sta->findRegisterInstances(nullptr,
                                     sta::RiseFallBoth::riseFall(),
                                     true,
                                     true,
                                     sta->cmdMode());
    append("register_count", std::to_string(register_insts.size()));

    if (!register_insts.empty()) {
      auto* from_pins = new sta::PinSet(network);
      for (const sta::Port* port : sdc->allInputs(false)) {
        sta::Pin* pin = network->findPin(network->topInstance(), port);
        if (pin != nullptr) {
          from_pins->insert(pin);
        }
      }
      auto* to_insts = new sta::InstanceSet(register_insts);
      sta::ExceptionFrom* from
          = sta->makeExceptionFrom(from_pins,
                                   nullptr,
                                   nullptr,
                                   sta::RiseFallBoth::riseFall(),
                                   sdc);
      sta::ExceptionTo* to = sta->makeExceptionTo(nullptr,
                                                  nullptr,
                                                  to_insts,
                                                  sta::RiseFallBoth::riseFall(),
                                                  sta::RiseFallBoth::riseFall(),
                                                  sdc);
      sta::PathEndSeq max_paths = find_path_ends(from, to, sta::MinMaxAll::max());
      if (!max_paths.empty() && max_paths[0] != nullptr) {
        sta::PathEnd* path_end = max_paths[0];
        append_time("input_to_register_target_clk_delay_max_path",
                    sta::delayAsFloat(path_end->targetClkDelay(sta),
                                      path_end->minMax(sta),
                                      sta));
      } else {
        append("input_to_register_target_clk_delay_max_path", "0");
      }

      from_pins = new sta::PinSet(network);
      for (const sta::Port* port : sdc->allInputs(false)) {
        sta::Pin* pin = network->findPin(network->topInstance(), port);
        if (pin != nullptr) {
          from_pins->insert(pin);
        }
      }
      to_insts = new sta::InstanceSet(register_insts);
      from = sta->makeExceptionFrom(from_pins,
                                    nullptr,
                                    nullptr,
                                    sta::RiseFallBoth::riseFall(),
                                    sdc);
      to = sta->makeExceptionTo(nullptr,
                                nullptr,
                                to_insts,
                                sta::RiseFallBoth::riseFall(),
                                sta::RiseFallBoth::riseFall(),
                                sdc);
      sta::PathEndSeq min_paths = find_path_ends(from, to, sta::MinMaxAll::min());
      if (!min_paths.empty() && min_paths[0] != nullptr) {
        sta::PathEnd* path_end = min_paths[0];
        append_time("input_to_register_target_clk_delay_min_path",
                    sta::delayAsFloat(path_end->targetClkDelay(sta),
                                      path_end->minMax(sta),
                                      sta));
        append_time("input_to_register_source_clk_latency_min_path",
                    sta::delayAsFloat(path_end->sourceClkLatency(sta),
                                      path_end->minMax(sta),
                                      sta));
      } else {
        append("input_to_register_target_clk_delay_min_path", "0");
        append("input_to_register_source_clk_latency_min_path", "0");
      }
    }

    return values;
  }

  std::string scientific_string_py(const double value, const int precision)
  {
    std::ostringstream stream;
    stream << std::scientific << std::setprecision(precision) << value;
    return stream.str();
  }

  std::string default_number_string_py(const double value)
  {
    if (std::floor(value) == value) {
      std::ostringstream stream;
      stream << std::fixed << std::setprecision(1) << value;
      return stream.str();
    }
    std::ostringstream stream;
    stream << value;
    return stream.str();
  }

  std::string high_precision_string_py(const double value)
  {
    std::ostringstream stream;
    stream << std::setprecision(17) << value;
    return stream.str();
  }

  sta::NetSeq matched_sta_nets_py(sta::Sta* sta, sta::Network* network)
  {
    sta::PatternMatch matcher("*", false, false, sta->tclInterp());
    return network->findNetsMatching(sta->currentInstance(), &matcher);
  }

  std::vector<std::string> net_wire_rc_py()
  {
    auto* openroad = ord::OpenRoad::openRoad();
    auto* sta = openroad->getSta();
    auto* network = sta->ensureLinked();
    sta::Scene* scene = sta->cmdScene();
    auto* parasitics = scene->parasitics(sta::MinMax::max());
    std::vector<std::string> values;

    for (const sta::Net* net : matched_sta_nets_py(sta, network)) {
      float pin_cap = 0.0f;
      float wire_cap = 0.0f;
      sta->connectedCap(net,
                        scene,
                        sta::MinMax::max(),
                        pin_cap,
                        wire_cap);

      double wire_res = 0.0;
      auto* parasitic = parasitics->findParasiticNetwork(net);
      if (parasitic != nullptr) {
        for (auto* resistor : parasitics->resistors(parasitic)) {
          wire_res += parasitics->value(resistor);
        }
      }

      values.push_back(network->pathName(net));
      values.push_back(high_precision_string_py(wire_res));
      values.push_back(high_precision_string_py(wire_cap));
    }

    return values;
  }

  std::string net_rc_stack_header_py()
  {
    auto* db = ord::OpenRoad::openRoad()->getDb();
    auto* tech = db->getTech();
    std::ostringstream stream;
    stream << "# stack:";
    for (auto* layer : tech->getLayers()) {
      stream << " " << layer->getName();
      if (layer->getRoutingLevel() != 0) {
        stream << "(routing)";
      } else if (layer->getResistance() != 0.0) {
        stream << "(" << scientific_string_py(layer->getResistance(), 4)
               << ")";
      }
    }
    return stream.str();
  }

  std::vector<std::string> net_rc_layer_rows_py(bool use_drt_data)
  {
    auto* openroad = ord::OpenRoad::openRoad();
    auto* sta = openroad->getSta();
    auto* network = sta->ensureLinked();
    auto* db_network = openroad->getDbNetwork();
    auto* db = openroad->getDb();
    auto* chip = db->getChip();
    auto* block = chip == nullptr ? nullptr : chip->getBlock();
    if (block == nullptr) {
      return {};
    }

    auto* tech = db->getTech();
    std::vector<std::string> rows;
    for (const sta::Net* sta_net : matched_sta_nets_py(sta, network)) {
      odb::dbNet* db_net = db_network->staToDb(sta_net);
      if (db_net == nullptr) {
        continue;
      }

      const odb::dbSigType sig_type = db_net->getSigType();
      if (sig_type != odb::dbSigType::CLOCK
          && sig_type != odb::dbSigType::SIGNAL) {
        continue;
      }
      if (use_drt_data && db_net->getWire() == nullptr) {
        continue;
      }

      const std::vector<int> layer_lengths
          = use_drt_data
                ? openroad->getTritonRoute()->routeLayerLengths(
                    db_net->getWire())
                : openroad->getGlobalRouter()->routeLayerLengths(db_net);

      std::ostringstream stream;
      stream << network->pathName(sta_net) << ","
             << (sig_type == odb::dbSigType::CLOCK ? "clock" : "signal");
      for (auto* layer : tech->getLayers()) {
        const int layer_number = layer->getNumber();
        const int length
            = layer_number >= 0
                      && static_cast<size_t>(layer_number) < layer_lengths.size()
                  ? layer_lengths[layer_number]
                  : 0;
        stream << ",";
        if (layer->getRoutingLevel() != 0) {
          stream << default_number_string_py(block->dbuToMicrons(length));
        } else {
          stream << length;
        }
      }
      rows.push_back(stream.str());
    }

    return rows;
  }

  void report_fmax_metric_py()
  {
    auto* sta = ord::OpenRoad::openRoad()->getSta();
    auto* logger = ord::OpenRoad::openRoad()->getLogger();
    float fmax_metric = 0.0f;
    for (const sta::Clock* clk : sta->cmdMode()->sdc()->clocks()) {
      const float min_period = sta->findClkMinPeriod(clk, true);
      if (min_period == 0.0f) {
        continue;
      }
      const float fmax = 1.0f / min_period;
      logger->metric(std::string("timing__fmax__clock:") + clk->name(), fmax);
      fmax_metric = std::max(fmax_metric, fmax);
    }
    if (fmax_metric > 0.0f) {
      logger->metric("timing__fmax", fmax_metric);
    }
  }

  void report_power_metric_py(const sta::Scene* corner)
  {
    auto* sta = ord::OpenRoad::openRoad()->getSta();
    auto* logger = ord::OpenRoad::openRoad()->getLogger();
    sta::PowerResult total, sequential, combinational, clock, macro, pad;
    sta->power(corner, total, sequential, combinational, clock, macro, pad);
    logger->metric("power__internal__total", total.internal());
    logger->metric("power__switching__total", total.switching());
    logger->metric("power__leakage__total", total.leakage());
    logger->metric("power__total", total.total());
  }

  std::string report_tns_text_py(bool min, bool max, int digits)
  {
    auto* sta = ord::OpenRoad::openRoad()->getSta();
    const sta::MinMax* min_max = report_min_max_py(min, max);
    const sta::Slack slack = sta->totalNegativeSlack(min_max);
    std::ostringstream stream;
    stream << "tns " << min_max->to_string() << " "
           << sta::delayAsString(slack, min_max, digits, sta) << "\n";
    return stream.str();
  }

  std::string report_wns_text_py(bool min, bool max, int digits)
  {
    auto* sta = ord::OpenRoad::openRoad()->getSta();
    const sta::MinMax* min_max = report_min_max_py(min, max);
    sta::Slack slack;
    sta::Vertex* worst_vertex;
    sta->worstSlack(min_max, slack, worst_vertex);
    if (sta::delayAsFloat(slack, min_max, sta) > 0.0) {
      slack = 0.0;
    }
    std::ostringstream stream;
    stream << "wns " << min_max->to_string() << " "
           << sta::delayAsString(slack, min_max, digits, sta) << "\n";
    return stream.str();
  }

  std::string report_worst_slack_text_py(bool min, bool max, int digits)
  {
    auto* sta = ord::OpenRoad::openRoad()->getSta();
    const sta::MinMax* min_max = report_min_max_py(min, max);
    sta::Slack slack;
    sta::Vertex* worst_vertex;
    sta->worstSlack(min_max, slack, worst_vertex);
    std::ostringstream stream;
    stream << "worst slack " << min_max->to_string() << " "
           << sta::delayAsString(slack, min_max, digits, sta) << "\n";
    return stream.str();
  }

  std::string report_clock_min_period_text_py(bool include_port_paths,
                                              int digits)
  {
    auto* sta = ord::OpenRoad::openRoad()->getSta();
    std::vector<const sta::Clock*> clocks;
    for (const sta::Clock* clk : sta->cmdMode()->sdc()->clocks()) {
      clocks.push_back(clk);
    }
    std::sort(clocks.begin(),
              clocks.end(),
              [](const sta::Clock* lhs, const sta::Clock* rhs) {
                return lhs->name() < rhs->name();
              });

    std::ostringstream stream;
    for (const sta::Clock* clk : clocks) {
      const float min_period = sta->findClkMinPeriod(clk, include_port_paths);
      std::string fmax = "inf";
      if (min_period != 0.0f) {
        std::ostringstream fmax_stream;
        fmax_stream << std::fixed << std::setprecision(2)
                    << (1.0e-6 / min_period);
        fmax = fmax_stream.str();
      }
      stream << clk->name() << " period_min = "
             << sta->units()->timeUnit()->asString(min_period, digits)
             << " fmax = " << fmax << "\n";
    }
    return stream.str();
  }

  std::string report_clock_skew_text_py(bool setup,
                                        bool hold,
                                        bool include_internal_latency,
                                        int digits)
  {
    auto* sta = ord::OpenRoad::openRoad()->getSta();
    if (setup && hold) {
      throw std::runtime_error("report_clock_skew -setup and -hold are mutually exclusive options.");
    }
    const sta::SetupHold* setup_hold
        = (!setup && hold) ? sta::SetupHold::min() : sta::SetupHold::max();
    sta::ConstClockSeq clocks;
    for (const sta::Clock* clk : sta->cmdMode()->sdc()->clocks()) {
      clocks.push_back(clk);
    }
    if (clocks.empty()) {
      return "";
    }

    auto* report = sta->report();
    report->redirectStringBegin();
    try {
      sta::SceneSeq scenes = sta->scenes();
      sta->reportClkSkew(clocks,
                         scenes,
                         setup_hold,
                         include_internal_latency,
                         digits);
    } catch (...) {
      report->redirectStringEnd();
      throw;
    }
    return report->redirectStringEnd();
  }

  std::string report_check_types_text_py(bool max_slew,
                                         bool max_capacitance,
                                         bool max_fanout,
                                         bool violators,
                                         bool verbose,
                                         int max_count)
  {
    if (max_count <= 0) {
      throw std::runtime_error("report_check_types -max_count must be positive.");
    }

    auto* sta = ord::OpenRoad::openRoad()->getSta();
    auto* report = sta->report();
    report->redirectStringBegin();
    try {
      sta::SceneSeq scenes = sta->scenes();
      if (max_slew) {
        sta->reportSlewChecks(nullptr,
                              static_cast<size_t>(max_count),
                              violators,
                              verbose,
                              scenes,
                              sta::MinMax::max());
      }
      if (max_fanout) {
        sta->reportFanoutChecks(nullptr,
                                static_cast<size_t>(max_count),
                                violators,
                                verbose,
                                scenes,
                                sta::MinMax::max());
      }
      if (max_capacitance) {
        sta->reportCapacitanceChecks(nullptr,
                                     static_cast<size_t>(max_count),
                                     violators,
                                     verbose,
                                     scenes,
                                     sta::MinMax::max());
      }
    } catch (...) {
      report->redirectStringEnd();
      throw;
    }
    return report->redirectStringEnd();
  }

  sta::ReportPathFormat report_path_format_py(const std::string& format)
  {
    if (format == "full") {
      return sta::ReportPathFormat::full;
    }
    if (format == "full_clock") {
      return sta::ReportPathFormat::full_clock;
    }
    if (format == "full_clock_expanded") {
      return sta::ReportPathFormat::full_clock_expanded;
    }
    if (format == "short") {
      return sta::ReportPathFormat::shorter;
    }
    if (format == "end") {
      return sta::ReportPathFormat::endpoint;
    }
    if (format == "summary") {
      return sta::ReportPathFormat::summary;
    }
    if (format == "slack_only") {
      return sta::ReportPathFormat::slack_only;
    }
    if (format == "json") {
      return sta::ReportPathFormat::json;
    }
    throw std::runtime_error("report_checks -format " + format
                             + " not recognized.");
  }

  void set_report_path_fields_py(sta::dbSta* sta,
                                 const std::vector<std::string>& fields)
  {
    bool report_input_pin = false;
    bool report_hier_pins = false;
    bool report_net = false;
    bool report_cap = false;
    bool report_slew = false;
    bool report_fanout = false;
    bool report_variation = false;
    bool report_src_attr = false;
    bool report_orig_name = false;

    for (const std::string& field : fields) {
      if (field.rfind("input", 0) == 0) {
        report_input_pin = true;
      } else if (field.rfind("hier", 0) == 0) {
        report_hier_pins = true;
      } else if (field.rfind("cap", 0) == 0) {
        report_cap = true;
      } else if (field == "net") {
        report_net = true;
      } else if (field == "slew") {
        report_slew = true;
      } else if (field == "fanout") {
        report_fanout = true;
      } else if (field.rfind("variation", 0) == 0) {
        report_variation = true;
      } else if (field.rfind("src", 0) == 0) {
        report_src_attr = true;
      } else if (field.rfind("orig", 0) == 0) {
        report_orig_name = true;
      } else {
        throw std::runtime_error("report_checks field " + field
                                 + " not recognized.");
      }
    }

    sta->setReportPathFields(report_input_pin,
                             report_hier_pins,
                             report_net,
                             report_cap,
                             report_slew,
                             report_fanout,
                             report_variation,
                             report_src_attr,
                             report_orig_name);
  }

  std::string report_checks_text_py(bool path_delay_min,
                                    bool path_delay_max,
                                    bool unconstrained,
                                    bool from_all_registers,
                                    bool to_all_registers,
                                    const std::vector<std::string>& fields,
                                    const std::string& format,
                                    int digits,
                                    bool no_line_splits)
  {
    if (path_delay_min && path_delay_max) {
      throw std::runtime_error("report_checks_text_py supports one path_delay at a time.");
    }
    if (digits < 0) {
      throw std::runtime_error("report_checks -digits must be non-negative.");
    }

    auto* sta = ord::OpenRoad::openRoad()->getSta();
    sta->setReportPathFormat(report_path_format_py(format));
    set_report_path_fields_py(sta, fields);
    sta->setReportPathDigits(digits);
    sta->setReportPathNoSplit(no_line_splits);

    const sta::MinMaxAll* min_max = sta::MinMaxAll::max();
    if (path_delay_min) {
      min_max = sta::MinMaxAll::min();
    } else if (path_delay_max) {
      min_max = sta::MinMaxAll::max();
    }

    sta::ExceptionFrom* from = nullptr;
    sta::ExceptionTo* to = nullptr;
    if (from_all_registers || to_all_registers) {
      sta->ensureLinked();
      sta::InstanceSet register_insts
          = sta->findRegisterInstances(nullptr,
                                       sta::RiseFallBoth::riseFall(),
                                       true,
                                       true,
                                       sta->cmdMode());
      if (register_insts.empty()) {
        return "";
      }
      if (from_all_registers && !register_insts.empty()) {
        from = sta->makeExceptionFrom(nullptr,
                                      nullptr,
                                      new sta::InstanceSet(register_insts),
                                      sta::RiseFallBoth::riseFall(),
                                      sta->cmdSdc());
      }
      if (to_all_registers && !register_insts.empty()) {
        to = sta->makeExceptionTo(nullptr,
                                  nullptr,
                                  new sta::InstanceSet(register_insts),
                                  sta::RiseFallBoth::riseFall(),
                                  sta::RiseFallBoth::riseFall(),
                                  sta->cmdSdc());
      }
      sta->checkExceptionFromPins(from, "", 0, sta->cmdSdc());
      sta->checkExceptionToPins(to, "", 0, sta->cmdSdc());
    }

    sta::StringSeq group_names;
    auto path_ends = sta->findPathEnds(from,
                                       nullptr,
                                       to,
                                       unconstrained,
                                       sta->scenes(),
                                       min_max,
                                       1,
                                       1,
                                       false,
                                       false,
                                       -sta::INF,
                                       sta::INF,
                                       false,
                                       group_names,
                                       true,
                                       true,
                                       true,
                                       true,
                                       true,
                                       true);

    auto* report = sta->report();
    report->redirectStringBegin();
    try {
      sta->reportPathEnds(&path_ends);
    } catch (...) {
      report->redirectStringEnd();
      throw;
    }
    return report->redirectStringEnd();
  }

  std::string report_power_text_py(const sta::Scene* scene, int digits)
  {
    auto* sta = ord::OpenRoad::openRoad()->getSta();
    auto* report = sta->report();
    report->redirectStringBegin();
    try {
      sta->reportPowerDesign(scene, digits);
    } catch (...) {
      report->redirectStringEnd();
      throw;
    }
    std::string text = report->redirectStringEnd();
    return text;
  }

  void report_units_metric_py()
  {
    auto* sta = ord::OpenRoad::openRoad()->getSta();
    auto* logger = ord::OpenRoad::openRoad()->getLogger();
    logger->pushMetricsStage("run__flow__platform__{}_units");
    for (const char* unit_name : {"time",
                                  "capacitance",
                                  "resistance",
                                  "voltage",
                                  "current",
                                  "power",
                                  "distance"}) {
      sta::Unit* unit = sta->units()->find(unit_name);
      if (unit != nullptr) {
        logger->metric(unit_name,
                       std::string("1") + unit->scaleAbbreviation()
                           + unit->suffix());
      }
    }
    logger->popMetricsStage();
  }

  void save_image_gui_py(const char* filename,
                         double x0,
                         double y0,
                         double x1,
                         double y1,
                         int width,
                         double resolution,
                         const std::vector<std::string>& display_option_names,
                         const std::vector<int>& display_option_values)
  {
    if (display_option_names.size() != display_option_values.size()) {
      ord::OpenRoad::openRoad()->getLogger()->error(
          utl::GUI, 19, "Display option names and values size mismatch.");
    }

    auto* db = ord::OpenRoad::openRoad()->getDb();
    const int dbu_per_micron = db->getDbuPerMicron();
    odb::Rect area(x0 * dbu_per_micron,
                   y0 * dbu_per_micron,
                   x1 * dbu_per_micron,
                   y1 * dbu_per_micron);
    std::map<std::string, bool> display_settings;
    for (size_t i = 0; i < display_option_names.size(); i++) {
      display_settings[display_option_names[i]] = display_option_values[i] != 0;
    }
    gui::Gui::get()->saveImage(
        filename, area, width, resolution, display_settings);
  }

  std::string create_toolbar_button_py(const std::string& name,
                                       const std::string& text,
                                       const std::string& script,
                                       bool echo)
  {
    return gui::Gui::get()->addToolbarButton(name, text, script, echo);
  }

  std::string create_menu_item_py(const std::string& name,
                                  const std::string& path,
                                  const std::string& text,
                                  const std::string& script,
                                  const std::string& shortcut,
                                  bool echo)
  {
    return gui::Gui::get()->addMenuItem(name, path, text, script, shortcut, echo);
  }

  void save_image_web_py(const char* filename,
                         int x0,
                         int y0,
                         int x1,
                         int y1,
                         int width,
                         double resolution,
                         const char* vis_json)
  {
    web::WebServer* server = ord::OpenRoad::openRoad()->getWebServer();
    server->saveImage(
        filename, x0, y0, x1, y1, width, resolution, vis_json ? vis_json : "");
  }

  void web_server_py(int port, bool stop)
  {
    web::WebServer* server = ord::OpenRoad::openRoad()->getWebServer();
    if (stop) {
      server->requestStop();
      return;
    }
    server->serve(port);
    server->waitForStop();
    if (server->exitRequested()) {
      std::exit(EXIT_SUCCESS);
    }
  }

  void web_save_report_py(const char* filename, int max_setup, int max_hold)
  {
    web::WebServer* server = ord::OpenRoad::openRoad()->getWebServer();
    server->saveReport(filename, max_setup, max_hold);
  }

  bool check_corner_wire_caps_py()
  {
    auto* estimate_parasitics
        = ord::OpenRoad::openRoad()->getEstimateParasitics();
    auto* logger = ord::OpenRoad::openRoad()->getLogger();
    bool have_rc = true;
    for (sta::Scene* corner : estimate_parasitics->getDbNetwork()->scenes()) {
      if (estimate_parasitics->wireSignalCapacitance(corner) == 0.0) {
        logger->warn(utl::EST,
                     18,
                     "wire capacitance for corner {} is zero. Use the "
                     "set_wire_rc command to set wire resistance and "
                     "capacitance.",
                     corner->name());
        have_rc = false;
      }
    }
    return have_rc;
  }

  std::vector<sta::Scene*> scenes_for_corner_py(sta::dbSta* sta,
                                                const char* corner_name)
  {
    if (corner_name == nullptr || std::strlen(corner_name) == 0) {
      return sta->scenes();
    }
    sta::Scene* corner = sta->findScene(corner_name);
    if (corner == nullptr) {
      ord::OpenRoad::openRoad()->getLogger()->error(
          utl::STA, 576, "corner '{}' not found.", corner_name);
    }
    return std::vector<sta::Scene*>{corner};
  }

  odb::dbTechLayer* find_est_layer_py(odb::dbTech* tech,
                                      const char* layer_name,
                                      int error_id,
                                      const char* object_type)
  {
    if (tech == nullptr) {
      ord::OpenRoad::openRoad()->getLogger()->error(
          utl::EST, 200, "No technology has been read.");
    }
    odb::dbTechLayer* layer = tech->findLayer(layer_name);
    if (layer == nullptr) {
      ord::OpenRoad::openRoad()->getLogger()->error(
          utl::EST, error_id, "{} {} not found.", object_type, layer_name);
    }
    return layer;
  }

  void set_dblayer_wire_rc_py(odb::dbTechLayer* layer, double res, double cap)
  {
    layer->setEdgeCapacitance(0.0);
    const double dbu_per_micron
        = ord::OpenRoad::openRoad()->getDb()->getDbuPerMicron();
    const double wire_width = layer->getWidth() / dbu_per_micron;
    const double cap_per_square = wire_width != 0.0 ? cap * 1.0e6 / wire_width : 0.0;
    const double res_per_square = wire_width * 1.0e-6 * res;
    layer->setCapacitance(cap_per_square);
    layer->setResistance(res_per_square);
  }

  std::pair<double, double> dblayer_wire_rc_pair_py(odb::dbTechLayer* layer)
  {
    double wire_res = 0.0;
    double wire_cap = 0.0;
    db_layer_wire_rc_py(layer,
                        ord::OpenRoad::openRoad()->getDb()->getDbuPerMicron(),
                        wire_res,
                        wire_cap);
    return std::make_pair(wire_res, wire_cap);
  }

  void set_layer_rc_py(const char* layer_name,
                       const char* via_name,
                       const char* corner_name,
                       double res,
                       double cap)
  {
    auto* openroad = ord::OpenRoad::openRoad();
    auto* logger = openroad->getLogger();
    auto* sta = openroad->getSta();
    odb::dbTech* tech = openroad->getDb()->getTech();

    const bool has_layer = layer_name != nullptr && std::strlen(layer_name) > 0;
    const bool has_via = via_name != nullptr && std::strlen(via_name) > 0;
    if (has_layer && has_via) {
      logger->error(utl::EST, 201, "Use -layer or -via but not both.");
    }
    if (!has_layer && !has_via) {
      logger->error(utl::EST, 209, "missing -layer or -via argument.");
    }

    std::vector<sta::Scene*> corners = scenes_for_corner_py(sta, corner_name);
    if (has_layer) {
      odb::dbTechLayer* layer = find_est_layer_py(tech, layer_name, 202, "layer");
      if (layer->getRoutingLevel() == 0) {
        logger->error(utl::EST, 203, "{} is not a routing layer.", layer_name);
      }
      if (res == 0.0 && cap == 0.0) {
        logger->error(
            utl::EST, 204, "missing -capacitance or -resistance argument.");
      }
      if (corner_name == nullptr || std::strlen(corner_name) == 0) {
        set_dblayer_wire_rc_py(layer, res, cap);
      }
      auto* estimate_parasitics = openroad->getEstimateParasitics();
      for (sta::Scene* corner : corners) {
        estimate_parasitics->setLayerRC(layer, corner, res, cap);
      }
      return;
    }

    odb::dbTechLayer* via = find_est_layer_py(tech, via_name, 205, "via");
    if (cap != 0.0) {
      logger->warn(utl::EST, 206, "-capacitance not supported for vias.");
    }
    if (res == 0.0) {
      logger->error(utl::EST, 208, "no -resistance specified for via.");
    }
    if (corner_name == nullptr || std::strlen(corner_name) == 0) {
      via->setResistance(res);
    }
    auto* estimate_parasitics = openroad->getEstimateParasitics();
    for (sta::Scene* corner : corners) {
      estimate_parasitics->setLayerRC(via, corner, res, 0.0);
    }
  }

  void set_wire_rc_py(bool clock,
                      bool signal,
                      const char* layer_name,
                      const std::vector<std::string>& layer_names,
                      const char* corner_name,
                      double res,
                      double cap,
                      double h_res,
                      double h_cap,
                      double v_res,
                      double v_cap)
  {
    auto* openroad = ord::OpenRoad::openRoad();
    auto* logger = openroad->getLogger();
    auto* sta = openroad->getSta();
    odb::dbTech* tech = openroad->getDb()->getTech();

    double h_wire_res = h_res != 0.0 ? h_res : res;
    double h_wire_cap = h_cap != 0.0 ? h_cap : cap;
    double v_wire_res = v_res != 0.0 ? v_res : res;
    double v_wire_cap = v_cap != 0.0 ? v_cap : cap;
    const bool has_layer = layer_name != nullptr && std::strlen(layer_name) > 0;

    if (!layer_names.empty() && has_layer) {
      logger->error(utl::EST, 6, "Use -layers or -layer but not both.");
    }

    if (!layer_names.empty()) {
      double total_h_wire_res = 0.0;
      double total_h_wire_cap = 0.0;
      double total_v_wire_res = 0.0;
      double total_v_wire_cap = 0.0;
      int h_layers = 0;
      int v_layers = 0;
      for (const std::string& name : layer_names) {
        odb::dbTechLayer* layer = find_est_layer_py(tech, name.c_str(), 2, "layer");
        std::pair<double, double> rc;
        if (corner_name == nullptr || std::strlen(corner_name) == 0) {
          rc = dblayer_wire_rc_pair_py(layer);
        } else {
          sta::Scene* corner = sta->findScene(corner_name);
          if (corner == nullptr) {
            logger->error(utl::STA, 576, "corner '{}' not found.", corner_name);
          }
          double layer_res = 0.0;
          double layer_cap = 0.0;
          openroad->getEstimateParasitics()->layerRC(
              layer, corner, layer_res, layer_cap);
          rc = std::make_pair(layer_res, layer_cap);
        }
        const odb::dbTechLayerDir direction = layer->getDirection();
        if (direction == odb::dbTechLayerDir::HORIZONTAL) {
          total_h_wire_res += rc.first;
          total_h_wire_cap += rc.second;
          h_layers++;
        } else if (direction == odb::dbTechLayerDir::VERTICAL) {
          total_v_wire_res += rc.first;
          total_v_wire_cap += rc.second;
          v_layers++;
        } else {
          total_h_wire_res += rc.first;
          total_h_wire_cap += rc.second;
          h_layers++;
          total_v_wire_res += rc.first;
          total_v_wire_cap += rc.second;
          v_layers++;
        }
        if (clock || !signal) {
          openroad->getEstimateParasitics()->addClkLayer(layer);
        }
        if (signal || !clock) {
          openroad->getEstimateParasitics()->addSignalLayer(layer);
        }
      }
      if (h_layers == 0) {
        logger->error(utl::EST, 16, "No horizontal layer specified.");
      }
      if (v_layers == 0) {
        logger->error(utl::EST, 17, "No vertical layer specified.");
      }
      h_wire_res = total_h_wire_res / h_layers;
      h_wire_cap = total_h_wire_cap / h_layers;
      v_wire_res = total_v_wire_res / v_layers;
      v_wire_cap = total_v_wire_cap / v_layers;
    } else if (has_layer) {
      odb::dbTechLayer* layer = find_est_layer_py(tech, layer_name, 15, "layer");
      std::pair<double, double> rc;
      if (corner_name == nullptr || std::strlen(corner_name) == 0) {
        rc = dblayer_wire_rc_pair_py(layer);
      } else {
        sta::Scene* corner = sta->findScene(corner_name);
        if (corner == nullptr) {
          logger->error(utl::STA, 576, "corner '{}' not found.", corner_name);
        }
        openroad->getEstimateParasitics()->layerRC(
            layer, corner, rc.first, rc.second);
      }
      h_wire_res = rc.first;
      h_wire_cap = rc.second;
      v_wire_res = rc.first;
      v_wire_cap = rc.second;
      if (clock || !signal) {
        openroad->getEstimateParasitics()->addClkLayer(layer);
      }
      if (signal || !clock) {
        openroad->getEstimateParasitics()->addSignalLayer(layer);
      }
    }

    if (!clock && !signal) {
      clock = true;
      signal = true;
    }
    const char* signal_clk = signal && clock ? "Signal/clock" : signal ? "Signal" : "Clock";
    if (h_wire_res == 0.0) {
      logger->warn(utl::EST, 10, "{} horizontal wire resistance is 0.", signal_clk);
    }
    if (v_wire_res == 0.0) {
      logger->warn(utl::EST, 11, "{} vertical wire resistance is 0.", signal_clk);
    }
    if (h_wire_cap == 0.0) {
      logger->warn(utl::EST, 12, "{} horizontal wire capacitance is 0.", signal_clk);
    }
    if (v_wire_cap == 0.0) {
      logger->warn(utl::EST, 13, "{} vertical wire capacitance is 0.", signal_clk);
    }

    std::vector<sta::Scene*> corners = scenes_for_corner_py(sta, corner_name);
    auto* estimate_parasitics = openroad->getEstimateParasitics();
    for (sta::Scene* corner : corners) {
      if (signal) {
        estimate_parasitics->setHWireSignalRC(corner, h_wire_res, h_wire_cap);
        estimate_parasitics->setVWireSignalRC(corner, v_wire_res, v_wire_cap);
      }
      if (clock) {
        estimate_parasitics->setHWireClkRC(corner, h_wire_res, h_wire_cap);
        estimate_parasitics->setVWireClkRC(corner, v_wire_res, v_wire_cap);
      }
    }
  }

  void set_routing_alpha_py(double alpha,
                            const std::vector<std::string>& net_names,
                            int min_fanout,
                            double min_hpwl_microns)
  {
    auto* openroad = ord::OpenRoad::openRoad();
    auto* logger = openroad->getLogger();
    auto* builder = openroad->getSteinerTreeBuilder();
    if (alpha < 0.0 || alpha > 1.0) {
      logger->error(
          utl::STT, 1, "The alpha value must be between 0.0 and 1.0.");
    }

    if (!net_names.empty()) {
      odb::dbBlock* block = get_db_block();
      if (block == nullptr) {
        logger->error(utl::STT, 4, "No design block found.");
      }
      for (const std::string& net_name : net_names) {
        odb::dbNet* net = block->findNet(net_name.c_str());
        if (net == nullptr) {
          logger->error(utl::STT, 5, "net '{}' not found.", net_name);
        }
        builder->setNetAlpha(net, alpha);
      }
      return;
    }

    if (min_fanout > 0) {
      builder->setMinFanoutAlpha(min_fanout, alpha);
      return;
    }

    if (min_hpwl_microns > 0.0) {
      odb::dbBlock* block = get_db_block();
      if (block == nullptr) {
        logger->error(utl::STT, 6, "No design block found.");
      }
      builder->setMinHPWLAlpha(block->micronsToDbu(min_hpwl_microns), alpha);
      return;
    }

    builder->setAlpha(alpha);
  }

  void suppress_msg_py(const std::vector<int>& msg_ids)
  {
    auto* sta = ord::OpenRoad::openRoad()->getSta();
    for (int msg_id : msg_ids) {
      sta->report()->suppressMsgId(msg_id);
    }
  }

  void unsuppress_msg_py(const std::vector<int>& msg_ids)
  {
    auto* sta = ord::OpenRoad::openRoad()->getSta();
    for (int msg_id : msg_ids) {
      sta->report()->unsuppressMsgId(msg_id);
    }
  }

  void estimate_parasitics_py(const char* source, const char* path)
  {
    auto* openroad = ord::OpenRoad::openRoad();
    auto* logger = openroad->getLogger();
    auto* sta = openroad->getSta();
    sta->ensureLinked();

    est::ParasiticsSrc src = est::ParasiticsSrc::kNone;
    if (std::strcmp(source, "placement") == 0) {
      if (!check_corner_wire_caps_py()) {
        return;
      }
      src = est::ParasiticsSrc::kPlacement;
    } else if (std::strcmp(source, "global_routing") == 0) {
      auto* global_router = openroad->getGlobalRouter();
      if (!global_router->haveRoutes()) {
        logger->error(utl::EST,
                      5,
                      "Run global_route before estimating parasitics for "
                      "global routing.");
      }
      src = est::ParasiticsSrc::kGlobalRouting;
    } else {
      logger->error(utl::EST, 3, "missing placement or global_routing flag.");
    }

    auto* estimate_parasitics = openroad->getEstimateParasitics();
    std::map<sta::Scene*, std::ostream*> spef_files;
    if (path != nullptr && std::strlen(path) > 0) {
      std::string file_path(path);
      for (sta::Scene* corner : estimate_parasitics->getDbNetwork()->scenes()) {
        file_path = path;
        if (estimate_parasitics->getDbNetwork()->scenes().size() > 1) {
          std::string suffix("_");
          suffix.append(corner->name());
          if (file_path.find(".spef") != std::string::npos
              || file_path.find(".SPEF") != std::string::npos) {
            file_path.insert(file_path.size() - 5, suffix);
          } else {
            file_path.append(suffix);
          }
        }

        auto* file = new std::ofstream(file_path);
        if (file->is_open()) {
          spef_files[corner] = file;
        } else {
          logger->error(utl::EST, 7, "Can't open file {}", file_path);
        }
      }
    }

    estimate_parasitics->estimateParasitics(src, spef_files);

    for (auto [_, file] : spef_files) {
      file->flush();
      delete file;
    }
    spef_files.clear();
  }

  void set_dont_use_py(const std::vector<std::string>& patterns, bool dont_use)
  {
    auto* openroad = ord::OpenRoad::openRoad();
    auto* logger = openroad->getLogger();
    auto* sta = openroad->getSta();
    auto* network = sta->getDbNetwork();
    auto* resizer = openroad->getResizer();
    sta->ensureLinked();

    for (const std::string& pattern : patterns) {
      if (pattern.empty()) {
        continue;
      }

      std::string lib_pattern = "*";
      std::string cell_pattern = pattern;
      const size_t slash = pattern.find('/');
      if (slash != std::string::npos) {
        lib_pattern = pattern.substr(0, slash);
        cell_pattern = pattern.substr(slash + 1);
      }

      sta::PatternMatch lib_match(lib_pattern);
      sta::PatternMatch cell_match(cell_pattern);
      bool found_lib = false;
      bool found_cell = false;
      auto* lib_iter = network->libertyLibraryIterator();
      while (lib_iter->hasNext()) {
        sta::LibertyLibrary* lib = lib_iter->next();
        if (!lib_match.match(lib->name())) {
          continue;
        }
        found_lib = true;
        sta::LibertyCellSeq matches = lib->findLibertyCellsMatching(&cell_match);
        for (sta::LibertyCell* cell : matches) {
          found_cell = true;
          resizer->setDontUse(cell, dont_use);
        }
      }
      delete lib_iter;

      if (!found_lib) {
        logger->warn(utl::RSZ, 1054, "library '{}' not found.", lib_pattern);
      } else if (!found_cell) {
        logger->warn(utl::RSZ, 1055, "cell '{}' not found.", cell_pattern);
      }
    }
  }

  void reset_dont_use_py()
  {
    auto* openroad = ord::OpenRoad::openRoad();
    openroad->getSta()->ensureLinked();
    openroad->getResizer()->resetDontUse();
  }

  void report_dont_use_py()
  {
    auto* openroad = ord::OpenRoad::openRoad();
    openroad->getSta()->ensureLinked();
    openroad->getResizer()->reportDontUse();
  }

  void set_dont_touch_py(const std::vector<std::string>& objects,
                         bool dont_touch)
  {
    auto* openroad = ord::OpenRoad::openRoad();
    auto* logger = openroad->getLogger();
    auto* sta = openroad->getSta();
    auto* network = sta->ensureLinked();
    auto* resizer = openroad->getResizer();

    for (const std::string& object : objects) {
      if (object.empty()) {
        continue;
      }
      sta::Instance* inst = network->findInstance(object);
      if (inst != nullptr) {
        resizer->setDontTouch(inst, dont_touch);
        continue;
      }
      sta::Net* net = network->findNet(object);
      if (net != nullptr) {
        resizer->setDontTouch(net, dont_touch);
        continue;
      }
      logger->warn(utl::RSZ, 1056, "object '{}' not found.", object);
    }
  }

  void report_dont_touch_py()
  {
    auto* openroad = ord::OpenRoad::openRoad();
    openroad->getSta()->ensureLinked();
    openroad->getResizer()->reportDontTouch();
  }

  std::vector<std::string> overdriven_net_names_py(bool include_parallel_driven)
  {
    auto* openroad = ord::OpenRoad::openRoad();
    auto* sta = openroad->getSta();
    auto* network = sta->ensureLinked();
    sta::NetSeq* nets
        = openroad->getResizer()->findOverdrivenNets(include_parallel_driven);
    std::vector<std::string> names;
    if (nets != nullptr) {
      names.reserve(nets->size());
      for (const sta::Net* net : *nets) {
        names.push_back(network->pathName(net));
      }
      delete nets;
    }
    return names;
  }

  dbBlock* get_required_block_for_opt_config_py()
  {
    auto* openroad = ord::OpenRoad::openRoad();
    auto* db = openroad->getDb();
    auto* logger = openroad->getLogger();
    if (db == nullptr) {
      logger->error(utl::RSZ,
                    200,
                    "db needs to be defined for set_opt_config and related "
                    "commands.");
    }
    auto* chip = db->getChip();
    if (chip == nullptr) {
      logger->error(utl::RSZ,
                    201,
                    "chip needs to be defined for set_opt_config and related "
                    "commands.");
    }
    auto* block = chip->getBlock();
    if (block == nullptr) {
      logger->error(utl::RSZ,
                    202,
                    "block needs to be defined for set_opt_config and related "
                    "commands.");
    }
    return block;
  }

  std::string double_prop_value_py(dbBlock* block, const char* name)
  {
    auto* prop = odb::dbDoubleProperty::find(block, name);
    if (prop == nullptr) {
      return "undefined";
    }
    std::ostringstream stream;
    stream << prop->getValue();
    return stream.str();
  }

  std::string bool_prop_value_py(dbBlock* block,
                                 const char* name,
                                 const char* missing_value)
  {
    auto* prop = odb::dbBoolProperty::find(block, name);
    if (prop == nullptr) {
      return missing_value;
    }
    return prop->getValue() ? "true" : "false";
  }

  void report_opt_config_py()
  {
    dbBlock* block = get_required_block_for_opt_config_py();
    auto* logger = ord::OpenRoad::openRoad()->getLogger();
    logger->report("*******************************************");
    logger->report("Optimization config:");
    logger->report("-limit_sizing_area:                 {}",
                   double_prop_value_py(block, "limit_sizing_area"));
    logger->report("-limit_sizing_leakage:              {}",
                   double_prop_value_py(block, "limit_sizing_leakage"));
    logger->report("-keep_sizing_site:                  {}",
                   bool_prop_value_py(block, "keep_sizing_site", "false"));
    logger->report("-keep_sizing_vt:                    {}",
                   bool_prop_value_py(block, "keep_sizing_vt", "false"));
    logger->report("-set_early_sizing_cap_ratio:        {}",
                   double_prop_value_py(block, "early_sizing_cap_ratio"));
    logger->report("-set_early_buffer_sizing_cap_ratio: {}",
                   double_prop_value_py(block,
                                        "early_buffer_sizing_cap_ratio"));
    logger->report("-disable_buffer_pruning:            {}",
                   bool_prop_value_py(block, "disable_buffer_pruning", "false"));
    logger->report("*******************************************");
  }

  void reset_opt_config_py(bool reset_limit_sizing_area,
                           bool reset_limit_sizing_leakage,
                           bool reset_keep_sizing_site,
                           bool reset_keep_sizing_vt,
                           bool reset_early_sizing_cap_ratio,
                           bool reset_early_buffer_sizing_cap_ratio,
                           bool reset_disable_buffer_pruning)
  {
    dbBlock* block = get_required_block_for_opt_config_py();
    auto* logger = ord::OpenRoad::openRoad()->getLogger();
    auto clear_double_prop = [block](const char* name) {
      auto* prop = odb::dbDoubleProperty::find(block, name);
      if (prop != nullptr) {
        odb::dbProperty::destroy(prop);
      }
    };
    auto clear_bool_prop = [block](const char* name) {
      auto* prop = odb::dbBoolProperty::find(block, name);
      if (prop != nullptr) {
        odb::dbProperty::destroy(prop);
      }
    };

    if (reset_limit_sizing_area) {
      clear_double_prop("limit_sizing_area");
      logger->info(
          utl::RSZ,
          102,
          "Cell sizing restriction based on area has been removed.");
    }
    if (reset_limit_sizing_leakage) {
      clear_double_prop("limit_sizing_leakage");
      logger->info(
          utl::RSZ,
          103,
          "Cell sizing restriction based on leakage has been removed.");
    }
    if (reset_keep_sizing_site) {
      clear_bool_prop("keep_sizing_site");
      logger->info(
          utl::RSZ,
          105,
          "Cell sizing restriction based on site has been removed.");
    }
    if (reset_keep_sizing_vt) {
      clear_bool_prop("keep_sizing_vt");
      logger->info(
          utl::RSZ,
          107,
          "Cell sizing restriction based on VT type has been removed.");
    }
    if (reset_early_sizing_cap_ratio) {
      clear_double_prop("early_sizing_cap_ratio");
      logger->info(
          utl::RSZ,
          146,
          "Capacitance ratio for early cell sizing has been unset.");
    }
    if (reset_early_buffer_sizing_cap_ratio) {
      clear_double_prop("early_buffer_sizing_cap_ratio");
      logger->info(
          utl::RSZ,
          148,
          "Capacitance ratio for early buffer sizing has been unset.");
    }
    if (reset_disable_buffer_pruning) {
      clear_bool_prop("disable_buffer_pruning");
      logger->info(utl::RSZ, 166, "Buffer pruning has been enabled.");
    }
  }

  void tee_file_begin_py(const char* filename, bool append, bool quiet)
  {
    auto* logger = ord::OpenRoad::openRoad()->getLogger();
    if (quiet) {
      if (append) {
        logger->redirectFileAppendBegin(filename);
      } else {
        logger->redirectFileBegin(filename);
      }
    } else {
      if (append) {
        logger->teeFileAppendBegin(filename);
      } else {
        logger->teeFileBegin(filename);
      }
    }
  }

  void tee_file_end_py(bool quiet)
  {
    auto* logger = ord::OpenRoad::openRoad()->getLogger();
    if (quiet) {
      logger->redirectFileEnd();
    } else {
      logger->teeFileEnd();
    }
  }

  void tee_string_begin_py(bool quiet)
  {
    auto* logger = ord::OpenRoad::openRoad()->getLogger();
    if (quiet) {
      logger->redirectStringBegin();
    } else {
      logger->teeStringBegin();
    }
  }

  std::string tee_string_end_py(bool quiet)
  {
    auto* logger = ord::OpenRoad::openRoad()->getLogger();
    if (quiet) {
      return logger->redirectStringEnd();
    }
    return logger->teeStringEnd();
  }
}

%}
