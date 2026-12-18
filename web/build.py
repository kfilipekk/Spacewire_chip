#the playground as a static site: the page, its python and the model's
#files as the repo has them, with a manifest the worker loads them by
#
#python3 web/build.py [out]       default _site, then serve out over http

import glob
import json
import os
import shutil
import sys

WEB = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(WEB)
PAGE = ["index.html", "worker.js"]
PY = ["play.py", "examples.py"]
MODEL = ["tools/iss.py", "tools/pasm.py", "tools/test_programs.py", "tools/test_iss.py",
         "tools/test_i2c_target.py", "isa/isa.py"]


def main():
    out = os.path.abspath(sys.argv[1] if len(sys.argv) > 1 else os.path.join(ROOT, "_site"))
    shutil.rmtree(out, ignore_errors=True)
    os.makedirs(out)
    files = list(MODEL)
    files += sorted(os.path.relpath(p, ROOT) for p in glob.glob(os.path.join(ROOT, "programs", "*.pasm")))
    for f in files:
        os.makedirs(os.path.join(out, os.path.dirname(f)), exist_ok=True)
        shutil.copy(os.path.join(ROOT, f), os.path.join(out, f))
    own = PY + sorted(os.path.relpath(p, WEB) for p in glob.glob(os.path.join(WEB, "examples", "*.pasm")))
    for f in PAGE + own:
        os.makedirs(os.path.join(out, os.path.dirname(f)), exist_ok=True)
        shutil.copy(os.path.join(WEB, f), os.path.join(out, f))
    json.dump(own + files, open(os.path.join(out, "manifest.json"), "w"), indent=0)
    print(f"{out}: {len(own + files)} files")


if __name__ == "__main__":
    main()
