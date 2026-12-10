#librelane plugin for tt-pemu. librelane imports any module named
#librelane_plugin_* on its path, and the harden runs from the repo root, so
#this package is found there. its steps go into the classic flow through
#meta.substituting_steps in src/config.json:
#engine fences (odb script fences.py) keep the three engines apart, so one
#particle strike cannot upset two of them, and do nothing unless PEMU_FENCES
#is set. post-route sizeup (sizeup.py) upsizes after detailed routing
import os
from decimal import Decimal
from typing import List, Optional

from librelane.config import Variable
from librelane.logging import info
from librelane.steps import Step
from librelane.steps.odb import OdbpyStep

from .sizeup import PostRouteSizeup

__all__ = [
    "EngineFences",
    "ReleaseFences",
    "FenceCheck",
    "PostRouteSizeup",
    "FixCtsClockGates",
]
__version__ = "1"

VARS = [
    Variable("PEMU_FENCES", bool, "Put each engine in a fence region of its own.", default=False),
    Variable("PEMU_FENCE_LAYOUT", str, "columns (each engine a full height column) or bands (each engine a full width band).", default="columns"),
    Variable("PEMU_FENCE_ALIGN", str, "spread: engines at both ends and the middle, shared logic between. low, high, centre: packed together with PEMU_FENCE_GAP between.", default="spread"),
    Variable("PEMU_FENCE_GAP", Decimal, "Least edge to edge distance between two fences. Gaps under twice this are kept empty with placement blockages until fill.", default=20, units="µm"),
    Variable("PEMU_FENCE_UTIL", Optional[Decimal], "Utilisation each fence is sized for. Unset: the design's own, so fences and the rest fill alike.", units="%"),
    Variable("PEMU_FENCE_CENTRES", Optional[List[Decimal]], "Centre of each engine's fence along the stacking axis, overriding PEMU_FENCE_ALIGN.", units="µm"),
    Variable("PEMU_FENCE_SPAN", Optional[List[Decimal]], "Low and high edge of the fences across the stacking axis. Unset: the whole core.", units="µm"),
    Variable("PEMU_FENCE_CFG", bool, "Put each engine's configuration latches in its fence too.", default=False),
]


class FenceStep(OdbpyStep):
    config_vars = OdbpyStep.config_vars + VARS

    def get_script_path(self):
        return os.path.join(os.path.dirname(os.path.abspath(__file__)), "fences.py")

    def get_command(self):
        return super().get_command() + ["--step-config", self.config_path]

    def run(self, state_in, **kwargs):
        if not self.config["PEMU_FENCES"]:
            info(f"PEMU_FENCES is off, skipping '{self.id}'.")
            return {}, {}
        return super().run(state_in, **kwargs)


@Step.factory.register()
class EngineFences(FenceStep):
    """
    Attributes every cell to a block and puts each engine's cells in an
    exclusive region with a group, which global placement honours.
    """

    id = "Pemu.EngineFences"
    name = "Engine fences"

    def get_subcommand(self):
        return ["create"]


@Step.factory.register()
class ReleaseFences(FenceStep):
    """
    Drops the fence regions once global placement has used them, so cells
    the resizer adds later are not pushed out of them. The gap blockages stay.
    """

    id = "Pemu.ReleaseFences"
    name = "Release engine fences"

    def get_subcommand(self):
        return ["release"]


@Step.factory.register()
class FenceCheck(FenceStep):
    """
    Removes the gap blockages before fill and reports how far apart the
    engines' cells ended up.
    """

    id = "Pemu.FenceCheck"
    name = "Engine fence check"

    def get_subcommand(self):
        return ["check"]


@Step.factory.register()
class FixCtsClockGates(OdbpyStep):
    """
    Rewires any sg13cmos5l_lgcp_1 clock gate whose CLK pin TritonCTS left
    disconnected to the spatially nearest clknet_leaf_*_clk net.
    """

    id = "Pemu.FixCtsClockGates"
    name = "Fix CTS clock gates"

    def get_script_path(self):
        return os.path.join(os.path.dirname(os.path.abspath(__file__)), "cts_fix.py")
