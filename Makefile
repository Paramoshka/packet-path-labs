LAB ?=
TOPO := $(firstword $(wildcard labs/$(LAB)/*.clab.yml))

.PHONY: list up down inspect break verify reveal check test-breaks animations

list:
	@find labs -mindepth 1 -maxdepth 1 -type d -printf '%f\n' | sort

up:
	@test -n "$(LAB)" || (echo "usage: make up LAB=04-ebgp-basics"; exit 1)
	@test -n "$(TOPO)" || (echo "topology not found for $(LAB)"; exit 1)
	sudo containerlab deploy -t $(TOPO)

down:
	@test -n "$(LAB)" || (echo "usage: make down LAB=04-ebgp-basics"; exit 1)
	@test -n "$(TOPO)" || (echo "topology not found for $(LAB)"; exit 1)
	sudo containerlab destroy -t $(TOPO)

inspect:
	@test -n "$(LAB)" || (echo "usage: make inspect LAB=04-ebgp-basics"; exit 1)
	@test -n "$(TOPO)" || (echo "topology not found for $(LAB)"; exit 1)
	containerlab inspect -t $(TOPO)

# Hidden faults: break one at random, verify your repair, read the answer.
break verify reveal:
	@test -f "labs/$(LAB)/break.sh" || (echo "usage: make $@ LAB=04-ebgp-basics"; exit 1)
	@sh labs/$(LAB)/break.sh $(if $(filter verify,$@),check,$(filter reveal,$@))

# Deploys labs, tries every fault and its fix. LAB= for one lab, empty for all.
test-breaks:
	sh scripts/test-breaks.sh $(LAB)

check:
	python3 scripts/validate_labs.py
	python3 scripts/gen_animations.py --check
	python3 -m unittest discover -s scripts -p 'test_*.py'

animations:
	python3 scripts/gen_animations.py
