import rmp
from openroad import restructure as openroad_restructure


def restructure(
    design,
    *,
    liberty_file_name="",
    target="area",
    slack_threshold=0.0,
    depth_threshold=16,
    workdir_name=".",
    tielo_port=None,
    tiehi_port=None,
    abc_logfile="",
):
    openroad_restructure(
        design,
        liberty_file_name=liberty_file_name,
        target=target,
        slack_threshold=slack_threshold,
        depth_threshold=depth_threshold,
        workdir_name=workdir_name,
        tielo_port=tielo_port,
        tiehi_port=tiehi_port,
        abc_logfile=abc_logfile,
    )


def create_blif(design, *, hicell="", hiport="", locell="", loport="", call_id=1):
    logger = design.getLogger()
    sta = design.getTech().getSta()
    return rmp.Blif(logger, sta, locell, loport, hicell, hiport, call_id)


def blif_read(design, blif, filename):
    return blif.readBlif(filename, design.getBlock())
