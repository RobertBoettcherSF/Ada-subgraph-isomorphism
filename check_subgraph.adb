--  Randomised check of Subgraph_Isomorphism against a brute-force enumeration of all injective vertex maps
--  (seed 1976): H is a subgraph of G when some injective map sends every edge of H to an edge of G.
--  Checked for both algorithms: Is_Subgraph, Are_Isomorphic (same size, same edges, such a map exists),
--  Find_All_Mappings (count, every returned mapping valid and distinct), Num_Edges bookkeeping.
with Ada.Text_IO; use Ada.Text_IO;
with Ada.Command_Line;
with Subgraph_Isomorphism; use Subgraph_Isomorphism;
procedure Check_Subgraph is
   type U64 is mod 2**64;
   Rng_State : U64 := 1976;
   function Rand (N : Positive) return Natural is
   begin
      Rng_State := Rng_State * 6364136223846793005 + 1442695040888963407;
      return Natural ((Rng_State / 2**33) mod U64 (N));
   end Rand;

   type Graph_Ptr is access Graph;
   type Maps_Ptr is access Mapping_List_Type;
   Bad_Sub, Bad_Iso, Bad_Count, Bad_Map, Bad_Edges, Exceptions, Runs : Natural := 0;

   function Edge_Count (G : Graph) return Natural is
      N : Natural := 0;
   begin
      for I in 1 .. G.Num_Vertices loop
         for J in I + 1 .. G.Num_Vertices loop
            if G.Adj_Matrix (I, J) then N := N + 1; end if;
         end loop;
      end loop;
      return N;
   end Edge_Count;

   --  brute force: count injective maps H -> G preserving edges; Valid (Map) checks one map
   function Valid (G, H : Graph; Map : Vertex_Mapping_Type) return Boolean is
   begin
      for I in 1 .. H.Num_Vertices loop
         if Map (I) < 1 or else Map (I) > G.Num_Vertices then return False; end if;
         for J in I + 1 .. H.Num_Vertices loop
            if Map (I) = Map (J) then return False; end if;
            if H.Adj_Matrix (I, J) and then not G.Adj_Matrix (Map (I), Map (J)) then return False; end if;
         end loop;
      end loop;
      return True;
   end Valid;

   function Brute (G, H : Graph) return Natural is
      Map : Vertex_Mapping_Type := [others => 1];
      Total : Natural := 0;
      procedure Rec (D : Natural) is
      begin
         if D > H.Num_Vertices then
            if Valid (G, H, Map) then Total := Total + 1; end if;
            return;
         end if;
         for V in 1 .. G.Num_Vertices loop Map (D) := V; Rec (D + 1); end loop;
      end Rec;
   begin
      if H.Num_Vertices > G.Num_Vertices then return 0; end if;
      Rec (1);
      return Total;
   end Brute;

   procedure Random_Graph (G : in out Graph; N : Natural; Density : Natural) is
      Dup : Boolean;
   begin
      Initialize_Graph (G);
      for V in 1 .. N loop Add_Vertex (G, V); end loop;
      for I in 1 .. N loop
         for J in I + 1 .. N loop
            if Rand (10) < Density then
               Dup := Rand (4) = 0;
               Add_Edge (G, I, J);
               if Dup then Add_Edge (G, J, I); end if;       --  adding an edge twice must not change the graph
            end if;
         end loop;
      end loop;
   end Random_Graph;

   procedure One_Run is
      G : constant Graph_Ptr := new Graph;
      H : constant Graph_Ptr := new Graph;
      Maps : constant Maps_Ptr := new Mapping_List_Type;
      Count : Natural;
   begin
      Random_Graph (G.all, Rand (7), 2 + Rand (7));
      if Rand (4) = 0 then
         --  H = relabelled copy-ish: same size, random density (isomorphism candidates)
         Random_Graph (H.all, G.Num_Vertices, 2 + Rand (7));
      else
         Random_Graph (H.all, Rand (5), 1 + Rand (8));
      end if;
      if Rand (5) = 0 and then G.Num_Vertices > 0 then
         H.all := G.all;                                   --  isomorphic to itself
      end if;
      if G.Num_Edges /= Edge_Count (G.all) then Bad_Edges := Bad_Edges + 1; end if;
      declare
         Want : constant Natural := Brute (G.all, H.all);
         Iso_Want : constant Boolean := G.Num_Vertices = H.Num_Vertices and then Edge_Count (G.all) = Edge_Count (H.all)
                                       and then Want > 0;
      begin
         for A in Algorithm_Type loop
            if Is_Subgraph (G.all, H.all, A) /= (Want > 0 or else H.Num_Vertices = 0) then Bad_Sub := Bad_Sub + 1; end if;
            if Are_Isomorphic (G.all, H.all, A) /= (Iso_Want or else (H.Num_Vertices = 0 and then G.Num_Vertices = 0)) then
               Bad_Iso := Bad_Iso + 1;
            end if;
            Find_All_Mappings (G.all, H.all, Maps.all, A, 1000, Count);
            if H.Num_Vertices > 0 or else Want > 0 then
               if Count /= Want then Bad_Count := Bad_Count + 1; end if;
            end if;
            if H.Num_Vertices > 0 then
               declare
                  Ok : Boolean := Count <= 1000;
               begin
                  for I in 1 .. Natural'Min (Count, 1000) loop
                     if not Valid (G.all, H.all, Maps (I)) then Ok := False; exit; end if;
                     for J in 1 .. I - 1 loop
                        if Maps (I) (1 .. H.Num_Vertices) = Maps (J) (1 .. H.Num_Vertices) then Ok := False; exit; end if;
                     end loop;
                     exit when not Ok;
                  end loop;
                  if not Ok then Bad_Map := Bad_Map + 1; end if;
               end;
            end if;
         end loop;
      end;
   exception when others => Exceptions := Exceptions + 1;
   end One_Run;
begin
   for I in 1 .. 1500 loop Runs := Runs + 1; One_Run; end loop;
   Put_Line ("runs" & Natural'Image (Runs) & " (G up to 6 vertices, H up to 6, both algorithms)");
   Put_Line ("Is_Subgraph wrong:               " & Natural'Image (Bad_Sub));
   Put_Line ("Are_Isomorphic wrong:            " & Natural'Image (Bad_Iso));
   Put_Line ("Find_All_Mappings count wrong:   " & Natural'Image (Bad_Count));
   Put_Line ("invalid or duplicate mappings:   " & Natural'Image (Bad_Map));
   Put_Line ("Num_Edges does not match matrix: " & Natural'Image (Bad_Edges));
   Put_Line ("runs ended by an exception:      " & Natural'Image (Exceptions));
   if Bad_Sub + Bad_Iso + Bad_Count + Bad_Map + Bad_Edges + Exceptions > 0 then
      Ada.Command_Line.Set_Exit_Status (Ada.Command_Line.Failure);
   end if;
end Check_Subgraph;
