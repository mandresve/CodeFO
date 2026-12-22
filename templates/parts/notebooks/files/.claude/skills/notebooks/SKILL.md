---
name: notebooks
description: Work with this project's Jupyter notebooks (.ipynb) - create, change, run, read results, move code out of them - without filling the context with outputs or committing data. Use for any request about a notebook, an exploration, or a figure made in one.
---

# Notebooks in this project

A notebook explores one question. The code that lasts lives in `app/`, with tests, and the notebook imports it.

1. **Read little.** Never open a whole `.ipynb`: its figures are text of many KB. The code of one, without outputs:
   `python3 -c 'import json,sys; [print("#", i, c["cell_type"], "\n" + "".join(c["source"])) for i, c in enumerate(json.load(open(sys.argv[1]))["cells"])]' notebooks/x.ipynb`
2. **Change cells** with the notebook edit tool, or with `json` in Python; never with `sed`. Copy `notebooks/example.ipynb` to begin one.
3. **Run it** from top to bottom, in a new kernel: `sh notebook.sh run notebooks/x.ipynb`. The result goes to `out/notebooks/x.html`, which git ignores.
   "It works" means that this command ends well, not that the cells once ran in some order.
4. **Read results as numbers.** Make a cell print the few numbers that answer the question or write them to `out/`, and read that. Look at one figure
   only when its shape matters.
5. **Move what works.** A function used twice, or one that a conclusion rests on, goes to `app/<module>.py` with a test. That is a good task for the
   crew: the cell is the specification, and its known results are the tests.
6. **Before a commit:** `sh notebook.sh clean`. The tests refuse outputs, because they can hold data of people.
7. State the seed, the data file and its version at the top. The answer goes in words in the last cell, with its number and its uncertainty.
