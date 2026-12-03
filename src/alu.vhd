library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity alu is
    port(a, b: in std_logic_vector(31 downto 0);
    ALUOp: in std_logic_vector(3 downto 0);
    res: out std_logic_vector(31 downto 0);
    ovf, zero: out std_logic);
end entity alu;

architecture rtl of alu is
    signal and_res, or_res, fin_b, lt_res, res_tmp: std_logic_vector(31 downto 0);
    signal add_ab, fin_add: std_logic_vector(32 downto 0);
begin
    and_res <= a and b;
    or_res <= a or b;
    fin_b <= b when ALUOp(2) = '0' else (not b);
    add_ab <= std_logic_vector(unsigned('0' & a) + unsigned('0' & fin_b));
    fin_add <= std_logic_vector(unsigned(add_ab) + unsigned'("" & ALUOp(2)));
    lt_res <= x"00000001" when unsigned(a) < unsigned(b) else x"00000000";
    with ALUOp(1 downto 0) select res_tmp <= and_res when "00",
        or_res when "01",
        fin_add(31 downto 0) when "10",
        lt_res when others;
    ovf <= fin_add(32);
    res <= res_tmp;
    zero <= '1' when unsigned(res_tmp) = 0 else '0';
end architecture rtl;
