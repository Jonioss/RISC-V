library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;

entity imem is
    -- INSTRUCTION MEMORY --
    generic (FILENAME: string := "v2_0_test.hex"); -- HEX FILE TO TEST OUT
    port (pc: in std_logic_vector(31 downto 0); -- PROGRAM COUNTER
    instr: out std_logic_vector(31 downto 0)); -- INSTRUCTION OUTPUT
end;

architecture rtl of imem is
    type mem_arr is array (0 to 255) of std_logic_vector(31 downto 0); -- INSTRUCTION MEMORY HOLDS 256 32-BIT INSTRUCTIONS (1 KILOBYTE)
    
    -- FUNCTION TO READ HEX FILE TO MEMORY --
    impure function load_mem(fname: string) return mem_arr is
        file f: text open read_mode is fname;
        variable l: line;
        variable mem: mem_arr := (others => x"00000013");
        variable i: integer := 0;
    begin
        -- READ HEX LOOP --
        while not endfile(f) and i < 256 loop
            readline(f, l);
            hread(l, mem(i));
            i := i + 1;
        end loop;
        return mem;
    end function;

    -- STORE THE INSTRUCTIONS IN THE ARRAY --
    signal mem: mem_arr := load_mem(FILENAME);

begin
    -- LOAD INSTRUCTION AT PC--
    instr <= mem(to_integer(unsigned(pc(9 downto 2))));

end architecture;
