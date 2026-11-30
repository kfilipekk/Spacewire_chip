#the cells of an sdf without the top's wires: icarus cannot put delays on
#the top's ports, and every interconnect sits in the top's one cell entry.
#scripts/sdf_cells.py in.sdf > out.sdf
import sys

text = open(sys.argv[1]).read()
first = text.index("\n (CELL")
second = text.index("\n (CELL", first + 1)
sys.stdout.write(text[:first] + text[second:])
