#post-route sizeup: detailed routing detours long nets that global routing
#never saw and leaves drive 1 cells on them, and nothing in the classic flow
#repairs timing after it. each round extracts parasitics from the routed
#odb, upsizes cells on failing setup paths, reroutes and repairs antennas.
#buffering is left out, the resizer cannot add cells to a routed design in
#this openroad (rsz-0074). scripts/post_route_sizeup.sh does one round by hand
import os
from decimal import Decimal
from typing import List, Optional

from librelane.common import TclUtils
from librelane.config import Variable
from librelane.logging import info
from librelane.state import DesignFormat
from librelane.steps import Step, StepException
from librelane.steps.openroad import RCX, DetailedRouting, OpenROADStep, ResizerStep

HERE = os.path.dirname(os.path.abspath(__file__))

VARS = [
    Variable(
        "PEMU_SIZEUP_ROUNDS",
        int,
        "Post-route sizeup rounds after detailed routing, each a full reroute. 0 turns the step off.",
        default=2,
    ),
    Variable(
        "PEMU_SIZEUP_MARGINS",
        List[Decimal],
        "Setup slack each round aims for, so rerouting can lose some of it. Rounds past the end of the list use its last value.",
        default=[Decimal("1.0"), Decimal("2.0")],
        units="ns",
    ),
    Variable(
        "PEMU_SIZEUP_CORNERS",
        Optional[List[str]],
        "Corners the sizeup times. Unset: PNR_CORNERS.",
    ),
]


def merge_vars(*lists):
    seen = {}
    for vs in lists:
        for v in vs:
            seen.setdefault(v.name, v)
    return list(seen.values())


class SizeupRCX(RCX):
    """
    librelane's own extraction, under an id of its own, on the def that
    detailed routing or the last round wrote.
    """

    id = "Pemu.SizeupRCX"
    name = "Sizeup parasitics extraction"


class SizeupRound(OpenROADStep):
    """
    Upsizes cells on failing setup paths against extracted parasitics, then
    detailed-places, reroutes and repairs antennas as detailed routing does.
    Writes nothing if setup already meets.
    """

    id = "Pemu.SizeupRound"
    name = "Sizeup round"
    inputs = [DesignFormat.ODB, DesignFormat.SPEF]
    config_vars = merge_vars(DetailedRouting.config_vars, ResizerStep.config_vars, VARS)

    def get_script_path(self):
        return os.path.join(HERE, "sizeup.tcl")

    def run(self, state_in, **kwargs):
        kwargs, env = self.extract_env(kwargs)
        corners = (
            self.config["PEMU_SIZEUP_CORNERS"]
            or self.config["PNR_CORNERS"]
            or [self.config["DEFAULT_CORNER"]]
        )
        pairs = []
        for corner in corners:
            spefs = self.toolbox.filter_views(
                self.config, state_in[DesignFormat.SPEF], corner
            )
            if not spefs:
                raise StepException(f"no spef for corner {corner}")
            pairs += [corner, str(spefs[0])]
        env["_PEMU_SPEFS"] = TclUtils.join(pairs)
        return super().run(state_in, corners=corners, env=env, **kwargs)


@Step.factory.register()
class PostRouteSizeup(Step):
    """
    PEMU_SIZEUP_ROUNDS rounds of extraction and sizeup on the routed design,
    stopping early once setup meets at the sizeup corners.
    """

    id = "Pemu.PostRouteSizeup"
    name = "Post-route sizeup"
    inputs = [DesignFormat.ODB, DesignFormat.DEF]
    outputs = SizeupRound.outputs
    config_vars = merge_vars(SizeupRCX.config_vars, SizeupRound.config_vars)

    def run(self, state_in, **kwargs):
        rounds = self.config["PEMU_SIZEUP_ROUNDS"]
        margins = self.config["PEMU_SIZEUP_MARGINS"]
        if rounds <= 0 or not margins:
            info(f"PEMU_SIZEUP_ROUNDS is 0, skipping '{self.id}'.")
            return {}, {}
        state = state_in
        for i in range(rounds):
            margin = margins[min(i, len(margins) - 1)]
            rcx = SizeupRCX(self.config, state)
            state = rcx.start(
                toolbox=self.toolbox,
                step_dir=os.path.join(self.step_dir, f"{2 * i + 1}-rcx"),
                _no_rule=True,
            )
            env = os.environ.copy()
            env["_PEMU_MARGIN"] = str(margin)
            rnd = SizeupRound(self.config, state)
            state = rnd.start(
                toolbox=self.toolbox,
                step_dir=os.path.join(self.step_dir, f"{2 * i + 2}-sizeup"),
                _no_rule=True,
                env=env,
            )
            ws = state.metrics.get("pemu__sizeup__ws_before")
            info(f"sizeup round {i + 1}: worst setup slack {ws} ns, margin {margin} ns")
            if ws is not None and ws >= 0:
                info("setup met, no more sizeup rounds")
                break
        views = {}
        for key in state:
            if (
                state_in.get(key) != state.get(key)
                and DesignFormat.factory.get(key) in self.outputs
            ):
                views[key] = state[key]
        metrics = {}
        for key in state.metrics:
            if state_in.metrics.get(key) != state.metrics.get(key):
                metrics[key] = state.metrics[key]
        return views, metrics
