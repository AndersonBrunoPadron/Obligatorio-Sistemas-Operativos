with Ada.Text_IO; use Ada.Text_IO;

procedure Main is

   -- Definición del tipo y cuerpo del semáforo genérico
   task type Semaforo is
      entry Init(x : Integer);
      entry Wait;
      entry Signal;
   end Semaforo;

   task body Semaforo is
      S : Integer := 0;
   begin
      loop
         select
            when S = 0 =>
               accept Init(x : Integer) do
                  S := x;
               end Init;
         or
            when S > 0 =>
               accept Wait do
                  S := S - 1;
               end Wait;
         or
            accept Signal do
               S := S + 1;
            end Signal;
         or
            terminate;
         end select;
      end loop;
   end Semaforo;

   -- Definir instancia del semáforo
   sem0 : Semaforo;
   sem1 : Semaforo;
   sem2 : Semaforo;
   
   -- Declaración de un tipo Instruccion
   type Instruccion is record
      Opcode : Integer;
      Operand : Integer;
      Operand2 : Integer;
   end record;

   type Instrucciones_Array is array (1 .. 128) of Instruccion;
   
   Memoria : Instrucciones_Array;
   
   
   Task type CPU is
      Entry Start(ID: Integer);
   End CPU;

   Task body CPU is
      -- Variables locales de la CPU
      A: Integer := 0; -- Acumulador
      IP: Integer := 1; -- Puntero de instrucción
      CPU_ID: Integer; -- Identificador único de la CPU
   Begin
      -- Inicialización de la CPU
      accept Start(ID: Integer) do
         CPU_ID := ID;
         IP := 1;
      End Start;

      -- Bucle principal de ejecución
      Loop
         -- Put_Line("CPU" & Integer'Image(CPU_ID) & "Entro en cpu");
         -- Put_Line("CPU" & Integer'Image(CPU_ID) & "IP antes del case " & Integer'Image(IP));

      --  
      --     -- Procesar la instrucción
         Case Memoria(IP).Opcode Is
            
         When 0 => -- EXIT
            
            Exit;
         
         When 1 => -- LOAD

            A := Memoria(Memoria(IP).Operand).Operand;
            -- Put_Line("CPU" & Integer'Image(CPU_ID) & " - LOAD");
           
         When 2 => -- STORE
               
            Memoria(Memoria(IP).Operand).Operand := A;
            -- Put_Line("CPU" & Integer'Image(CPU_ID) & " - STORE");
           
         When 3 => -- ADD
               
            A := A + Memoria(Memoria(IP).Operand).Operand;
            -- Put_Line("CPU" & Integer'Image(CPU_ID) & " - ADD");
           
         When 4 => -- SUB
               
            A := A - Memoria(Memoria(IP).Operand).Operand;
            -- Put_Line("CPU" & Integer'Image(CPU_ID) & " - SUB");
           
         When 5 => -- BRCPU
              
            If Memoria(IP).Operand = CPU_ID Then
               IP := Memoria(IP).Operand2; -- Salto condicional 
               -- Put_Line("CPU" & Integer'Image(CPU_ID) & "Hizo el salto");
            End If;
            -- Put_Line("CPU" & Integer'Image(CPU_ID) & " - BRCPU");
           
         When 6 => -- SEMINIT
              
            Case Memoria(IP).Operand Is
            When 0 =>
               sem0.Init(Memoria(IP).Operand2);
            When 1 =>  
               sem1.Init(Memoria(IP).Operand2);
            When 2 =>   
               sem2.Init(Memoria(IP).Operand2);               
            When Others =>                   
               Null;               
            End Case;             
            -- Put_Line("CPU" & Integer'Image(CPU_ID) & " - SEMINIT");
           
         When 7 => --SEMWAIT
              
            Case Memoria(IP).Operand Is
            When 0 =>
               sem0.Wait;
            When 1 =>
               sem1.Wait;
            When 2 =>   
               sem2.Wait;
            When Others =>  
               Null;
            End Case; 
            -- Put_Line("CPU" & Integer'Image(CPU_ID) & " - SEMWAIT");

            
         When 8 => -- SEMSIGNAL
               
            Case Memoria(IP).Operand Is
            When 0 => 
               sem0.Signal;
            When 1 =>  
               sem1.Signal;  
            When 2 =>   
               sem2.Signal;
            When Others =>  
               Null;
            End Case;
            
         When 9 =>
            
            Put_Line("");
            Put_Line("CPU" & Integer'Image(CPU_ID) & " - El valor de la variable original 8 es: " & Integer'Image(Memoria(Memoria(IP).Operand).Operand));
            Put_Line("");
            
         When Others =>
               Null;
         End Case;

         if IP <= 128 then
            -- Avanzar el puntero de instrucción
            IP := IP + 1;
            -- Put_Line("CPU" & Integer'Image(CPU_ID) & "IP luego de aumentar " & Integer'Image(IP));
         end if;
         
      End Loop;
   End CPU;

   -- Definición de las instrucciones para la memoria
   procedure Cargar_Memoria is
   begin
      
      
      -- Hace BRCPU
      Memoria(1).Opcode := 5;
      Memoria(1).Operand := 1;
      Memoria(1).Operand2 := 64;

      -- Inicializa el sem1 en 0
      Memoria(2).Opcode := 6;
      Memoria(2).Operand := 1;
      Memoria(2).Operand2 := 0;
      
      -- Inicializa el sem0 en 1
      Memoria(3).Opcode := 6;
      Memoria(3).Operand := 0;
      Memoria(3).Operand2 := 1;
      
      -- Inicializa el sem2 en 0
      Memoria(4).Opcode := 6;
      Memoria(4).Operand := 2;
      Memoria(4).Operand2 := 0;
      
      -- Inicializa el sem3 en 0
      Memoria(5).Opcode := 6;
      Memoria(5).Operand := 3;
      Memoria(5).Operand2 := 0;
      
      -- SEMSIGNAL del sem1
      Memoria(6).Opcode := 8;
      Memoria(6).Operand := 1;
      Memoria(6).Operand2 := 0;

      -- SEMWAIT del sem0
      Memoria(7).Opcode := 7;
      Memoria(7).Operand := 0;
      Memoria(7).Operand2 := 0;

      -- LOAD
      Memoria(8).Opcode := 1;
      Memoria(8).Operand := 60;
      Memoria(8).Operand2 := 0;

      -- ADD
      Memoria(9).Opcode := 3;
      Memoria(9).Operand := 61;
      Memoria(9).Operand2 := 0;

      -- STORE
      Memoria(10).Opcode := 2;
      Memoria(10).Operand := 60;
      Memoria(10).Operand2 := 0;

      -- SEMSIGNAL del sem0
      Memoria(11).Opcode := 8;
      Memoria(11).Operand := 0;
      Memoria(11).Operand2 := 0;

      -- SEMSIGNAL del sem2
      Memoria(12).Opcode := 8;
      Memoria(12).Operand := 2;
      Memoria(12).Operand2 := 0;

      -- SEMWAIT del sem3
      Memoria(13).Opcode := 7;
      Memoria(13).Operand := 3;
      Memoria(13).Operand2 := 0;

      -- Imprime
      Memoria(14).Opcode := 9;
      Memoria(14).Operand := 60;
      Memoria(14).Operand2 := 0;

      Memoria(15).Opcode := 0;
      Memoria(15).Operand := 0;
      Memoria(15).Operand2 := 0;

      Memoria(16).Opcode := 0;
      Memoria(16).Operand := 0;
      Memoria(16).Operand2 := 0;

      Memoria(17).Opcode := 0;
      Memoria(17).Operand := 0;
      Memoria(17).Operand2 := 0;

      Memoria(18).Opcode := 0;
      Memoria(18).Operand := 0;
      Memoria(18).Operand2 := 0;

      Memoria(19).Opcode := 0;
      Memoria(19).Operand := 0;
      Memoria(19).Operand2 := 0;

      Memoria(20).Opcode := 0;
      Memoria(20).Operand := 0;
      Memoria(20).Operand2 := 0;

      Memoria(21).Opcode := 0;
      Memoria(21).Operand := 0;
      Memoria(21).Operand2 := 0;

      Memoria(22).Opcode := 0;
      Memoria(22).Operand := 0;
      Memoria(22).Operand2 := 0;

      Memoria(23).Opcode := 0;
      Memoria(23).Operand := 0;
      Memoria(23).Operand2 := 0;

      Memoria(24).Opcode := 0;
      Memoria(24).Operand := 0;
      Memoria(24).Operand2 := 0;

      Memoria(25).Opcode := 0;
      Memoria(25).Operand := 0;
      Memoria(25).Operand2 := 0;

      Memoria(26).Opcode := 0;
      Memoria(26).Operand := 0;
      Memoria(26).Operand2 := 0;

      Memoria(27).Opcode := 0;
      Memoria(27).Operand := 0;
      Memoria(27).Operand2 := 0;

      Memoria(28).Opcode := 0;
      Memoria(28).Operand := 0;
      Memoria(28).Operand2 := 0;

      Memoria(29).Opcode := 0;
      Memoria(29).Operand := 0;
      Memoria(29).Operand2 := 0;

      Memoria(30).Opcode := 0;
      Memoria(30).Operand := 0;
      Memoria(30).Operand2 := 0;

      Memoria(31).Opcode := 0;
      Memoria(31).Operand := 0;
      Memoria(31).Operand2 := 0;

      Memoria(32).Opcode := 0;
      Memoria(32).Operand := 0;
      Memoria(32).Operand2 := 0;

      Memoria(33).Opcode := 0;
      Memoria(33).Operand := 0;
      Memoria(33).Operand2 := 0;

      Memoria(34).Opcode := 0;
      Memoria(34).Operand := 0;
      Memoria(34).Operand2 := 0;

      Memoria(35).Opcode := 0;
      Memoria(35).Operand := 0;
      Memoria(35).Operand2 := 0;

      Memoria(36).Opcode := 0;
      Memoria(36).Operand := 0;
      Memoria(36).Operand2 := 0;

      Memoria(37).Opcode := 0;
      Memoria(37).Operand := 0;
      Memoria(37).Operand2 := 0;

      Memoria(38).Opcode := 0;
      Memoria(38).Operand := 0;
      Memoria(38).Operand2 := 0;

      Memoria(39).Opcode := 0;
      Memoria(39).Operand := 0;
      Memoria(39).Operand2 := 0;

      Memoria(40).Opcode := 0;
      Memoria(40).Operand := 0;
      Memoria(40).Operand2 := 0;

      Memoria(41).Opcode := 0;
      Memoria(41).Operand := 0;
      Memoria(41).Operand2 := 0;

      Memoria(42).Opcode := 0;
      Memoria(42).Operand := 0;
      Memoria(42).Operand2 := 0;

      Memoria(43).Opcode := 0;
      Memoria(43).Operand := 0;
      Memoria(43).Operand2 := 0;

      Memoria(44).Opcode := 0;
      Memoria(44).Operand := 0;
      Memoria(44).Operand2 := 0;

      Memoria(45).Opcode := 0;
      Memoria(45).Operand := 0;
      Memoria(45).Operand2 := 0;

      Memoria(46).Opcode := 0;
      Memoria(46).Operand := 0;
      Memoria(46).Operand2 := 0;

      Memoria(47).Opcode := 0;
      Memoria(47).Operand := 0;
      Memoria(47).Operand2 := 0;

      Memoria(48).Opcode := 0;
      Memoria(48).Operand := 0;
      Memoria(48).Operand2 := 0;

      Memoria(49).Opcode := 0;
      Memoria(49).Operand := 0;
      Memoria(49).Operand2 := 0;

      Memoria(50).Opcode := 0;
      Memoria(50).Operand := 0;
      Memoria(50).Operand2 := 0;

      Memoria(51).Opcode := 0;
      Memoria(51).Operand := 0;
      Memoria(51).Operand2 := 0;

      Memoria(52).Opcode := 0;
      Memoria(52).Operand := 0;
      Memoria(52).Operand2 := 0;

      Memoria(53).Opcode := 0;
      Memoria(53).Operand := 0;
      Memoria(53).Operand2 := 0;

      Memoria(54).Opcode := 0;
      Memoria(54).Operand := 0;
      Memoria(54).Operand2 := 0;

      Memoria(55).Opcode := 0;
      Memoria(55).Operand := 0;
      Memoria(55).Operand2 := 0;

      Memoria(56).Opcode := 0;
      Memoria(56).Operand := 0;
      Memoria(56).Operand2 := 0;

      Memoria(57).Opcode := 0;
      Memoria(57).Operand := 0;
      Memoria(57).Operand2 := 0;

      Memoria(58).Opcode := 0;
      Memoria(58).Operand := 0;
      Memoria(58).Operand2 := 0;

      Memoria(59).Opcode := 0;
      Memoria(59).Operand := 0;
      Memoria(59).Operand2 := 0;

      -- Variable en 8
      Memoria(60).Opcode := 0;
      Memoria(60).Operand := 8;
      Memoria(60).Operand2 := 0;

      -- Variable en 13
      Memoria(61).Opcode := 0;
      Memoria(61).Operand := 13;
      Memoria(61).Operand2 := 0;

      -- Variable en 27
      Memoria(62).Opcode := 0;
      Memoria(62).Operand := 27;
      Memoria(62).Operand2 := 0;

      Memoria(63).Opcode := 0;
      Memoria(63).Operand := 0;
      Memoria(63).Operand2 := 0;

      -- SEMWAIT del sem1
      Memoria(64).Opcode := 7;
      Memoria(64).Operand := 1;
      Memoria(64).Operand2 := 0;

      -- SEMWAIT del sem0
      Memoria(65).Opcode := 7;
      Memoria(65).Operand := 0;
      Memoria(65).Operand2 := 0;

      -- Load
      Memoria(66).Opcode := 1;
      Memoria(66).Operand := 60;
      Memoria(66).Operand2 := 0;

      -- ADD
      Memoria(67).Opcode := 3;
      Memoria(67).Operand := 62;
      Memoria(67).Operand2 := 0;

      -- Store
      Memoria(68).Opcode := 2;
      Memoria(68).Operand := 60;
      Memoria(68).Operand2 := 0;

      -- SEMSIGNAL del sem0
      Memoria(69).Opcode := 8;
      Memoria(69).Operand := 0;
      Memoria(69).Operand2 := 0;

      -- SEMSIGNAL del sem3
      Memoria(70).Opcode := 8;
      Memoria(70).Operand := 3;
      Memoria(70).Operand2 := 0;

      -- SEMWAIT del sem2
      Memoria(71).Opcode := 7;
      Memoria(71).Operand := 2;
      Memoria(71).Operand2 := 0;

      Memoria(72).Opcode := 0;
      Memoria(72).Operand := 0;
      Memoria(72).Operand2 := 0;

      Memoria(73).Opcode := 0;
      Memoria(73).Operand := 0;
      Memoria(73).Operand2 := 0;

      Memoria(74).Opcode := 0;
      Memoria(74).Operand := 0;
      Memoria(74).Operand2 := 0;

      Memoria(75).Opcode := 0;
      Memoria(75).Operand := 0;
      Memoria(75).Operand2 := 0;

      Memoria(76).Opcode := 0;
      Memoria(76).Operand := 0;
      Memoria(76).Operand2 := 0;

      Memoria(77).Opcode := 0;
      Memoria(77).Operand := 0;
      Memoria(77).Operand2 := 0;

      Memoria(78).Opcode := 0;
      Memoria(78).Operand := 0;
      Memoria(78).Operand2 := 0;

      Memoria(79).Opcode := 0;
      Memoria(79).Operand := 0;
      Memoria(79).Operand2 := 0;

      Memoria(80).Opcode := 0;
      Memoria(80).Operand := 0;
      Memoria(80).Operand2 := 0;

      Memoria(81).Opcode := 0;
      Memoria(81).Operand := 0;
      Memoria(81).Operand2 := 0;

      Memoria(82).Opcode := 0;
      Memoria(82).Operand := 0;
      Memoria(82).Operand2 := 0;

      Memoria(83).Opcode := 0;
      Memoria(83).Operand := 0;
      Memoria(83).Operand2 := 0;

      Memoria(84).Opcode := 0;
      Memoria(84).Operand := 0;
      Memoria(84).Operand2 := 0;

      Memoria(85).Opcode := 0;
      Memoria(85).Operand := 0;
      Memoria(85).Operand2 := 0;

      Memoria(86).Opcode := 0;
      Memoria(86).Operand := 0;
      Memoria(86).Operand2 := 0;

      Memoria(87).Opcode := 0;
      Memoria(87).Operand := 0;
      Memoria(87).Operand2 := 0;

      Memoria(88).Opcode := 0;
      Memoria(88).Operand := 0;
      Memoria(88).Operand2 := 0;

      Memoria(89).Opcode := 0;
      Memoria(89).Operand := 0;
      Memoria(89).Operand2 := 0;

      Memoria(90).Opcode := 0;
      Memoria(90).Operand := 0;
      Memoria(90).Operand2 := 0;

      Memoria(91).Opcode := 0;
      Memoria(91).Operand := 0;
      Memoria(91).Operand2 := 0;

      Memoria(92).Opcode := 0;
      Memoria(92).Operand := 0;
      Memoria(92).Operand2 := 0;

      Memoria(93).Opcode := 0;
      Memoria(93).Operand := 0;
      Memoria(93).Operand2 := 0;

      Memoria(94).Opcode := 0;
      Memoria(94).Operand := 0;
      Memoria(94).Operand2 := 0;

      Memoria(95).Opcode := 0;
      Memoria(95).Operand := 0;
      Memoria(95).Operand2 := 0;

      Memoria(96).Opcode := 0;
      Memoria(96).Operand := 0;
      Memoria(96).Operand2 := 0;

      Memoria(97).Opcode := 0;
      Memoria(97).Operand := 0;
      Memoria(97).Operand2 := 0;

      Memoria(98).Opcode := 0;
      Memoria(98).Operand := 0;
      Memoria(98).Operand2 := 0;

      Memoria(99).Opcode := 0;
      Memoria(99).Operand := 0;
      Memoria(99).Operand2 := 0;

      Memoria(100).Opcode := 0;
      Memoria(100).Operand := 0;
      Memoria(100).Operand2 := 0;

      Memoria(101).Opcode := 0;
      Memoria(101).Operand := 0;
      Memoria(101).Operand2 := 0;

      Memoria(102).Opcode := 0;
      Memoria(102).Operand := 0;
      Memoria(102).Operand2 := 0;

      Memoria(103).Opcode := 0;
      Memoria(103).Operand := 0;
      Memoria(103).Operand2 := 0;

      Memoria(104).Opcode := 0;
      Memoria(104).Operand := 0;
      Memoria(104).Operand2 := 0;

      Memoria(105).Opcode := 0;
      Memoria(105).Operand := 0;
      Memoria(105).Operand2 := 0;

      Memoria(106).Opcode := 0;
      Memoria(106).Operand := 0;
      Memoria(106).Operand2 := 0;

      Memoria(107).Opcode := 0;
      Memoria(107).Operand := 0;
      Memoria(107).Operand2 := 0;

      Memoria(108).Opcode := 0;
      Memoria(108).Operand := 0;
      Memoria(108).Operand2 := 0;

      Memoria(109).Opcode := 0;
      Memoria(109).Operand := 0;
      Memoria(109).Operand2 := 0;

      Memoria(110).Opcode := 0;
      Memoria(110).Operand := 0;
      Memoria(110).Operand2 := 0;

      Memoria(111).Opcode := 0;
      Memoria(111).Operand := 0;
      Memoria(111).Operand2 := 0;

      Memoria(112).Opcode := 0;
      Memoria(112).Operand := 0;
      Memoria(112).Operand2 := 0;

      Memoria(113).Opcode := 0;
      Memoria(113).Operand := 0;
      Memoria(113).Operand2 := 0;

      Memoria(114).Opcode := 0;
      Memoria(114).Operand := 0;
      Memoria(114).Operand2 := 0;

      Memoria(115).Opcode := 0;
      Memoria(115).Operand := 0;
      Memoria(115).Operand2 := 0;

      Memoria(116).Opcode := 0;
      Memoria(116).Operand := 0;
      Memoria(116).Operand2 := 0;

      Memoria(117).Opcode := 0;
      Memoria(117).Operand := 0;
      Memoria(117).Operand2 := 0;

      Memoria(118).Opcode := 0;
      Memoria(118).Operand := 0;
      Memoria(118).Operand2 := 0;

      Memoria(119).Opcode := 0;
      Memoria(119).Operand := 0;
      Memoria(119).Operand2 := 0;

      Memoria(120).Opcode := 0;
      Memoria(120).Operand := 0;
      Memoria(120).Operand2 := 0;

      Memoria(121).Opcode := 0;
      Memoria(121).Operand := 0;
      Memoria(121).Operand2 := 0;

      Memoria(122).Opcode := 0;
      Memoria(122).Operand := 0;
      Memoria(122).Operand2 := 0;

      Memoria(123).Opcode := 0;
      Memoria(123).Operand := 0;
      Memoria(123).Operand2 := 0;

      Memoria(124).Opcode := 0;
      Memoria(124).Operand := 0;
      Memoria(124).Operand2 := 0;

      Memoria(125).Opcode := 0;
      Memoria(125).Operand := 0;
      Memoria(125).Operand2 := 0;

      Memoria(126).Opcode := 0;
      Memoria(126).Operand := 0;
      Memoria(126).Operand2 := 0;

      Memoria(127).Opcode := 0;
      Memoria(127).Operand := 0;
      Memoria(127).Operand2 := 0;

      Memoria(128).Opcode := 0;
      Memoria(128).Operand := 0;
      Memoria(128).Operand2 := 0;


      -- Put_Line("Se cargo en memoria");
   end Cargar_Memoria;
   
   CPU0 : CPU;
   CPU1 : CPU;

begin
   Cargar_Memoria;
   CPU0.Start(0);
   CPU1.Start(1);
   -- Put_Line("En main");
    
end Main;
