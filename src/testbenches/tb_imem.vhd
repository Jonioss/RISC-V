library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_imem is
end entity;

architecture tb of tb_imem is

    -- INSTRUCTION MEMORY COMPONENT --
    component imem is
        -- INSTRUCTION MEMORY --
        generic (FILENAME: string := "programs/imem_test.hex"); -- HEX FILE WITH EVERY INSTRUCTION TO TEST IMEM
        port (pc: in std_logic_vector(31 downto 0); -- PROGRAM COUNTER
        instr: out std_logic_vector(31 downto 0)); -- INSTRUCTION OUTPUT
    end component imem;

    signal pc, instr: std_logic_vector(31 downto 0);

begin

    -- Unit Under Test --
    UUT: imem port map (pc=>pc, instr=>instr);

    -- Stimulus --
    STIMULUS_PROC:
    process
    begin
        pc <= (others=>'0');
        wait for 10 ns;
        
        for i in 0 to 255 loop
            pc <= std_logic_vector(unsigned(pc) + unsigned'("" & "100"));
            wait for 10 ns;
        end loop;

        std.env.stop;
        wait;

    end process;

end architecture tb;