library ieee;
use ieee.std_logic_1164.all;

entity branch_logic_unit is
    port(B, zero, f3_0, f3_2, J, J_reg: in std_logic;
        alu_res: in std_logic_vector(30 downto 0);
        addimm: in std_logic_vector(31 downto 0);
        taken: out std_logic;
        target: out std_logic_vector(31 downto 0));
end entity branch_logic_unit;

architecture rtl of branch_logic_unit is

    -- Signals for taken --
    signal b1, b2, b3: std_logic;

begin

    -- taken logic --
    b1 <= zero xor f3_0;
    b2 <= b1 xor f3_2;
    b3 <= B and b2;
    taken <= b3 or J;

    -- target logic --
    target <= (alu_res & '0') when J_reg='1' else addimm;

end architecture rtl;