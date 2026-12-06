#the cells of an sdf without the top's wires: icarus cannot put delays on
#the top's ports, and every interconnect sits in the top's one cell entry.
#flattened names hold dots and brackets, which icarus's sdf reader takes as
#hierarchy or chokes on, escaped or not, so every escaped name becomes a
#plain one, the same way in the sdf and in the netlist given (rewritten)
#scripts/sdf_cells.py in.sdf [netlist.v] > out.sdf
import re
import sys


def plain(name):
    return re.sub(r"\W", "_", name.replace("\\", ""))


text = open(sys.argv[1]).read()
first = text.index("\n (CELL")
second = text.index("\n (CELL", first + 1)
text = text[:first] + text[second:]
text = re.sub(r"\(INSTANCE ([^)]*)\)", lambda m: "(INSTANCE " + plain(m.group(1)) + ")", text)
sys.stdout.write(text)
if len(sys.argv) > 2:
    nl = open(sys.argv[2]).read()
    nl = re.sub(r"\\(\S+) ", lambda m: plain(m.group(1)) + " ", nl)
    open(sys.argv[2], "w").write(nl)
