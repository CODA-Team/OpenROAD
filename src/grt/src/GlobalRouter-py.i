// SPDX-License-Identifier: BSD-3-Clause
// Copyright (c) 2022-2025, The OpenROAD Authors

%{
#include "grt/GlobalRouter.h"
#include "GrouteRenderer.h"
#include "FastRouteRenderer.h"
#include "gui/gui.h"
#include "odb/db.h"
#include "ord/OpenRoad.hh"
#include <memory>

using namespace grt;

%}

%include "../../Exception-py.i"

%include <std_string.i>

%ignore grt::GlobalRouter::init;
%ignore grt::GlobalRouter::initDebugFastRoute;
%ignore grt::GlobalRouter::getDebugFastRoute;
%ignore grt::GlobalRouter::setRenderer;
%ignore grt::GlobalRouter::initGui;

%include "grt/GlobalRouter.h"

%inline %{

namespace grt {

void draw_route_segments_py(odb::dbNet* net, bool show_pin_locations)
{
  if (!gui::Gui::enabled()) {
    return;
  }

  GlobalRouter* router = ord::OpenRoad::openRoad()->getGlobalRouter();
  if (router->getRenderer() == nullptr) {
    router->setRenderer(
        std::make_unique<GrouteRenderer>(router, router->db()->getTech()));
  }
  router->getRenderer()->highlightRoute(net, show_pin_locations);
}

void clear_route_guides_py()
{
  GlobalRouter* router = ord::OpenRoad::openRoad()->getGlobalRouter();
  if (auto* renderer = router->getRenderer()) {
    renderer->clearRoute();
  }
}

void global_route_debug_py(const odb::dbNet* net,
                           bool steiner_tree,
                           bool rectilinear_stree,
                           bool tree2d,
                           bool tree3d,
                           bool edges3d)
{
  if (!gui::Gui::enabled()) {
    return;
  }

  GlobalRouter* router = ord::OpenRoad::openRoad()->getGlobalRouter();
  if (router->getDebugFastRoute() == nullptr) {
    router->initDebugFastRoute(
        std::make_unique<FastRouteRenderer>(router->db()->getTech()));
  }
  router->setDebugNet(net);
  router->setDebugSteinerTree(steiner_tree);
  router->setDebugRectilinearSTree(rectilinear_stree);
  router->setDebugTree2D(tree2d);
  router->setDebugTree3D(tree3d);
  router->setDebugEdges3D(edges3d);
}

}  // namespace grt

%}
