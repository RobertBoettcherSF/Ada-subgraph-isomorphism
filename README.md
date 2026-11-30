# Ada-subgraph-isomorphism

Ada implementation to check for subgraph isomorphism

## Project Overview
Decides whether a pattern graph H is isomorphic to a subgraph of a target graph G, and can list every mapping. The problem is NP-complete. Graphs use an adjacency matrix of up to 100 vertices.

## Features
- **Ullmann's algorithm (1976):** classic backtracking.
- **VF2 (Cordella et al., 2004):** backtracking with stronger pruning; the default.
- **Decision:** `Is_Subgraph (G, H, Algorithm)` returns a Boolean.
- **Enumeration:** `Find_All_Mappings` returns up to 1,000 vertex mappings and their count.
- **Graph building:** `Initialize_Graph`, `Add_Vertex`, `Add_Edge`, with `Graph_Too_Large`, `Invalid_Vertex` and `Invalid_Edge` exceptions.

## Building
```bash
gprbuild -p -P subgraph_isomorphism.gpr
./bin/test_subgraph
```
**Prerequisites:** GNAT toolchain with gprbuild. The sources are in the repository root; objects go to `obj/` and the test program to `bin/`.

**Expected Output:**

```text
Subgraph Isomorphism Test Program
==================================

Test 1: Triangle in Square
Triangle in Square: FALSE

Test 2: Path Graph
Path 2 in Path 3: TRUE

Test 3: Empty Graphs
Empty H in empty G: TRUE

Test 4: Find All Mappings
Found  6 mappings
All tests completed!
```

## License
MIT. See `LICENSE`.
