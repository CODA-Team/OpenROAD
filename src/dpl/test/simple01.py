# 1 inst lower left of core
from openroad import Design, Tech, detailed_placement
import helpers

tech = Tech()
tech.readLef("Nangate45/Nangate45.lef")
design = helpers.make_design(tech)
design.readDef("simple01.def")

detailed_placement(design)
design.getOpendp().checkPlacement(False)

def_file = helpers.make_result_file("simple01.def")
design.writeDef(def_file)
helpers.diff_files("simple01.defok", def_file)
