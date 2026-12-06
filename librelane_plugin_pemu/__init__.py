#librelane plugin for tt-pemu. librelane imports any module named
#librelane_plugin_* on its path, and the harden runs from the repo root, so
#this package is found there. its steps go into the classic flow through
#meta.substituting_steps in src/config.json
from .sizeup import PostRouteSizeup

__all__ = ["PostRouteSizeup"]
__version__ = "1"
