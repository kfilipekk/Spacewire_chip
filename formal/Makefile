#runs every .sby here. a task that ends up with no asserts fails as well,
#yosys drops a bind without a word and the proof then passes empty
SBY := $(wildcard *.sby)

.PHONY: all clean
all:
	@for f in $(SBY); do sby -f $$f || exit 1; done
	@for m in */model/design_smt2.smt2; do \
	    [ -f "$$m" ] || continue; \
	    n=$$(grep -c "yosys-smt2-assert " "$$m"); echo "$${m%%/*}: $$n asserts"; \
	    [ "$$n" -gt 0 ] || { echo "no asserts, the checker was dropped"; exit 1; }; \
	done

clean:
	rm -rf */
