# filler_placement with set_placement_padding
from openroad import (
    Design,
    Tech,
    detailed_placement,
    filler_placement,
    set_placement_padding,
)
import helpers

tech = Tech()
tech.readLef("Nangate45/Nangate45.lef")
design = helpers.make_design(tech)
design.readDef("simple01.def")
set_placement_padding(design, global_=True, left=2, right=2)

detailed_placement(design)
filler_placement(design, masters=["FILL.*"])

# disable padding for placement checks
set_placement_padding(design, global_=True, left=0, right=0)
design.getOpendp().checkPlacement(False)

def_file = helpers.make_result_file("fillers2.def")
design.writeDef(def_file)
helpers.diff_files(def_file, "fillers2.defok")
