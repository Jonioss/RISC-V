library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity adder is
    -- ADDER: component to calculate next program counter
    port(pc, imm: in std_logic_vector(31 downto 0);
    ctrl_add: in std_logic; -- if 0, add immediate to the program counter (branch) else add 4 (continue)
    pc_next: out std_logic_vector(31 downto 0);
    ovf: out std_logic); -- 1 if pc overflows
end entity adder;

architecture rtl of adder is
    signal add: std_logic_vector(31 downto 0); -- the number to add to the program counter
    signal add_res: std_logic_vector(32 downto 0); -- result of the adder is 1 bit longer
    signal imm4: std_logic_vector(3 downto 0); -- normal use is pc <- pc+4 so hardcode it
begin
    imm4 <= "0100"; -- 4 as an immediate
    add <= imm when ctrl_add='0' else std_logic_vector(resize(unsigned(imm4), 32)); -- add immediate to pc or an extended imm4
    add_res <= std_logic_vector(('0' & unsigned(pc)) + ('0' & unsigned(add))); -- the addition
    ovf <= add_res(32); -- overflow calculation
    pc_next <= add_res(31 downto 0); -- next pc result
end;