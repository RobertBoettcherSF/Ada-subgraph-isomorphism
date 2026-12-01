# Ada-subgraph-isomorphism

Ada implementation to check for subgraph isomorphism

## Project Overview
Decides whether a pattern graph H is isomorphic to a subgraph of a target graph G, and can list every mapping. The problem is NP-complete. Graphs use an adjacency matrix of up to 100 vertices.

## Features
- **Ullmann's algorithm (1976):** classic backtracking.
- **VF2 (Cordella et al., 2004):** backtracking with stronger pruning; the default.
- **Decision:** `Is_Subgraph (G, H, Algorithm)` returns a Boolean. H is a subgraph of G when an injective vertex map sends every edge of H to an edge of G (G may have additional edges between the mapped vertices).
- **Enumeration:** `Find_All_Mappings` returns every such mapping, up to `Max_Mappings` (at most 1,000), and their count.
- **Isomorphism:** `Are_Isomorphic` requires the same number of vertices and edges and an embedding of H into G.
- **Check:** `./bin/check_subgraph` compares both algorithms with a brute-force enumeration on 1,500 random graph pairs (fixed seed).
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
Found  4 mappings
All tests completed!
```

## License
MIT. See `LICENSE`.
