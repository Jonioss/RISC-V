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
    
    -- INTERMEDIATE SIGNALS --
    signal a_add_sub_b, a_shift_b, a_slt_b, a_xor_b, a_or_b, a_and_b, b_fin: std_logic_vector(31 downto 0);
    signal adr_0, adr_1, a_slt_tmp, b_slt_tmp: std_logic_vector(32 downto 0);
    signal a_slt_ext, b_slt_ext: std_logic;

    -- BARRELSHIFTER COMPONENT --
    component barrelshifter is
        port(a: in std_logic_vector(31 downto 0);
            b: in std_logic_vector(4 downto 0);
            c: in std_logic_vector(1 downto 0);
            outp: out std_logic_vector(31 downto 0));
    end component barrelshifter;

begin

    -- ADD / SUB --
    b_fin <= b when ALUOp(3)='0' else not(b);
    adr_0 <= std_logic_vector(unsigned("0" & a) + unsigned("0" & b_fin));
    adr_1 <= std_logic_vector(unsigned(adr_0) + unsigned'("" & ALUOp(3)));
    a_add_sub_b <= adr_1(31 downto 0);
    ovf <= adr_1(32);

    -- BARRELSHIFTER --
    BS: barrelshifter port map (a=>a, b=>b(4 downto 0), c=>ALUOp(3 downto 2), outp=>a_shift_b);

    -- SLT / SLTU --
    a_slt_ext <= a(31) when ALUOp(3)='0' else '0';
    b_slt_ext <= b(31) when ALUOp(3)='0' else '0';
    a_slt_tmp <= a_slt_ext & a;
    b_slt_tmp <= b_slt_ext & b;
    a_slt_b(31 downto 1) <= (others => '0');
    a_slt_b(0) <= '1' when signed(a_slt_tmp) < signed(b_slt_tmp) else '0';

    -- LOGIC GATES --
    a_xor_b <= a xor b;
    a_or_b <= a or b;
    a_and_b <= a and b;

    -- MUX --
    with ALUOp(2 downto 0) select res <= 
        a_add_sub_b when "000",
        a_shift_b when "001",
        a_slt_b when "010",
        x"00000000" when "011", -- UNUSED FOR NOW; DEFAULTS TO 0 FOR UNUSED CODE
        a_xor_b when "100",
        a_shift_b when "101",
        a_or_b when "110",
        a_and_b when "111",
        a_and_b when others;

    -- ZERO FLAG --
    zero <= '1' when res=x"00000000" else '0';

end architecture rtl;
