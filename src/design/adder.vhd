library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity adder is
    port(pc, imm: in std_logic_vector(31 downto 0);
    ctrl_add: in std_logic;
    pc_next: out std_logic_vector(31 downto 0);
    ovf: out std_logic);
end entity adder;

architecture rtl of adder is
    signal add: std_logic_vector(31 downto 0);
    signal add_res: std_logic_vector(32 downto 0);
    signal imm4: std_logic_vector(3 downto 0);
begin
    imm4 <= "0100";
    add <= imm when ctrl_add='0' else std_logic_vector(resize(unsigned(imm4), 32));
    add_res <= std_logic_vector(('0' & unsigned(pc)) + ('0' & unsigned(add)));
    ovf <= add_res(32);
    pc_next <= add_res(31 downto 0);
end;